import 'dart:math' as math;

/// Pure geospatial distance and bearing helpers for route planning.
class GeoDistance {
  GeoDistance._();

  static const double earthRadiusKm = 6371.0;

  /// Great-circle distance between two coordinates in kilometers (Haversine).
  static double haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final sinHalfLat = math.sin(dLat / 2);
    final sinHalfLon = math.sin(dLon / 2);
    final a = sinHalfLat * sinHalfLat +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            sinHalfLon *
            sinHalfLon;
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  /// Initial forward azimuth (bearing) from point 1 to point 2 in [0, 360).
  static double bearingDegrees(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final phi1 = _toRadians(lat1);
    final phi2 = _toRadians(lat2);
    final deltaLambda = _toRadians(lon2 - lon1);
    final y = math.sin(deltaLambda) * math.cos(phi2);
    final x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(deltaLambda);
    final theta = math.atan2(y, x);
    return (_toDegrees(theta) + 360.0) % 360.0;
  }

  /// Converts a bearing in degrees to an 8-point compass direction.
  static String compassDirection(double bearingDeg) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final normalized = ((bearingDeg % 360.0) + 360.0) % 360.0;
    final index = ((normalized + 22.5) / 45.0).floor() % 8;
    return directions[index];
  }

  /// Formats distances under 1 km in meters and larger ones in km.
  static String formatDistance(double km) {
    if (km < 1.0) {
      return '${(km * 1000).round()} m';
    }
    return '${km.toStringAsFixed(1)} km';
  }

  /// Estimates driving duration in minutes at [speedKmh] plus [stopHandlingMin].
  static int estimateEtaMinutes({
    required double distanceKm,
    required int stopCount,
    double speedKmh = 25.0,
    int stopHandlingMin = 8,
  }) {
    if (stopCount <= 0) return 0;
    final driveMinutes = speedKmh > 0 ? (distanceKm / speedKmh) * 60.0 : 0.0;
    final handlingMinutes = math.max(0, stopCount - 1) * stopHandlingMin;
    return (driveMinutes + handlingMinutes).round();
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180.0;
  static double _toDegrees(double radians) => radians * 180.0 / math.pi;
}
