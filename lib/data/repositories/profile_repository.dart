import 'package:poseidon/core/network/api_client.dart';
import 'package:poseidon/data/mock/mock_user_profile_data.dart';
import 'package:poseidon/data/models/parking_location.dart';

class FullProfilePayload {
  final UserProfileData profile;
  final List<RegisteredVehicle> vehicles;
  final List<String> favoriteParkingIds;
  final NotificationPreferences notificationPreferences;

  const FullProfilePayload({
    required this.profile,
    required this.vehicles,
    required this.favoriteParkingIds,
    required this.notificationPreferences,
  });
}

class ProfileRepository {
  final ApiClient _client;

  ProfileRepository({ApiClient? client})
    : _client = client ?? ApiClient.instance;

  Future<FullProfilePayload> getFullProfile() async {
    final response = await _client.get<Map<String, dynamic>>('/profile');
    final body = response.data ?? <String, dynamic>{};

    final profileMap =
        body['profile'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final vehiclesList = (body['vehicles'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(RegisteredVehicle.fromJson)
        .toList();
    final favIds = (body['favoriteParkingIds'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    final prefsMap =
        body['notificationPreferences'] as Map<String, dynamic>? ??
        <String, dynamic>{};

    return FullProfilePayload(
      profile: UserProfileData.fromJson(profileMap),
      vehicles: vehiclesList,
      favoriteParkingIds: favIds,
      notificationPreferences: NotificationPreferences.fromJson(prefsMap),
    );
  }

  Future<UserProfileData> updateProfile(UserProfileData updated) async {
    final response = await _client.patch<Map<String, dynamic>>(
      '/profile',
      data: {
        'fullName': updated.fullName,
        'nim': updated.nim,
        'faculty': updated.faculty,
        'studyProgram': updated.studyProgram,
        'phoneNumber': updated.phoneNumber,
      },
    );
    return UserProfileData.fromJson(response.data ?? <String, dynamic>{});
  }

  Future<RegisteredVehicle> addVehicle({
    required String name,
    required String plateNumber,
    required VehicleType vehicleType,
    required String colorLabel,
    bool setAsPrimary = false,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/profile/vehicles',
      data: {
        'name': name.trim(),
        'plateNumber': plateNumber.trim().toUpperCase(),
        'vehicleType': vehicleType.name,
        'colorLabel': colorLabel.trim().isEmpty ? 'Hitam' : colorLabel.trim(),
        'setAsPrimary': setAsPrimary,
      },
    );
    return RegisteredVehicle.fromJson(response.data ?? <String, dynamic>{});
  }

  Future<RegisteredVehicle> updateVehicle({
    required String id,
    required String name,
    required String plateNumber,
    required VehicleType vehicleType,
    required String colorLabel,
    bool? setAsPrimary,
  }) async {
    final response = await _client.patch<Map<String, dynamic>>(
      '/profile/vehicles/$id',
      data: {
        'name': name.trim(),
        'plateNumber': plateNumber.trim().toUpperCase(),
        'vehicleType': vehicleType.name,
        'colorLabel': colorLabel.trim().isEmpty ? 'Hitam' : colorLabel.trim(),
        'setAsPrimary': ?setAsPrimary,
      },
    );
    return RegisteredVehicle.fromJson(response.data ?? <String, dynamic>{});
  }

  Future<void> setPrimaryVehicle(String id) async {
    await _client.patch<Map<String, dynamic>>('/profile/vehicles/$id/primary');
  }

  Future<void> removeVehicle(String id) async {
    await _client.delete<Map<String, dynamic>>('/profile/vehicles/$id');
  }

  Future<List<String>> toggleFavoriteParking(String parkingId) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/profile/favorites/$parkingId/toggle',
    );
    final body = response.data ?? <String, dynamic>{};
    return (body['favoriteParkingIds'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
  }

  Future<NotificationPreferences> updateNotificationPreferences(
    NotificationPreferences prefs,
  ) async {
    final response = await _client.patch<Map<String, dynamic>>(
      '/profile/notification-preferences',
      data: prefs.toJson(),
    );
    return NotificationPreferences.fromJson(
      response.data ?? <String, dynamic>{},
    );
  }
}
