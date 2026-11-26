import 'package:poseidon/core/network/api_client.dart';
import 'package:poseidon/core/storage/local_cache_storage.dart';
import 'package:poseidon/data/mock/mock_building_data.dart';
import 'package:poseidon/data/models/building.dart';

class BuildingRepository {
  final ApiClient _client;
  final LocalCacheStorage _cache;

  BuildingRepository({
    ApiClient? client,
    LocalCacheStorage? cache,
  }) : _client = client ?? ApiClient.instance,
       _cache = cache ?? LocalCacheStorage();

  Future<List<Building>> getBuildings({String? query}) async {
    try {
      final response = await _client.get<List<dynamic>>(
        '/buildings',
        queryParameters: (query != null && query.trim().isNotEmpty)
            ? {'q': query.trim()}
            : null,
      );
      final rawList = (response.data ?? [])
          .whereType<Map<String, dynamic>>()
          .toList();
      final buildings = rawList.map(Building.fromJson).toList();

      if (query == null || query.trim().isEmpty) {
        await _cache.writeJsonList(
          LocalCacheStorage.buildingsCacheKey,
          rawList,
        );
      }
      return buildings;
    } catch (_) {
      final cached = await _cache.readJsonList(
        LocalCacheStorage.buildingsCacheKey,
      );
      if (cached != null && cached.isNotEmpty) {
        return cached.map(Building.fromJson).toList();
      }
      return MockBuildingData.getAllBuildings();
    }
  }
}
