/// The Return Clock: the on-device decision logic of TurnBack.
/// Pure functions only, so every rule is unit-testable without a phone.
library;

import 'dart:math' as math;

import 'models.dart';

const double _earthRadiusKm = 6371.0;

/// Safety margin added to the estimated return time (10 %).
const double safetyMargin = 1.10;

/// Speed is averaged over this rolling window of GPS points.
const Duration speedWindow = Duration(minutes: 15);

/// Great-circle distance between two GPS coordinates (Haversine formula).
double haversineKm(double lat1, double lon1, double lat2, double lon2) {
  double rad(double deg) => deg * math.pi / 180.0;
  final dLat = rad(lat2 - lat1);
  final dLon = rad(lon2 - lon1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLon / 2), 2);
  return 2 * _earthRadiusKm * math.asin(math.min(1.0, math.sqrt(a)));
}

/// Average speed over the last [speedWindow], clamped to the activity bounds.
/// Falls back to the activity default when there is not enough data.
double rollingSpeedKmh(List<TrackPoint> points, ActivityType activity, DateTime now) {
  final recent = points.where((p) => now.difference(p.time) <= speedWindow).toList();
  if (recent.length < 2) return activity.defaultKmh;

  var km = 0.0;
  for (var i = 1; i < recent.length; i++) {
    km += haversineKm(recent[i - 1].latitude, recent[i - 1].longitude,
        recent[i].latitude, recent[i].longitude);
  }
  final hours = recent.last.time.difference(recent.first.time).inMilliseconds / 3600000.0;
  if (hours <= 0) return activity.defaultKmh;
  return (km / hours).clamp(activity.minKmh, activity.maxKmh).toDouble();
}

/// Result of one Return Clock computation.
class ReturnEstimate {
  const ReturnEstimate({
    required this.distanceKm,
    required this.speedKmh,
    required this.returnDuration,
  });

  /// Estimated distance back to the start (straight line x detour factor).
  final double distanceKm;
  final double speedKmh;

  /// Estimated time needed to get back, safety margin included.
  final Duration returnDuration;

  /// Time left before the user must turn around. Negative = already too late.
  Duration slack(DateTime now, DateTime deadline) =>
      deadline.difference(now) - returnDuration;
}

/// Computes how long the way back would take from [current].
ReturnEstimate computeReturn({
  required double originLat,
  required double originLon,
  required TrackPoint current,
  required ActivityType activity,
  required List<TrackPoint> recentPoints,
  required DateTime now,
}) {
  final direct = haversineKm(originLat, originLon, current.latitude, current.longitude);
  final distance = direct * activity.detourFactor;
  final speed = rollingSpeedKmh(recentPoints, activity, now);
  final hours = distance / speed * safetyMargin;
  return ReturnEstimate(
    distanceKm: distance,
    speedKmh: speed,
    returnDuration: Duration(seconds: (hours * 3600).round()),
  );
}

/// The session state machine. Decides the status from the clock alone, so the
/// dead man's switch keeps working even without any GPS fix.
SessionStatus evaluateStatus({
  required DateTime now,
  required DateTime deadline,
  required int graceMinutes,
  ReturnEstimate? estimate,
}) {
  final graceEnd = deadline.add(Duration(minutes: graceMinutes));
  if (!now.isBefore(graceEnd)) return SessionStatus.alertSent;
  if (!now.isBefore(deadline)) return SessionStatus.gracePeriod;
  if (estimate != null && !now.add(estimate.returnDuration).isBefore(deadline)) {
    return SessionStatus.turnBackWarning;
  }
  return SessionStatus.active;
}
