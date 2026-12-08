/// SQLite implementations of the domain repositories.
library;

import 'package:sqflite/sqflite.dart';

import '../domain/models.dart';
import '../domain/ports.dart';

int _ms(DateTime t) => t.millisecondsSinceEpoch;
DateTime _dt(Object? ms) => DateTime.fromMillisecondsSinceEpoch(ms as int);
DateTime? _dtOrNull(Object? ms) => ms == null ? null : _dt(ms);

class SqliteSessionRepository implements SessionRepository {
  SqliteSessionRepository(this._db);
  final Database _db;

  @override
  Future<void> save(TripSession s) async {
    // UPDATE first, INSERT only for a new session. "INSERT OR REPLACE" would
    // delete the row first, and ON DELETE CASCADE would erase its GPS points.
    final row = {
      'id': s.id,
      'activity': s.activity.name,
      'started_at': _ms(s.startedAt),
      'deadline': _ms(s.deadline),
      'grace_minutes': s.graceMinutes,
      'status': s.status.name,
      'contact_name': s.contactName,
      'contact_topic': s.contactTopic,
      'is_demo': s.isDemo ? 1 : 0,
      'origin_lat': s.originLat,
      'origin_lon': s.originLon,
      'ended_at': s.endedAt == null ? null : _ms(s.endedAt!),
      'alert_sent_at': s.alertSentAt == null ? null : _ms(s.alertSentAt!),
    };
    final updated = await _db.update(
      'sessions',
      row,
      where: 'id = ?',
      whereArgs: [s.id],
    );
    if (updated == 0) await _db.insert('sessions', row);
  }

  TripSession _fromRow(Map<String, Object?> r) => TripSession(
    id: r['id'] as String,
    activity: ActivityType.fromName(r['activity'] as String),
    startedAt: _dt(r['started_at']),
    deadline: _dt(r['deadline']),
    graceMinutes: r['grace_minutes'] as int,
    status: SessionStatus.fromName(r['status'] as String),
    contactName: r['contact_name'] as String,
    contactTopic: r['contact_topic'] as String,
    isDemo: r['is_demo'] == 1,
    originLat: r['origin_lat'] as double?,
    originLon: r['origin_lon'] as double?,
    endedAt: _dtOrNull(r['ended_at']),
    alertSentAt: _dtOrNull(r['alert_sent_at']),
  );

  @override
  Future<TripSession?> findRunning() async {
    final rows = await _db.query(
      'sessions',
      where: 'status != ?',
      whereArgs: [SessionStatus.completed.name],
      orderBy: 'started_at DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  @override
  Future<List<TripSession>> history() async {
    final rows = await _db.query(
      'sessions',
      orderBy: 'started_at DESC',
      limit: 100,
    );
    return rows.map(_fromRow).toList();
  }

  @override
  Future<void> addPoint(String sessionId, TrackPoint p) =>
      _db.insert('track_points', {
        'session_id': sessionId,
        'latitude': p.latitude,
        'longitude': p.longitude,
        'accuracy_m': p.accuracyM,
        'recorded_at': _ms(p.time),
      });

  @override
  Future<List<TrackPoint>> pointsOf(String sessionId) async {
    final rows = await _db.query(
      'track_points',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'recorded_at',
    );
    return rows
        .map(
          (r) => TrackPoint(
            latitude: r['latitude'] as double,
            longitude: r['longitude'] as double,
            accuracyM: (r['accuracy_m'] as num).toDouble(),
            time: _dt(r['recorded_at']),
          ),
        )
        .toList();
  }
}

class SqliteContactRepository implements ContactRepository {
  SqliteContactRepository(this._db);
  final Database _db;

  @override
  Future<List<Contact>> all() async {
    final rows = await _db.query('contacts', orderBy: 'name COLLATE NOCASE');
    return rows
        .map(
          (r) => Contact(
            id: r['id'] as int,
            name: r['name'] as String,
            topic: r['topic'] as String,
          ),
        )
        .toList();
  }

  @override
  Future<void> save(Contact c) async {
    final values = {'name': c.name, 'topic': c.topic};
    if (c.id == null) {
      await _db.insert('contacts', values);
    } else {
      await _db.update('contacts', values, where: 'id = ?', whereArgs: [c.id]);
    }
  }

  @override
  Future<void> delete(int id) =>
      _db.delete('contacts', where: 'id = ?', whereArgs: [id]);
}

class SqliteOutboxRepository implements OutboxRepository {
  SqliteOutboxRepository(this._db);
  final Database _db;

  @override
  Future<void> enqueue(OutboxMessage m) => _db.insert('outbox', {
    'topic': m.topic,
    'title': m.title,
    'body': m.body,
    'priority': m.priority,
    'tags': m.tags.join(','),
    'click_url': m.clickUrl,
    'created_at': _ms(m.createdAt),
  });

  @override
  Future<List<OutboxMessage>> pending() async {
    final rows = await _db.query(
      'outbox',
      where: 'sent_at IS NULL',
      orderBy: 'id',
    );
    return rows
        .map(
          (r) => OutboxMessage(
            id: r['id'] as int,
            topic: r['topic'] as String,
            title: r['title'] as String,
            body: r['body'] as String,
            priority: r['priority'] as int,
            tags: (r['tags'] as String)
                .split(',')
                .where((t) => t.isNotEmpty)
                .toList(),
            clickUrl: r['click_url'] as String?,
            createdAt: _dt(r['created_at']),
            retryCount: r['retry_count'] as int,
          ),
        )
        .toList();
  }

  @override
  Future<void> markSent(int id, DateTime at) => _db.update(
    'outbox',
    {'sent_at': _ms(at)},
    where: 'id = ?',
    whereArgs: [id],
  );

  @override
  Future<void> recordFailure(int id) => _db.rawUpdate(
    'UPDATE outbox SET retry_count = retry_count + 1 WHERE id = ?',
    [id],
  );
}

class SqliteSettingsRepository implements SettingsRepository {
  SqliteSettingsRepository(this._db);
  final Database _db;

  @override
  Future<String?> read(String key) async {
    final rows = await _db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  @override
  Future<void> write(String key, String value) => _db.insert('settings', {
    'key': key,
    'value': value,
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}
