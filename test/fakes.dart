import 'dart:async';

import 'package:turnback/domain/models.dart';
import 'package:turnback/domain/ports.dart';

class FakeClock implements Clock {
  FakeClock(this.current);
  DateTime current;
  @override
  DateTime now() => current;
  void advance(Duration d) => current = current.add(d);
}

class MemorySessions implements SessionRepository {
  final Map<String, TripSession> sessions = {};
  final Map<String, List<TrackPoint>> points = {};

  @override
  Future<void> save(TripSession s) async => sessions[s.id] = s;
  @override
  Future<TripSession?> findRunning() async =>
      sessions.values.where((s) => s.status.isRunning).firstOrNull;
  @override
  Future<List<TripSession>> history() async => sessions.values.toList();
  @override
  Future<void> addPoint(String id, TrackPoint p) async =>
      points.putIfAbsent(id, () => []).add(p);
  @override
  Future<List<TrackPoint>> pointsOf(String id) async => points[id] ?? [];
}

class MemoryOutbox implements OutboxRepository {
  final List<OutboxMessage> all = [];
  final Map<int, DateTime> sent = {};
  final Map<int, int> failures = {};
  int _next = 1;

  @override
  Future<void> enqueue(OutboxMessage m) async => all.add(OutboxMessage(
      id: _next++,
      topic: m.topic,
      title: m.title,
      body: m.body,
      priority: m.priority,
      tags: m.tags,
      clickUrl: m.clickUrl,
      createdAt: m.createdAt));
  @override
  Future<List<OutboxMessage>> pending() async =>
      all.where((m) => !sent.containsKey(m.id)).toList();
  @override
  Future<void> markSent(int id, DateTime at) async => sent[id] = at;
  @override
  Future<void> recordFailure(int id) async =>
      failures[id] = (failures[id] ?? 0) + 1;
}

/// Gateway whose network can be switched off.
class FakeGateway implements AlertGateway {
  bool online = true;
  final List<OutboxMessage> delivered = [];
  @override
  Future<void> send(OutboxMessage m) async {
    if (!online) throw Exception('offline');
    delivered.add(m);
  }
}

class FakeLocation implements LocationSource {
  FakeLocation({this.access = LocationAccess.granted});
  final LocationAccess access;
  final controller = StreamController<TrackPoint>.broadcast();
  @override
  Future<LocationAccess> ensureAccess() async => access;
  @override
  Stream<TrackPoint> positions() => controller.stream;
}

class FakeAlarm implements AlarmSounder {
  bool ringing = false;
  int starts = 0;
  @override
  Future<void> start() async {
    ringing = true;
    starts++;
  }

  @override
  Future<void> stop() async => ringing = false;
}
