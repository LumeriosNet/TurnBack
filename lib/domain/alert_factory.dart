/// Builds the notifications sent to the emergency contact.
library;

import 'models.dart';

String _hhmm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// OpenStreetMap link centred on a coordinate (no API key, no account).
String osmUrl(double lat, double lon) {
  final la = lat.toStringAsFixed(5);
  final lo = lon.toStringAsFixed(5);
  return 'https://www.openstreetmap.org/?mlat=$la&mlon=$lo#map=16/$la/$lo';
}

/// Emergency alert: the grace period expired without a check-in.
OutboxMessage buildOverdueAlert(TripSession session, TrackPoint? last, DateTime now) {
  final where = last == null
      ? 'No GPS position could be recorded.'
      : 'Last known position (${_hhmm(last.time)}): '
          '${last.latitude.toStringAsFixed(5)}, ${last.longitude.toStringAsFixed(5)}.';
  return OutboxMessage(
    topic: session.contactTopic,
    title: 'TurnBack ALERT: no check-in',
    body: '${session.activity.label} trip started at ${_hhmm(session.startedAt)}. '
        'Expected back by ${_hhmm(session.deadline)}, '
        'no check-in after a ${session.graceMinutes}-minute grace period. $where',
    priority: 5,
    tags: const ['rotating_light', 'sos'],
    clickUrl: last == null ? null : osmUrl(last.latitude, last.longitude),
    createdAt: now,
  );
}

/// Follow-up sent when the user checks in after an alert already went out.
OutboxMessage buildAllClear(TripSession session, DateTime now) => OutboxMessage(
      topic: session.contactTopic,
      title: 'TurnBack: all clear',
      body: 'The traveller checked in SAFE at ${_hhmm(now)}. '
          'Please disregard the previous alert.',
      priority: 4,
      tags: const ['white_check_mark'],
      createdAt: now,
    );

/// Harmless message used by the "Send test" button of the Contacts screen.
OutboxMessage buildTestMessage(Contact contact, DateTime now) => OutboxMessage(
      topic: contact.topic,
      title: 'TurnBack test',
      body: 'Hello ${contact.name}! This is a test notification from TurnBack. '
          'Real alerts will arrive on this channel.',
      priority: 3,
      tags: const ['test_tube'],
      createdAt: now,
    );
