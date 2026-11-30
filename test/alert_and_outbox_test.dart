import 'package:flutter_test/flutter_test.dart';
import 'package:turnback/domain/alert_factory.dart';
import 'package:turnback/domain/models.dart';
import 'package:turnback/domain/outbox_service.dart';

import 'fakes.dart';

void main() {
  final session = TripSession(
    id: 'abc',
    activity: ActivityType.motorbike,
    startedAt: DateTime(2026, 12, 11, 14, 5),
    deadline: DateTime(2026, 12, 11, 18, 30),
    graceMinutes: 15,
    status: SessionStatus.gracePeriod,
    contactName: 'Mom',
    contactTopic: 'turnback-mom-7f8a9e',
  );
  final now = DateTime(2026, 12, 11, 18, 45);

  group('alert messages', () {
    test('overdue alert carries last position, deadline and a map link', () {
      final last = TrackPoint(
          latitude: 11.48221, longitude: 107.71234, time: DateTime(2026, 12, 11, 18, 31));
      final m = buildOverdueAlert(session, last, now);
      expect(m.topic, 'turnback-mom-7f8a9e');
      expect(m.priority, 5);
      expect(m.body, contains('18:30'));
      expect(m.body, contains('11.48221, 107.71234'));
      expect(m.body, contains('18:31'));
      expect(m.clickUrl, contains('mlat=11.48221&mlon=107.71234'));
    });

    test('overdue alert is still built when no GPS fix exists', () {
      final m = buildOverdueAlert(session, null, now);
      expect(m.body, contains('No GPS position'));
      expect(m.clickUrl, isNull);
    });

    test('all-clear tells the contact to disregard the alert', () {
      final m = buildAllClear(session, DateTime(2026, 12, 11, 19, 2));
      expect(m.title, contains('all clear'));
      expect(m.body, contains('19:02'));
    });
  });

  group('Contact.isValidTopic', () {
    test('accepts ntfy-compatible topics', () {
      expect(Contact.isValidTopic('turnback-mom-7f8a9e'), isTrue);
    });
    test('rejects short, spaced or special-character topics', () {
      expect(Contact.isValidTopic('abc'), isFalse);
      expect(Contact.isValidTopic('my topic'), isFalse);
      expect(Contact.isValidTopic('topic/evil'), isFalse);
    });
  });

  group('OutboxService (offline queue)', () {
    test('keeps the message and counts a failure while offline', () async {
      final outbox = MemoryOutbox();
      final gateway = FakeGateway()..online = false;
      final service = OutboxService(outbox, gateway);

      await service.enqueue(buildOverdueAlert(session, null, now));
      expect(await service.flush(now), 0);
      expect(await service.pendingCount(), 1);
      expect(outbox.failures[1], 1);
    });

    test('delivers the queued message once the network is back', () async {
      final outbox = MemoryOutbox();
      final gateway = FakeGateway()..online = false;
      final service = OutboxService(outbox, gateway);

      await service.enqueue(buildOverdueAlert(session, null, now));
      await service.flush(now);
      gateway.online = true;
      expect(await service.flush(now), 1);
      expect(await service.pendingCount(), 0);
      expect(gateway.delivered.single.title, contains('ALERT'));
    });

    test('never delivers the same message twice', () async {
      final outbox = MemoryOutbox();
      final gateway = FakeGateway();
      final service = OutboxService(outbox, gateway);

      await service.enqueue(buildOverdueAlert(session, null, now));
      await service.flush(now);
      await service.flush(now);
      expect(gateway.delivered.length, 1);
    });
  });
}
