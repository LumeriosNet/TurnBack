import 'package:flutter_test/flutter_test.dart';
import 'package:turnback/domain/models.dart';
import 'package:turnback/domain/outbox_service.dart';
import 'package:turnback/domain/ports.dart';
import 'package:turnback/presentation/session_controller.dart';

import 'fakes.dart';

void main() {
  late FakeClock clock;
  late MemorySessions sessions;
  late MemoryOutbox outbox;
  late FakeGateway gateway;
  late FakeAlarm alarm;
  late FakeLocation location;
  late SessionController controller;

  const mom = Contact(id: 1, name: 'Mom', topic: 'turnback-mom-7f8a9e');
  final start = DateTime(2026, 12, 11, 14);
  final deadline = DateTime(2026, 12, 11, 18, 30);

  SessionController build({LocationAccess access = LocationAccess.granted}) {
    location = FakeLocation(access: access);
    return SessionController(
      sessions: sessions,
      outbox: OutboxService(outbox, gateway),
      clockFactory: (_) => clock,
      locationFactory: (_, _, _) => location,
      alarm: alarm,
      autoTick: false,
    );
  }

  Future<void> startSession() async {
    await controller.start(
        activity: ActivityType.motorbike,
        deadline: deadline,
        contact: mom,
        graceMinutes: 15,
        demo: false);
  }

  TrackPoint at(double lat) =>
      TrackPoint(latitude: lat, longitude: 106.7, time: clock.now());

  setUp(() {
    clock = FakeClock(start);
    sessions = MemorySessions();
    outbox = MemoryOutbox();
    gateway = FakeGateway();
    alarm = FakeAlarm();
    controller = build();
  });

  test('does not start when the location permission is denied', () async {
    controller = build(access: LocationAccess.denied);
    final access = await controller.start(
        activity: ActivityType.hiking,
        deadline: deadline,
        contact: mom,
        graceMinutes: 15,
        demo: false);
    expect(access, LocationAccess.denied);
    expect(controller.hasSession, isFalse);
    expect(sessions.sessions, isEmpty);
  });

  test('the first GPS fix becomes the origin and is persisted', () async {
    await startSession();
    await controller.onPoint(at(10.77));
    expect(controller.session!.originLat, 10.77);
    expect(sessions.points[controller.session!.id]!.length, 1);
  });

  test('raises the turn-back warning when the way back no longer fits', () async {
    await startSession();
    await controller.onPoint(at(10.0));
    // 3 h 31 later and ~31 km away: 31 km * 1.2 / 35 km/h * 1.1 = ~1 h 10,
    // more than the 59 minutes left before 18:30.
    clock.current = DateTime(2026, 12, 11, 17, 31);
    await controller.onPoint(at(10.28));
    await controller.tick();
    expect(controller.session!.status, SessionStatus.turnBackWarning);
    expect(alarm.ringing, isFalse);
  });

  test('full dead man\'s switch: grace alarm, then alert queued and sent', () async {
    await startSession();
    await controller.onPoint(at(10.77));

    clock.current = deadline;
    await controller.tick();
    expect(controller.session!.status, SessionStatus.gracePeriod);
    expect(alarm.ringing, isTrue);
    expect(gateway.delivered, isEmpty);

    clock.current = deadline.add(const Duration(minutes: 15));
    await controller.tick();
    expect(controller.session!.status, SessionStatus.alertSent);
    expect(alarm.ringing, isFalse);
    expect(gateway.delivered.single.title, contains('ALERT'));
    expect(gateway.delivered.single.topic, 'turnback-mom-7f8a9e');
  });

  test('checking in during the grace period cancels the alert', () async {
    await startSession();
    clock.current = deadline.add(const Duration(minutes: 5));
    await controller.tick();
    await controller.checkIn();

    expect(controller.hasSession, isFalse);
    expect(alarm.ringing, isFalse);
    expect(outbox.all, isEmpty);
    expect(controller.lastFinished!.status, SessionStatus.completed);
  });

  test('"+30 min" during the grace period returns to a safe state', () async {
    await startSession();
    clock.current = deadline.add(const Duration(minutes: 5));
    await controller.tick();
    await controller.extend(const Duration(minutes: 30));

    expect(controller.session!.deadline, deadline.add(const Duration(minutes: 30)));
    expect(controller.session!.status, SessionStatus.active);
    expect(alarm.ringing, isFalse);
  });

  test('offline at alert time: the alert waits in the outbox, then leaves', () async {
    gateway.online = false;
    await startSession();
    clock.current = deadline.add(const Duration(minutes: 15));
    await controller.tick();
    expect(controller.pendingAlerts, 1);
    expect(gateway.delivered, isEmpty);

    gateway.online = true;
    await controller.retryDelivery();
    expect(controller.pendingAlerts, 0);
    expect(gateway.delivered.length, 1);
  });

  test('checking in after the alert sends an all-clear to the contact', () async {
    await startSession();
    clock.current = deadline.add(const Duration(minutes: 15));
    await controller.tick();
    clock.advance(const Duration(minutes: 10));
    await controller.checkIn();

    expect(gateway.delivered.length, 2);
    expect(gateway.delivered.last.title, contains('all clear'));
  });

  test('a session interrupted by an app restart is resumed', () async {
    await startSession();
    await controller.onPoint(at(10.77));
    final id = controller.session!.id;

    controller = build();
    await controller.restore();
    expect(controller.session!.id, id);
    expect(controller.lastPoint!.latitude, 10.77);
  });
}
