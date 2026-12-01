/// ViewModel of the protection session (MVVM). It orchestrates the domain
/// rules and exposes observable state; it contains no widget code.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../domain/alert_factory.dart';
import '../domain/models.dart';
import '../domain/outbox_service.dart';
import '../domain/ports.dart';
import '../domain/return_clock.dart';

typedef ClockFactory = Clock Function(bool demo);
typedef LocationFactory = LocationSource Function(bool demo, Clock clock, ActivityType activity);

class SessionController extends ChangeNotifier {
  SessionController({
    required SessionRepository sessions,
    required OutboxService outbox,
    required ClockFactory clockFactory,
    required LocationFactory locationFactory,
    required AlarmSounder alarm,
    this.autoTick = true,
  })  : _sessions = sessions, // ignore: prefer_initializing_formals
        _outbox = outbox, // ignore: prefer_initializing_formals
        _clockFactory = clockFactory, // ignore: prefer_initializing_formals
        _locationFactory = locationFactory, // ignore: prefer_initializing_formals
        _alarm = alarm; // ignore: prefer_initializing_formals

  final SessionRepository _sessions;
  final OutboxService _outbox;
  final ClockFactory _clockFactory;
  final LocationFactory _locationFactory;
  final AlarmSounder _alarm;

  /// When false (unit tests), nothing runs on a timer: tests call [tick].
  final bool autoTick;

  /// Seconds between two delivery attempts of the outbox.
  static const int flushEverySeconds = 15;

  TripSession? _session;
  TripSession? _lastFinished;
  TrackPoint? _lastPoint;
  ReturnEstimate? _estimate;
  final List<TrackPoint> _points = [];
  int _pendingAlerts = 0;
  bool _busy = false;
  bool _ticking = false;
  int _ticks = 0;

  Clock? _clock;
  Timer? _timer;
  StreamSubscription<TrackPoint>? _positions;

  TripSession? get session => _session;
  TripSession? get lastFinished => _lastFinished;
  TrackPoint? get lastPoint => _lastPoint;
  ReturnEstimate? get estimate => _estimate;
  int get pendingAlerts => _pendingAlerts;
  bool get busy => _busy;
  bool get hasSession => _session != null;
  DateTime get now => (_clock ?? _clockFactory(false)).now();

  /// Called once at app start: resumes a session interrupted by a restart.
  Future<void> restore() async {
    final running = await _sessions.findRunning();
    if (running == null) {
      await _refreshPending();
      return;
    }
    if (running.isDemo) {
      // A simulated session cannot be resumed meaningfully: close it.
      await _sessions.save(running.copyWith(
          status: SessionStatus.completed, endedAt: DateTime.now()));
      return;
    }
    _session = running;
    _clock = _clockFactory(false);
    final stored = await _sessions.pointsOf(running.id);
    if (stored.isNotEmpty) {
      _lastPoint = stored.last;
      _points.addAll(stored.where((p) => now.difference(p.time) <= speedWindow));
    }
    _attach(running);
    await tick();
  }

