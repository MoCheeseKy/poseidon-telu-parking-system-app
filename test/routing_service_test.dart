import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/data/models/route_info.dart';
import 'package:poseidon/services/routing_service.dart';
import 'package:url_launcher/url_launcher.dart';

class _StubDio extends DioMixin implements Dio {
  final Future<Response<dynamic>> Function(RequestOptions options) onGet;

  _StubDio(this.onGet);

  @override
  Future<Response<T>> get<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    final res = await onGet(
      RequestOptions(path: path, queryParameters: queryParameters),
    );
    return Response<T>(
      requestOptions: res.requestOptions,
      data: res.data as T?,
      statusCode: res.statusCode,
    );
  }
}

void main() {
  const origin = LatLng(-6.973500, 107.630500);
  const destination = LatLng(-6.969603, 107.629208);

  group('RoutingService.parseOsrmResponse', () {
    test('parses valid OSRM GeoJSON payload into road RouteInfo', () {
      final payload = {
        'code': 'Ok',
        'routes': [
          {
            'distance': 1420.5,
            'duration': 240.0,
            'geometry': {
              'type': 'LineString',
              'coordinates': [
                [107.630500, -6.973500],
                [107.630100, -6.971800],
                [107.629208, -6.969603],
              ],
            },
          },
        ],
      };

      final route = RoutingService.parseOsrmResponse(
        payload,
        vehicleType: VehicleType.motor,
      );

      expect(route, isNotNull);
      expect(route!.isRoadRoute, isTrue);
      expect(route.points.length, 3);
      expect(route.points.first.latitude, closeTo(-6.973500, 1e-6));
      expect(route.points.first.longitude, closeTo(107.630500, 1e-6));
      expect(route.points.last.latitude, closeTo(-6.969603, 1e-6));
      expect(route.distanceMeters, closeTo(1420.5, 0.1));
      expect(route.formattedDistance, '1,4 km');
      expect(route.formattedDuration, '~4 mnt');
      expect(route.formattedCompactSummary, '1,4 km (~4 mnt)');
      expect(route.formattedMapBanner, '1,4 km (~4 mnt)');
    });

    test('returns null when OSRM payload has invalid code or geometry', () {
      expect(
        RoutingService.parseOsrmResponse({'code': 'NoRoute', 'routes': []}),
        isNull,
      );
      expect(
        RoutingService.parseOsrmResponse({
          'code': 'Ok',
          'routes': [
            {
              'distance': 100,
              'duration': 20,
              'geometry': {
                'coordinates': [
                  [107.630500, -6.973500],
                ],
              },
            },
          ],
        }),
        isNull,
      );
    });
  });

  group('RoutingService.fetchRoute', () {
    test('returns road route when OSRM succeeds', () async {
      final dio = _StubDio((options) async {
        expect(options.path, contains('/route/v1/driving/'));
        expect(options.queryParameters['geometries'], 'geojson');
        return Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 200,
          data: {
            'code': 'Ok',
            'routes': [
              {
                'distance': 650.0,
                'duration': 120.0,
                'geometry': {
                  'coordinates': [
                    [107.630500, -6.973500],
                    [107.629800, -6.971200],
                    [107.629208, -6.969603],
                  ],
                },
              },
            ],
          },
        );
      });

      final service = RoutingService(dio: dio);
      final route = await service.fetchRoute(
        origin: origin,
        destination: destination,
        vehicleType: VehicleType.mobil,
      );

      expect(route.isRoadRoute, isTrue);
      expect(route.points.length, 3);
      expect(route.formattedDistance, '650 m');
      expect(route.formattedDuration, '~2 mnt');
    });

    test('falls back to straight-line route when OSRM fails', () async {
      final dio = _StubDio((options) async {
        throw DioException(requestOptions: options);
      });

      final service = RoutingService(dio: dio);
      final route = await service.fetchRoute(
        origin: origin,
        destination: destination,
      );

      expect(route.isRoadRoute, isFalse);
      expect(route.points, [origin, destination]);
      expect(route.distanceMeters, greaterThan(0));
      expect(route.formattedMapBanner, contains('offline fallback'));
    });
  });

  group('Google Maps URI & launch', () {
    const motorSpot = ParkingLocation(
      id: 'tult_motor',
      name: 'Parkiran TULT (Motor)',
      vehicleType: VehicleType.motor,
      availableSlots: 84,
      occupiedSlots: 166,
      totalSlots: 250,
      status: ParkingStatus.available,
      latitude: -6.969603,
      longitude: 107.629208,
    );

    const carSpot = ParkingLocation(
      id: 'tult_mobil',
      name: 'Parkiran TULT (Mobil)',
      vehicleType: VehicleType.mobil,
      availableSlots: 12,
      occupiedSlots: 38,
      totalSlots: 50,
      status: ParkingStatus.warning,
      latitude: -6.969500,
      longitude: 107.629000,
    );

    test('builds correct directions URI for motor and mobil', () {
      final motorUri = RoutingService.buildGoogleMapsDirectionsUri(
        destination: motorSpot,
        origin: origin,
      );
      expect(motorUri.host, 'www.google.com');
      expect(motorUri.path, '/maps/dir/');
      expect(motorUri.queryParameters['api'], '1');
      expect(motorUri.queryParameters['travelmode'], 'two-wheeler');
      expect(motorUri.queryParameters['origin'], '-6.9735,107.6305');
      expect(motorUri.queryParameters['destination'], '-6.969603,107.629208');

      final carUri = RoutingService.buildGoogleMapsDirectionsUri(
        destination: carSpot,
      );
      expect(carUri.queryParameters['travelmode'], 'driving');
      expect(carUri.queryParameters.containsKey('origin'), isFalse);
    });

    test('openExternalGoogleMaps falls back to platformDefault if external fails', () async {
      final calls = <LaunchMode>[];
      final service = RoutingService(
        urlLauncher: (uri, {mode = LaunchMode.platformDefault}) async {
          calls.add(mode);
          return mode == LaunchMode.platformDefault;
        },
      );

      final result = await service.openExternalGoogleMaps(
        destination: motorSpot,
        origin: origin,
      );

      expect(result, isTrue);
      expect(calls, [LaunchMode.externalApplication, LaunchMode.platformDefault]);
    });
  });

  group('RouteInfo formatting', () {
    test('formats durations over an hour cleanly', () {
      const info = RouteInfo(
        points: [origin, destination],
        distanceMeters: 12460,
        durationSeconds: 4500,
        isRoadRoute: true,
      );
      expect(info.formattedDistance, '12,5 km');
      expect(info.formattedDuration, '~1 jam 15 mnt');
    });
  });
}
