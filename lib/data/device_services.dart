/// Device-backed implementations: clocks, GPS, simulated GPS, alarm sound.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:geolocator/geolocator.dart' hide ActivityType;

import '../domain/models.dart';
import '../domain/ports.dart';

class SystemClock implements Clock {
  @override
  DateTime now() => DateTime.now();
}

/// Demo clock: one real second counts as one session minute (60x).
class AcceleratedClock implements Clock {
  AcceleratedClock({this.factor = 60}) : _start = DateTime.now();
  final int factor;
  final DateTime _start;

  @override
  DateTime now() {
    final real = DateTime.now().difference(_start);
    return _start.add(real * factor);
  }
}

/// Real GPS through the platform location service.
class GpsLocationSource implements LocationSource {
  @override
  Future<LocationAccess> ensureAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceDisabled;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      // Asked in context: only when the user starts a protection session.
      permission = await Geolocator.requestPermission();
    }
    return switch (permission) {
      LocationPermission.denied => LocationAccess.denied,
      LocationPermission.deniedForever => LocationAccess.deniedForever,
      _ => LocationAccess.granted,
    };
  }

  @override
  Stream<TrackPoint> positions() => Geolocator.getPositionStream(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5,
          intervalDuration: const Duration(seconds: 5),
        ),
      ).map((p) => TrackPoint(
            latitude: p.latitude,
            longitude: p.longitude,
            accuracyM: p.accuracy,
            time: DateTime.now(),
          ));
}

/// Simulated trip for the demo mode: leaves Ho Chi Minh City heading
/// north-east at the default speed of the activity, on the demo clock.
class SimulatedLocationSource implements LocationSource {
  SimulatedLocationSource(this._clock, this._activity);
  final Clock _clock;
  final ActivityType _activity;

  static const double _originLat = 10.7769;
  static const double _originLon = 106.7009;
  static const double _bearingDeg = 45;

  @override
  Future<LocationAccess> ensureAccess() async => LocationAccess.granted;

  @override
  Stream<TrackPoint> positions() {
    final start = _clock.now();
    TrackPoint at(DateTime t) {
      final hours = t.difference(start).inMilliseconds / 3600000.0;
      final km = _activity.defaultKmh * hours;
      final b = _bearingDeg * math.pi / 180;
      final dLat = km / 111.19 * math.cos(b);
      final dLon = km / (111.19 * math.cos(_originLat * math.pi / 180)) * math.sin(b);
      return TrackPoint(
          latitude: _originLat + dLat, longitude: _originLon + dLon, accuracyM: 5, time: t);
    }

    return Stream<TrackPoint>.periodic(const Duration(seconds: 1), (_) => at(_clock.now()));
  }
}

/// Loops the bundled alarm sound during the grace period.
class AssetAlarmSounder implements AlarmSounder {
  final AudioPlayer _player = AudioPlayer();

  @override
  Future<void> start() async {
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource('alarm.wav'), volume: 1.0);
    } catch (_) {
      // Sound is best effort: the visual alarm must still work.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }
}