  /// Starts a session. Returns the location access outcome; the session only
  /// starts when it is [LocationAccess.granted].
  Future<LocationAccess> start({
    required ActivityType activity,
    required DateTime deadline,
    required Contact contact,
    required int graceMinutes,
    required bool demo,
  }) async {
    _busy = true;
    notifyListeners();
    try {
      final clock = _clockFactory(demo);
      final location = _locationFactory(demo, clock, activity);
      final access = await location.ensureAccess();
      if (access != LocationAccess.granted) return access;

      final session = TripSession(
        id: _newId(),
        activity: activity,
        startedAt: clock.now(),
        deadline: deadline,
        graceMinutes: graceMinutes,
        status: SessionStatus.active,
        contactName: contact.name,
        contactTopic: contact.topic,
        isDemo: demo,
      );
      await _sessions.save(session);
      _clock = clock;
      _session = session;
      _lastFinished = null;
      _lastPoint = null;
      _estimate = null;
      _points.clear();
      _attach(session, location: location);
      return LocationAccess.granted;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  void _attach(TripSession session, {LocationSource? location}) {
    final source = location ?? _locationFactory(session.isDemo, _clock!, session.activity);
    _positions = source.positions().listen(onPoint, onError: (_) {});
    if (autoTick) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    }
  }

  /// Handles one GPS fix: sets the origin on the first one, stores every one.
  Future<void> onPoint(TrackPoint point) async {
    var session = _session;
    if (session == null) return;
    if (!session.hasOrigin) {
      session = session.copyWith(originLat: point.latitude, originLon: point.longitude);
      _session = session;
      await _sessions.save(session);
    }
    _lastPoint = point;
    _points.add(point);
    _points.removeWhere((p) => point.time.difference(p.time) > speedWindow);
    await _sessions.addPoint(session.id, point);
  }

  /// One step of the engine: recompute the Return Clock, apply the state
  /// machine, trigger side effects on transitions. Runs every second.
  Future<void> tick() async {
    var session = _session;
    if (session == null || _ticking) return;
    _ticking = true;
    try {
      final t = now;
      final last = _lastPoint;
      _estimate = (session.hasOrigin && last != null)
          ? computeReturn(
              originLat: session.originLat!,
              originLon: session.originLon!,
              current: last,
              activity: session.activity,
              recentPoints: _points,
              now: t,
            )
          : null;

      // Once the alert is out, the status never silently goes back.
      final next = session.status == SessionStatus.alertSent
          ? SessionStatus.alertSent
          : evaluateStatus(
              now: t,
              deadline: session.deadline,
              graceMinutes: session.graceMinutes,
              estimate: _estimate,
            );

      if (next != session.status) {
        if (next == SessionStatus.gracePeriod) {
          await _alarm.start();
        } else {
          await _alarm.stop();
        }
        if (next == SessionStatus.alertSent) {
          await _outbox.enqueue(buildOverdueAlert(session, last, t));
          session = session.copyWith(status: next, alertSentAt: t);
          await _sessions.save(session);
          _session = session;
          await _flush();
        } else {
          session = session.copyWith(status: next);
          await _sessions.save(session);
          _session = session;
        }
      }

      _ticks++;
      if (_ticks % flushEverySeconds == 0) await _flush();
    } finally {
      _ticking = false;
    }
    notifyListeners();
  }

  /// "+30 min": pushes the deadline. Not possible once the alert is out.
  Future<void> extend(Duration by) async {
    final session = _session;
    if (session == null || session.status == SessionStatus.alertSent) return;
    await _alarm.stop();
    _session = session.copyWith(
        deadline: session.deadline.add(by), status: SessionStatus.active);
    await _sessions.save(_session!);
    await tick();
  }

  /// "I am back": closes the session. Sends an all-clear if an alert went out.
  Future<void> checkIn() async {
    final session = _session;
    if (session == null) return;
    await _alarm.stop();
    final t = now;
    if (session.alertSentAt != null) {
      await _outbox.enqueue(buildAllClear(session, t));
    }
    final finished = session.copyWith(status: SessionStatus.completed, endedAt: t);
    await _sessions.save(finished);
    _detach();
    _session = null;
    _lastFinished = finished;
    _estimate = null;
    await _flush();
    notifyListeners();
  }

  /// Manual retry of the outbox (button shown when alerts are waiting).
  Future<void> retryDelivery() async {
    await _flush();
    notifyListeners();
  }

  Future<void> _flush() async {
    await _outbox.flush(DateTime.now());
    await _refreshPending();
  }

  Future<void> _refreshPending() async {
    _pendingAlerts = await _outbox.pendingCount();
  }

  void _detach() {
    _timer?.cancel();
    _timer = null;
    _positions?.cancel();
    _positions = null;
    _clock = null;
    _points.clear();
    _lastPoint = null;
  }

  static String _newId() {
    final r = math.Random.secure();
    return List.generate(16, (_) => r.nextInt(16).toRadixString(16)).join();
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }
}
