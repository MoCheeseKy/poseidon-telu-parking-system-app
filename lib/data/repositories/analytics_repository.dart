import 'package:poseidon/core/network/api_client.dart';
import 'package:poseidon/data/models/activity_analytics.dart';
import 'package:poseidon/data/models/parking_location.dart';

class AnalyticsRepository {
  final ApiClient _client;

  AnalyticsRepository({ApiClient? client})
    : _client = client ?? ApiClient.instance;

  Future<ActivityAnalytics> getActivityAnalytics({
    required VehicleType vehicleType,
    required TimeRangeFilter timeRange,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/analytics/activity',
      queryParameters: {
        'vehicleType': vehicleType.name,
        'timeRange': timeRange.name,
      },
    );
    return ActivityAnalytics.fromJson(response.data ?? <String, dynamic>{});
  }
}
