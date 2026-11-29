/// Domain entities. Pure Dart: no Flutter, no database, no network imports.
library;

/// Outdoor activity. Each one carries the constants used by the Return Clock.
enum ActivityType {
  hiking('Hiking', detourFactor: 1.35, minKmh: 2, maxKmh: 6, defaultKmh: 3.5),
  cycling('Cycling', detourFactor: 1.25, minKmh: 8, maxKmh: 35, defaultKmh: 15),
  motorbike('Motorbike', detourFactor: 1.20, minKmh: 15, maxKmh: 90, defaultKmh: 35);

  const ActivityType(
    this.label, {
    required this.detourFactor,
    required this.minKmh,
    required this.maxKmh,
    required this.defaultKmh,
  });

  final String label;

  /// Real paths are longer than the straight line: multiply by this factor.
  final double detourFactor;

  /// Plausible speed bounds; samples outside are clamped (stops, GPS jitter).
  final double minKmh;
  final double maxKmh;

  /// Speed assumed before enough GPS samples exist.
  final double defaultKmh;

  static ActivityType fromName(String name) =>
      values.firstWhere((a) => a.name == name, orElse: () => hiking);
}

/// Life cycle of a protection session.
enum SessionStatus {
  /// On time: the user can still get back before the deadline.
  active,

  /// Getting back now would take as long as the time left: turn around.
  turnBackWarning,

  /// Deadline passed without check-in; the alarm rings until the grace ends.
  gracePeriod,

  /// Grace expired: the emergency alert has been queued for the contact.
  alertSent,

  /// The user checked in ("I am back").
  completed;

  bool get isRunning => this != completed;

  static SessionStatus fromName(String name) =>
      values.firstWhere((s) => s.name == name, orElse: () => completed);
}

class Contact {
  const Contact({this.id, required this.name, required this.topic});

  final int? id;
  final String name;

  /// ntfy topic the contact subscribes to (acts as a shared secret).
  final String topic;

  /// Topic rule from the ntfy API: letters, digits, '_' and '-', 6-64 chars.
  static bool isValidTopic(String topic) =>
      RegExp(r'^[A-Za-z0-9_-]{6,64}$').hasMatch(topic);
}

class TrackPoint {
  const TrackPoint({
    required this.latitude,
    required this.longitude,
    required this.time,
    this.accuracyM = 0,
  });

  final double latitude;
  final double longitude;
  final DateTime time;
  final double accuracyM;
}

class TripSession {
  const TripSession({
    required this.id,
    required this.activity,
    required this.startedAt,
    required this.deadline,
    required this.graceMinutes,
    required this.status,
    required this.contactName,
    required this.contactTopic,
    this.isDemo = false,
    this.originLat,
    this.originLon,
    this.endedAt,
    this.alertSentAt,
  });

  final String id;
  final ActivityType activity;
  final DateTime startedAt;
  final DateTime deadline;
  final int graceMinutes;
  final SessionStatus status;
  final String contactName;
  final String contactTopic;
  final bool isDemo;

  /// Start point, fixed by the first GPS fix of the session.
  final double? originLat;
  final double? originLon;
  final DateTime? endedAt;
  final DateTime? alertSentAt;

  DateTime get graceEnd => deadline.add(Duration(minutes: graceMinutes));
  bool get hasOrigin => originLat != null && originLon != null;

  TripSession copyWith({
    DateTime? deadline,
    SessionStatus? status,
    double? originLat,
    double? originLon,
    DateTime? endedAt,
    DateTime? alertSentAt,
  }) =>
      TripSession(
        id: id,
        activity: activity,
        startedAt: startedAt,
        deadline: deadline ?? this.deadline,
        graceMinutes: graceMinutes,
        status: status ?? this.status,
        contactName: contactName,
        contactTopic: contactTopic,
        isDemo: isDemo,
        originLat: originLat ?? this.originLat,
        originLon: originLon ?? this.originLon,
        endedAt: endedAt ?? this.endedAt,
        alertSentAt: alertSentAt ?? this.alertSentAt,
      );
}

/// A notification waiting to be delivered to the contact (Outbox pattern).
class OutboxMessage {
  const OutboxMessage({
    this.id,
    required this.topic,
    required this.title,
    required this.body,
    required this.priority,
    required this.tags,
    this.clickUrl,
    required this.createdAt,
    this.retryCount = 0,
    this.sentAt,
  });

  final int? id;
  final String topic;
  final String title;
  final String body;

  /// ntfy priority, 1 (min) to 5 (urgent).
  final int priority;
  final List<String> tags;
  final String? clickUrl;
  final DateTime createdAt;
  final int retryCount;
  final DateTime? sentAt;

  bool get isSent => sentAt != null;
}
