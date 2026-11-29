/// Ports: the interfaces the domain needs. The data layer implements them
/// (Dependency Inversion): the domain never imports SQLite, HTTP or GPS code.
library;

import 'models.dart';

abstract class SessionRepository {
  Future<void> save(TripSession session);
  Future<TripSession?> findRunning();
  Future<List<TripSession>> history();
  Future<void> addPoint(String sessionId, TrackPoint point);
  Future<List<TrackPoint>> pointsOf(String sessionId);
}

abstract class ContactRepository {
  Future<List<Contact>> all();
  Future<void> save(Contact contact);
  Future<void> delete(int id);
}

abstract class OutboxRepository {
  Future<void> enqueue(OutboxMessage message);
  Future<List<OutboxMessage>> pending();
  Future<void> markSent(int id, DateTime at);
  Future<void> recordFailure(int id);
}

abstract class SettingsRepository {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

/// Remote channel that delivers one message. Throws when delivery fails.
abstract class AlertGateway {
  Future<void> send(OutboxMessage message);
}

enum LocationAccess { granted, denied, deniedForever, serviceDisabled }

abstract class LocationSource {
  /// Asks for the permission if needed and reports the outcome.
  Future<LocationAccess> ensureAccess();
  Stream<TrackPoint> positions();
}

/// Time source. Swappable so the demo mode can run 60x faster.
abstract class Clock {
  DateTime now();
}

/// Audible alarm of the grace period.
abstract class AlarmSounder {
  Future<void> start();
  Future<void> stop();
}
