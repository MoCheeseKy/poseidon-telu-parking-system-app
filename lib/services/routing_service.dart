import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';
import 'package:poseidon/data/models/building.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/data/models/route_info.dart';
import 'package:url_launcher/url_launcher.dart';

typedef UrlLauncherFn = Future<bool> Function(Uri url, {LaunchMode mode});

class RoutingService {
  static const List<String> _osrmBaseUrls = [
    'https://router.project-osrm.org',
    'https://routing.openstreetmap.de/routed-car',
  ];
  static const Duration _requestTimeout = Duration(seconds: 10);

  final Dio _dio;
  final bool _useInjectedDio;
  final UrlLauncherFn _urlLauncher;

  RoutingService({
    Dio? dio,
    UrlLauncherFn? urlLauncher,
  }) : _useInjectedDio = dio != null,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               // Note: Do NOT set sendTimeout on GET-only Dio clients because
               // Dio 5 throws on Flutter Web XHR for bodyless GET requests.
               connectTimeout: _requestTimeout,
               receiveTimeout: _requestTimeout,
               responseType: ResponseType.json,
             ),
           ),
       _urlLauncher = urlLauncher ?? _defaultLaunchUrl;

  static Future<bool> _defaultLaunchUrl(
    Uri url, {
    LaunchMode mode = LaunchMode.platformDefault,
  }) {
    return launchUrl(url, mode: mode);
  }

  /// Fetches a road-snapped route between [origin] and [destination] via OSRM
  /// with automatic failover across reliable public OSRM mirrors.
  /// Gracefully falls back to a straight-line [RouteInfo] only if all endpoints fail.
  Future<RouteInfo> fetchRoute({
    required LatLng origin,
    required LatLng destination,
    VehicleType vehicleType = VehicleType.motor,
  }) async {
    if (!Building.isValidCoordinate(origin.latitude, origin.longitude) ||
        !Building.isValidCoordinate(
          destination.latitude,
          destination.longitude,
        )) {
      return RouteInfo.straightLineFallback(
        origin: origin,
        destination: destination,
      );
    }

    final routePath =
        '/route/v1/driving/${origin.longitude},${origin.latitude};'
        '${destination.longitude},${destination.latitude}';
    const queryParams = {
      'overview': 'full',
      'geometries': 'geojson',
    };

    final candidates = _useInjectedDio
        ? <String>[routePath]
        : _osrmBaseUrls.map((base) => '$base$routePath').toList();

    for (final url in candidates) {
      try {
        final response = await _dio.get<dynamic>(
          url,
          queryParameters: queryParams,
        );
        final decoded = _normalizeResponseMap(response.data);
        final parsed = parseOsrmResponse(decoded, vehicleType: vehicleType);
        if (parsed != null) {
          return parsed;
        }
      } catch (_) {
        // Try next routing endpoint before falling back.
      }
    }

    return RouteInfo.straightLineFallback(
      origin: origin,
      destination: destination,
    );
  }

  static Map<String, dynamic>? _normalizeResponseMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  /// Parses an OSRM GeoJSON route payload into [RouteInfo].
  /// Returns null if the payload does not contain a valid route geometry.
  static RouteInfo? parseOsrmResponse(
    Map<String, dynamic>? data, {
    VehicleType vehicleType = VehicleType.motor,
  }) {
    if (data == null) return null;
    if (data['code'] != null && data['code'] != 'Ok') return null;

    final routes = data['routes'];
    if (routes is! List || routes.isEmpty) return null;

    final primaryRoute = routes.first;
    if (primaryRoute is! Map) return null;

    final geometry = primaryRoute['geometry'];
    if (geometry is! Map) return null;

    final rawCoords = geometry['coordinates'];
    if (rawCoords is! List || rawCoords.length < 2) return null;

    final points = <LatLng>[];
    for (final coord in rawCoords) {
      if (coord is List && coord.length >= 2) {
        final lon = (coord[0] as num?)?.toDouble();
        final lat = (coord[1] as num?)?.toDouble();
        if (lat != null &&
            lon != null &&
            Building.isValidCoordinate(lat, lon)) {
          points.add(LatLng(lat, lon));
        }
      }
    }

    if (points.length < 2) return null;

    final distanceMeters = (primaryRoute['distance'] as num?)?.toDouble();
    final durationSeconds = (primaryRoute['duration'] as num?)?.toDouble();

    if (distanceMeters == null || !distanceMeters.isFinite) {
      return null;
    }

    final rawDuration =
        durationSeconds != null && durationSeconds.isFinite && durationSeconds > 0
        ? durationSeconds
        : (distanceMeters / 8.3); // ~30 km/h urban fallback

    // Motorcycles typically navigate campus/Bandung traffic slightly faster
    // than OSRM's default car profile while keeping minimum 60s.
    final adjustedDuration = vehicleType == VehicleType.motor
        ? (rawDuration * 0.88).clamp(60.0, double.infinity)
        : rawDuration.clamp(60.0, double.infinity);

    return RouteInfo(
      points: List<LatLng>.unmodifiable(points),
      distanceMeters: distanceMeters,
      durationSeconds: adjustedDuration,
      isRoadRoute: true,
    );
  }

  /// Builds a cross-platform Google Maps directions URI.
  static Uri buildGoogleMapsDirectionsUri({
    required ParkingLocation destination,
    LatLng? origin,
  }) {
    final travelMode = destination.vehicleType == VehicleType.motor
        ? 'two-wheeler'
        : 'driving';

    final params = <String, String>{
      'api': '1',
      'destination': '${destination.latitude},${destination.longitude}',
      'travelmode': travelMode,
    };

    if (origin != null &&
        Building.isValidCoordinate(origin.latitude, origin.longitude)) {
      params['origin'] = '${origin.latitude},${origin.longitude}';
    }

    return Uri.https('www.google.com', '/maps/dir/', params);
  }

  /// Launches Google Maps (native app on mobile or browser tab on web).
  Future<bool> openExternalGoogleMaps({
    required ParkingLocation destination,
    LatLng? origin,
  }) async {
    if (!destination.hasValidCoordinates) return false;
    final uri = buildGoogleMapsDirectionsUri(
      destination: destination,
      origin: origin,
    );

    try {
      final launchedExternal = await _urlLauncher(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launchedExternal) return true;
    } catch (_) {
      // Fall back to platformDefault below (e.g. web or simulator without Maps app).
    }

    try {
      return await _urlLauncher(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      return false;
    }
  }
}
