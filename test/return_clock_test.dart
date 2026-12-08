import 'package:flutter_test/flutter_test.dart';
import 'package:turnback/domain/models.dart';
import 'package:turnback/domain/return_clock.dart';

void main() {
  final t0 = DateTime(2026, 12, 11, 8);

  group('haversineKm', () {
    test('is zero for identical points', () {
      expect(haversineKm(10.77, 106.70, 10.77, 106.70), 0);
    });

    test('one degree of latitude is about 111 km', () {
      expect(haversineKm(10, 106, 11, 106), closeTo(111.19, 0.1));
    });

    test('Ho Chi Minh City to Da Lat is about 230 km in a straight line', () {
      expect(haversineKm(10.7769, 106.7009, 11.9404, 108.4583), closeTo(230, 5));
    });
  });

  group('rollingSpeedKmh', () {
    test('falls back to the activity default without enough samples', () {
      expect(rollingSpeedKmh([], ActivityType.hiking, t0), 3.5);
    });

    test('averages distance over time inside the window', () {
      // 0.045 degree of latitude = about 5 km, covered in 1 hour... but only
      // the last 15 minutes count, so we feed 15 minutes at 20 km/h (cycling).
      final points = [
        TrackPoint(latitude: 10.0, longitude: 106, time: t0),
        TrackPoint(latitude: 10.04497, longitude: 106, time: t0.add(const Duration(minutes: 15))),
      ];
      final v = rollingSpeedKmh(points, ActivityType.cycling, t0.add(const Duration(minutes: 15)));
      expect(v, closeTo(20, 0.2));
    });

    test('clamps a standstill to the activity minimum', () {
      final points = [
        TrackPoint(latitude: 10, longitude: 106, time: t0),
        TrackPoint(latitude: 10, longitude: 106, time: t0.add(const Duration(minutes: 10))),
      ];
      expect(
          rollingSpeedKmh(points, ActivityType.motorbike, t0.add(const Duration(minutes: 10))),
          ActivityType.motorbike.minKmh);
    });

    test('ignores samples older than the 15-minute window', () {
      final points = [
        TrackPoint(latitude: 9, longitude: 106, time: t0.subtract(const Duration(hours: 2))),
        TrackPoint(latitude: 10, longitude: 106, time: t0),
      ];
      expect(rollingSpeedKmh(points, ActivityType.hiking, t0), 3.5);
    });
  });

  group('computeReturn', () {
    test('applies detour factor and 10% safety margin', () {
      // 10 km straight line, hiking: 10 * 1.35 = 13.5 km at 3.5 km/h default
      // = 3.857 h, +10% = 4.243 h = 15274 s.
      final current = TrackPoint(latitude: 10.08993, longitude: 106, time: t0);
      final e = computeReturn(
        originLat: 10,
        originLon: 106,
        current: current,
        activity: ActivityType.hiking,
        recentPoints: [current],
        now: t0,
      );
      expect(e.distanceKm, closeTo(13.5, 0.05));
      expect(e.speedKmh, 3.5);
      expect(e.returnDuration.inSeconds, closeTo(15274, 60));
    });

    test('NFR-02: one computation stays far below the 1 s refresh period', () {
      final points = [
        for (var i = 0; i < 180; i++)
          TrackPoint(
              latitude: 10 + i * 0.0005,
              longitude: 106,
              time: t0.add(Duration(seconds: 5 * i))),
      ];
      final now = points.last.time;
      final watch = Stopwatch()..start();
      for (var i = 0; i < 1000; i++) {
        computeReturn(
            originLat: 10,
            originLon: 106,
            current: points.last,
            activity: ActivityType.hiking,
            recentPoints: points,
            now: now);
      }
      watch.stop();
      expect(watch.elapsedMilliseconds, lessThan(500));
    });

    test('slack is the time left before the user must turn around', () {
      const e = ReturnEstimate(
          distanceKm: 10, speedKmh: 10, returnDuration: Duration(hours: 1));
      expect(e.slack(t0, t0.add(const Duration(hours: 3))), const Duration(hours: 2));
    });
  });

  group('evaluateStatus (session state machine)', () {
    final deadline = DateTime(2026, 12, 11, 18, 30);
    const oneHourBack = ReturnEstimate(
        distanceKm: 35, speedKmh: 35, returnDuration: Duration(hours: 1));

    SessionStatus at(DateTime now, {ReturnEstimate? estimate = oneHourBack}) =>
        evaluateStatus(now: now, deadline: deadline, graceMinutes: 15, estimate: estimate);

    test('ACTIVE while the way back fits before the deadline', () {
      expect(at(DateTime(2026, 12, 11, 17, 29)), SessionStatus.active);
    });

    test('TURN BACK WARNING when now + return time reaches the deadline', () {
      expect(at(DateTime(2026, 12, 11, 17, 30)), SessionStatus.turnBackWarning);
    });

    test('GRACE PERIOD starts exactly at the deadline', () {
      expect(at(DateTime(2026, 12, 11, 18, 30)), SessionStatus.gracePeriod);
      expect(at(DateTime(2026, 12, 11, 18, 44, 59)), SessionStatus.gracePeriod);
    });

    test('ALERT when the 15-minute grace period expires', () {
      expect(at(DateTime(2026, 12, 11, 18, 45)), SessionStatus.alertSent);
    });

    test('works without any GPS fix (dead man\'s switch is clock-only)', () {
      expect(at(DateTime(2026, 12, 11, 17, 45), estimate: null), SessionStatus.active);
      expect(at(DateTime(2026, 12, 11, 18, 45), estimate: null), SessionStatus.alertSent);
    });
  });
}
