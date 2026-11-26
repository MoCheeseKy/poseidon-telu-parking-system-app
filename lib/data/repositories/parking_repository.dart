import 'package:poseidon/core/network/api_client.dart';
import 'package:poseidon/core/storage/local_cache_storage.dart';
import 'package:poseidon/data/mock/mock_parking_data.dart';
import 'package:poseidon/data/models/building_distance.dart';
import 'package:poseidon/data/models/parking_location.dart';

class ParkingDetailResult {
  final ParkingLocation location;
  final List<BuildingDistance> nearestBuildings;

  const ParkingDetailResult({
    required this.location,
    required this.nearestBuildings,
  });
}

class ParkingRepository {
  final ApiClient _client;
  final LocalCacheStorage _cache;

  ParkingRepository({
    ApiClient? client,
    LocalCacheStorage? cache,
  }) : _client = client ?? ApiClient.instance,
       _cache = cache ?? LocalCacheStorage();

  Future<List<ParkingLocation>> getParkings({VehicleType? vehicleType}) async {
    try {
      final response = await _client.get<List<dynamic>>(
        '/parkings',
        queryParameters: vehicleType != null
            ? {'vehicleType': vehicleType.name}
            : null,
      );
      final rawList = (response.data ?? [])
          .whereType<Map<String, dynamic>>()
          .toList();
      final locations = rawList.map(ParkingLocation.fromJson).toList();

      if (vehicleType == null) {
        await _cache.writeJsonList(
          LocalCacheStorage.parkingsCacheKey,
          rawList,
        );
      }
      return locations;
    } catch (_) {
      final cached = await _cache.readJsonList(
        LocalCacheStorage.parkingsCacheKey,
      );
      if (cached != null && cached.isNotEmpty) {
        final list = cached.map(ParkingLocation.fromJson).toList();
        if (vehicleType == null) return list;
        return list.where((l) => l.vehicleType == vehicleType).toList();
      }
      if (vehicleType == null) return MockParkingData.allLocations;
      return MockParkingData.locationsByVehicle(vehicleType);
    }
  }

  Future<ParkingDetailResult> getParkingDetail(String id) async {
    final response = await _client.get<Map<String, dynamic>>('/parkings/$id');
    final body = response.data ?? <String, dynamic>{};
    final location = ParkingLocation.fromJson(body);
    final distances = (body['nearestBuildings'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(BuildingDistance.fromJson)
        .toList();
    return ParkingDetailResult(
      location: location,
      nearestBuildings: distances,
    );
  }
}
