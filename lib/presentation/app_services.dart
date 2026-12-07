/// Composition root: builds the object graph once and hands it to the UI.
library;

import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';

import '../data/app_database.dart';
import '../data/device_services.dart';
import '../data/ntfy_gateway.dart';
import '../data/sqlite_repositories.dart';
import '../domain/models.dart';
import '../domain/outbox_service.dart';
import '../domain/ports.dart';
import 'session_controller.dart';

/// User preferences, persisted in the settings table.
class AppSettings extends ChangeNotifier {
  AppSettings(this._repo);
  final SettingsRepository _repo;

  bool demoMode = false;
  int graceMinutes = 15;
  String ntfyServer = NtfyGateway.defaultServer;

  Future<void> load() async {
    demoMode = await _repo.read('demo_mode') == '1';
    graceMinutes = int.tryParse(await _repo.read('grace_minutes') ?? '') ?? 15;
    ntfyServer = await _repo.read('ntfy_server') ?? NtfyGateway.defaultServer;
    notifyListeners();
  }

  Future<void> setDemoMode(bool value) async {
    demoMode = value;
    await _repo.write('demo_mode', value ? '1' : '0');
    notifyListeners();
  }

  Future<void> setGraceMinutes(int value) async {
    graceMinutes = value;
    await _repo.write('grace_minutes', '$value');
    notifyListeners();
  }

  Future<void> setNtfyServer(String value) async {
    ntfyServer = value;
    await _repo.write('ntfy_server', value);
    notifyListeners();
  }

  static bool isValidServer(String url) {
    final uri = Uri.tryParse(url);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }
}

/// Contact list state (loading / error / data).
class ContactsModel extends ChangeNotifier {
  ContactsModel(this._repo);
  final ContactRepository _repo;

  List<Contact> contacts = const [];
  bool loading = true;
  String? error;

  Future<void> load() async {
    try {
      contacts = await _repo.all();
      error = null;
    } catch (e) {
      error = 'Could not read contacts.';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> save(Contact contact) async {
    await _repo.save(contact);
    await load();
  }

  Future<void> delete(int id) async {
    await _repo.delete(id);
    await load();
  }
}

class AppServices {
  AppServices._({
    required this.sessions,
    required this.settings,
    required this.contacts,
    required this.gateway,
    required this.controller,
  });

  final SessionRepository sessions;
  final AppSettings settings;
  final ContactsModel contacts;
  final AlertGateway gateway;
  final SessionController controller;

  static Future<AppServices> create() async {
    final database = await AppDatabase.open();
    final db = database.db;
    final sessions = SqliteSessionRepository(db);
    final settings = AppSettings(SqliteSettingsRepository(db));
    await settings.load();
    final contacts = ContactsModel(SqliteContactRepository(db));
    await contacts.load();
    final gateway = NtfyGateway(serverUrl: () async => settings.ntfyServer);
    final controller = SessionController(
      sessions: sessions,
      outbox: OutboxService(SqliteOutboxRepository(db), gateway),
      clockFactory: (demo) => demo ? AcceleratedClock() : SystemClock(),
      locationFactory: (demo, clock, activity) =>
          demo ? SimulatedLocationSource(clock, activity) : GpsLocationSource(),
      alarm: AssetAlarmSounder(),
    );
    await controller.restore();
    return AppServices._(
      sessions: sessions,
      settings: settings,
      contacts: contacts,
      gateway: gateway,
      controller: controller,
    );
  }

  Future<void> openAppSettings() => Geolocator.openAppSettings();
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}

/// Gives every screen access to [AppServices] through the widget tree.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});
  final AppServices services;

  static AppServices of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.services;

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}
