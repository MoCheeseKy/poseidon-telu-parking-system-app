import 'package:latlong2/latlong.dart';
import 'package:poseidon/services/recommendation_service.dart';

/// Immutable routing result representing either a road-snapped route from OSRM
/// or a straight-line fallback when road routing is unavailable.
class RouteInfo {
  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;
  final bool isRoadRoute;

  const RouteInfo({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.isRoadRoute,
  });

  factory RouteInfo.straightLineFallback({
    required LatLng origin,
    required LatLng destination,
  }) {
    final straightMeters =
        RecommendationService.calculateStraightLineDistanceMeters(
      startLatitude: origin.latitude,
      startLongitude: origin.longitude,
      endLatitude: destination.latitude,
      endLongitude: destination.longitude,
    );
    final safeMeters = straightMeters.isFinite && straightMeters >= 0
        ? straightMeters
        : 0.0;

    return RouteInfo(
      points: List<LatLng>.unmodifiable([origin, destination]),
      distanceMeters: safeMeters,
      durationSeconds: 0.0,
      isRoadRoute: false,
    );
  }

  String get formattedDistance {
    if (!isRoadRoute) {
      return RecommendationService.formatStraightLineDistance(distanceMeters);
    }
    if (!distanceMeters.isFinite || distanceMeters < 0) {
      return 'Jarak belum tersedia';
    }
    final rounded = distanceMeters.round();
    if (rounded < 1000) {
      return '$rounded m';
    }
    final km = (distanceMeters / 1000.0).toStringAsFixed(1).replaceAll('.', ',');
    return '$km km';
  }

  String get formattedDuration {
    if (!isRoadRoute || !durationSeconds.isFinite || durationSeconds <= 0) {
      return '';
    }
    final totalMinutes = (durationSeconds / 60.0).round().clamp(1, 1440);
    if (totalMinutes < 60) {
      return '~$totalMinutes mnt';
    }
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (mins == 0) {
      return '~$hours jam';
    }
    return '~$hours jam $mins mnt';
  }

  String get formattedCompactSummary {
    if (!isRoadRoute) {
      return formattedDistance;
    }
    final duration = formattedDuration;
    if (duration.isEmpty) {
      return '$formattedDistance via rute jalan';
    }
    return '$formattedDistance ($duration)';
  }

  String get formattedMapBanner {
    if (!isRoadRoute) {
      return '$formattedDistance (offline fallback)';
    }
    final duration = formattedDuration;
    if (duration.isEmpty) {
      return '$formattedDistance via rute jalan';
    }
    return '$formattedDistance ($duration)';
  }
}
