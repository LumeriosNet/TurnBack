/// SQLite schema (local-first storage). One file, four tables + settings.
library;

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._(this.db);
  final Database db;

  static Future<AppDatabase> open() async {
    final path = p.join(await getDatabasesPath(), 'turnback.db');
    final db = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE contacts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            topic TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE sessions(
            id TEXT PRIMARY KEY,
            activity TEXT NOT NULL,
            started_at INTEGER NOT NULL,
            deadline INTEGER NOT NULL,
            grace_minutes INTEGER NOT NULL,
            status TEXT NOT NULL,
            contact_name TEXT NOT NULL,
            contact_topic TEXT NOT NULL,
            is_demo INTEGER NOT NULL DEFAULT 0,
            origin_lat REAL,
            origin_lon REAL,
            ended_at INTEGER,
            alert_sent_at INTEGER
          )''');
        await db.execute('''
          CREATE TABLE track_points(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            session_id TEXT NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            accuracy_m REAL NOT NULL,
            recorded_at INTEGER NOT NULL
          )''');
        await db.execute(
            'CREATE INDEX idx_points_session ON track_points(session_id, recorded_at)');
        await db.execute('''
          CREATE TABLE outbox(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            topic TEXT NOT NULL,
            title TEXT NOT NULL,
            body TEXT NOT NULL,
            priority INTEGER NOT NULL,
            tags TEXT NOT NULL,
            click_url TEXT,
            created_at INTEGER NOT NULL,
            retry_count INTEGER NOT NULL DEFAULT 0,
            sent_at INTEGER
          )''');
        await db.execute(
            'CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)');
      },
    );
    return AppDatabase._(db);
  }
}
