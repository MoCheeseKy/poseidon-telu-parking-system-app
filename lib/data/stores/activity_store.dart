import 'package:flutter/foundation.dart';
import 'package:poseidon/core/storage/local_cache_storage.dart';
import 'package:poseidon/data/mock/mock_activity_data.dart';
import 'package:poseidon/data/models/activity_analytics.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/data/repositories/analytics_repository.dart';

class ActivityStore extends ChangeNotifier {
  static final ActivityStore sharedStore = ActivityStore();

  final AnalyticsRepository _repository;
  final LocalCacheStorage _cacheStorage;

  ActivityStore({
    AnalyticsRepository? repository,
    LocalCacheStorage? cacheStorage,
  }) : _repository = repository ?? AnalyticsRepository(),
       _cacheStorage = cacheStorage ?? LocalCacheStorage.instance;

  final Map<String, ActivityAnalytics> _cache = {};
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String _key(VehicleType vehicleType, TimeRangeFilter timeRange) =>
      '${vehicleType.name}_${timeRange.name}';

  bool hasCachedAnalytics({
    required VehicleType vehicleType,
    required TimeRangeFilter timeRange,
  }) {
    return _cache.containsKey(_key(vehicleType, timeRange));
  }

  ActivityAnalytics getAnalytics({
    required VehicleType vehicleType,
    required TimeRangeFilter timeRange,
  }) {
    return _cache[_key(vehicleType, timeRange)] ??
        MockActivityData.getAnalytics(
          vehicleType: vehicleType,
          timeRange: timeRange,
        );
  }

  Future<void> loadAnalytics({
    required VehicleType vehicleType,
    required TimeRangeFilter timeRange,
    bool forceRefresh = false,
  }) async {
    final cacheKey = _key(vehicleType, timeRange);
    if (!forceRefresh && _cache.containsKey(cacheKey)) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final storageKey = '${LocalCacheStorage.analyticsCachePrefix}$cacheKey';
    final cachedMap = await _cacheStorage.readJsonMap(storageKey);
    if (cachedMap != null) {
      _cache[cacheKey] = ActivityAnalytics.fromJson(cachedMap);
      notifyListeners();
    }

    try {
      final result = await _repository.getActivityAnalytics(
        vehicleType: vehicleType,
        timeRange: timeRange,
      );
      _cache[cacheKey] = result;
      await _cacheStorage.writeJsonMap(storageKey, result.toJson());
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
