import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:poseidon/core/network/api_client.dart';
import 'package:poseidon/core/storage/local_cache_storage.dart';
import 'package:poseidon/data/mock/mock_notification_data.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/data/repositories/auth_repository.dart';
import 'package:poseidon/data/repositories/profile_repository.dart';
import 'package:poseidon/data/stores/parking_store.dart';

class UserProfileData {
  final String fullName;
  final String nim;
  final String faculty;
  final String studyProgram;
  final String email;
  final String phoneNumber;
  final bool isSsoVerified;

  const UserProfileData({
    required this.fullName,
    required this.nim,
    required this.faculty,
    required this.studyProgram,
    required this.email,
    required this.phoneNumber,
    this.isSsoVerified = true,
  });

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    return UserProfileData(
      fullName: (json['fullName'] ?? '').toString(),
      nim: (json['nim'] ?? '').toString(),
      faculty: (json['faculty'] ?? '').toString(),
      studyProgram: (json['studyProgram'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: (json['phoneNumber'] ?? '').toString(),
      isSsoVerified: json['isSsoVerified'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'nim': nim,
      'faculty': faculty,
      'studyProgram': studyProgram,
      'email': email,
      'phoneNumber': phoneNumber,
      'isSsoVerified': isSsoVerified,
    };
  }

  String get firstName {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Mahasiswa';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  UserProfileData copyWith({
    String? fullName,
    String? nim,
    String? faculty,
    String? studyProgram,
    String? email,
    String? phoneNumber,
    bool? isSsoVerified,
  }) {
    return UserProfileData(
      fullName: fullName ?? this.fullName,
      nim: nim ?? this.nim,
      faculty: faculty ?? this.faculty,
      studyProgram: studyProgram ?? this.studyProgram,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isSsoVerified: isSsoVerified ?? this.isSsoVerified,
    );
  }
}

class RegisteredVehicle {
  final String id;
  final String name;
  final String plateNumber;
  final VehicleType vehicleType;
  final String colorLabel;
  final bool isPrimary;

  const RegisteredVehicle({
    required this.id,
    required this.name,
    required this.plateNumber,
    required this.vehicleType,
    required this.colorLabel,
    this.isPrimary = false,
  });

  factory RegisteredVehicle.fromJson(Map<String, dynamic> json) {
    final typeStr = (json['vehicleType'] ?? 'motor').toString();
    return RegisteredVehicle(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      plateNumber: (json['plateNumber'] ?? '').toString(),
      vehicleType: typeStr == 'mobil'
          ? VehicleType.mobil
          : VehicleType.motor,
      colorLabel: (json['colorLabel'] ?? 'Hitam').toString(),
      isPrimary: json['isPrimary'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'plateNumber': plateNumber,
      'vehicleType': vehicleType.name,
      'colorLabel': colorLabel,
      'isPrimary': isPrimary,
    };
  }

  RegisteredVehicle copyWith({
    String? id,
    String? name,
    String? plateNumber,
    VehicleType? vehicleType,
    String? colorLabel,
    bool? isPrimary,
  }) {
    return RegisteredVehicle(
      id: id ?? this.id,
      name: name ?? this.name,
      plateNumber: plateNumber ?? this.plateNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      colorLabel: colorLabel ?? this.colorLabel,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }
}

class NotificationPreferences {
  final bool reportStatusUpdates;
  final bool parkingFullAlerts;
  final bool sensorOfflineAlerts;
  final bool campusTrafficInfo;
  final bool quietHoursEnabled;

  const NotificationPreferences({
    this.reportStatusUpdates = true,
    this.parkingFullAlerts = true,
    this.sensorOfflineAlerts = true,
    this.campusTrafficInfo = true,
    this.quietHoursEnabled = false,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      reportStatusUpdates: json['reportStatusUpdates'] as bool? ?? true,
      parkingFullAlerts: json['parkingFullAlerts'] as bool? ?? true,
      sensorOfflineAlerts: json['sensorOfflineAlerts'] as bool? ?? true,
      campusTrafficInfo: json['campusTrafficInfo'] as bool? ?? true,
      quietHoursEnabled: json['quietHoursEnabled'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reportStatusUpdates': reportStatusUpdates,
      'parkingFullAlerts': parkingFullAlerts,
      'sensorOfflineAlerts': sensorOfflineAlerts,
      'campusTrafficInfo': campusTrafficInfo,
      'quietHoursEnabled': quietHoursEnabled,
    };
  }

  NotificationPreferences copyWith({
    bool? reportStatusUpdates,
    bool? parkingFullAlerts,
    bool? sensorOfflineAlerts,
    bool? campusTrafficInfo,
    bool? quietHoursEnabled,
  }) {
    return NotificationPreferences(
      reportStatusUpdates: reportStatusUpdates ?? this.reportStatusUpdates,
      parkingFullAlerts: parkingFullAlerts ?? this.parkingFullAlerts,
      sensorOfflineAlerts: sensorOfflineAlerts ?? this.sensorOfflineAlerts,
      campusTrafficInfo: campusTrafficInfo ?? this.campusTrafficInfo,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
    );
  }
}

class UserProfileStore extends ChangeNotifier {
  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;
  final LocalCacheStorage _cache;

  UserProfileStore({
    AuthRepository? authRepository,
    ProfileRepository? profileRepository,
    LocalCacheStorage? cache,
    bool initialLoggedIn = false,
  }) : _authRepository = authRepository ?? AuthRepository(),
       _profileRepository = profileRepository ?? ProfileRepository(),
       _cache = cache ?? LocalCacheStorage.instance,
       _isLoggedIn = initialLoggedIn,
       _profile = MockUserProfileData.defaultProfile,
       _vehicles = List<RegisteredVehicle>.from(
         MockUserProfileData.defaultVehicles,
       ),
       _favoriteParkingIds = List<String>.from(
         MockUserProfileData.defaultFavoriteIds,
       ),
       _notificationPreferences = const NotificationPreferences() {
    ApiClient.instance.authInterceptor.onUnauthorized = () {
      if (_isLoggedIn) {
        _isLoggedIn = false;
        notifyListeners();
      }
    };
  }

  bool _isLoggedIn;
  UserProfileData _profile;
  List<RegisteredVehicle> _vehicles;
  List<String> _favoriteParkingIds;
  NotificationPreferences _notificationPreferences;

  bool get isLoggedIn => _isLoggedIn;
  UserProfileData get profile => _profile;
  List<RegisteredVehicle> get vehicles => List.unmodifiable(_vehicles);
  List<String> get favoriteParkingIds => List.unmodifiable(_favoriteParkingIds);
  NotificationPreferences get notificationPreferences =>
      _notificationPreferences;

  Future<void> _persistLocalState() async {
    await Future.wait([
      _cache.writeJsonMap(LocalCacheStorage.profileCacheKey, _profile.toJson()),
      _cache.writeJsonList(
        LocalCacheStorage.vehiclesCacheKey,
        _vehicles.map((v) => v.toJson()).toList(),
      ),
      _cache.writeStringList(
        LocalCacheStorage.favoriteIdsCacheKey,
        _favoriteParkingIds,
      ),
      _cache.writeJsonMap(
        LocalCacheStorage.notificationPrefsCacheKey,
        _notificationPreferences.toJson(),
      ),
    ]);
  }

  Future<void> _restoreFromLocalCache() async {
    final results = await Future.wait<Object?>([
      _cache.readJsonMap(LocalCacheStorage.profileCacheKey),
      _cache.readJsonList(LocalCacheStorage.vehiclesCacheKey),
      _cache.readStringList(LocalCacheStorage.favoriteIdsCacheKey),
      _cache.readJsonMap(LocalCacheStorage.notificationPrefsCacheKey),
    ]);

    final cachedProfile = results[0] as Map<String, dynamic>?;
    final cachedVehicles = results[1] as List<Map<String, dynamic>>?;
    final cachedFavorites = results[2] as List<String>?;
    final cachedPrefs = results[3] as Map<String, dynamic>?;

    if (cachedProfile != null) {
      _profile = UserProfileData.fromJson(cachedProfile);
    }
    if (cachedVehicles != null && cachedVehicles.isNotEmpty) {
      _vehicles = cachedVehicles.map(RegisteredVehicle.fromJson).toList();
    }
    if (cachedFavorites != null) {
      _favoriteParkingIds = List<String>.from(cachedFavorites);
    }
    if (cachedPrefs != null) {
      _notificationPreferences = NotificationPreferences.fromJson(cachedPrefs);
    }
  }

  Future<void> initializeSession() async {
    await _restoreFromLocalCache();
    final hasToken = await _authRepository.hasStoredSession();
    if (!hasToken) {
      _isLoggedIn = false;
      notifyListeners();
      return;
    }

    _isLoggedIn = true;
    notifyListeners();

    try {
      await refreshFromBackend();
    } catch (_) {
      final stillHasToken = await _authRepository.hasStoredSession();
      _isLoggedIn = stillHasToken;
      notifyListeners();
    }
  }

  Future<void> refreshFromBackend() async {
    final payload = await _profileRepository.getFullProfile();
    _profile = payload.profile;
    _vehicles = payload.vehicles;
    _favoriteParkingIds = payload.favoriteParkingIds;
    _notificationPreferences = payload.notificationPreferences;
    notifyListeners();
    await _persistLocalState();
  }

  Future<void> loginWithBackend({
    required String email,
    required String password,
  }) async {
    final result = await _authRepository.login(
      email: email,
      password: password,
    );
    _profile = result.user;
    _isLoggedIn = true;
    notifyListeners();

    await Future.wait([
      refreshFromBackend().catchError((_) {}),
      ParkingStore.sharedStore.loadAll().catchError((_) {}),
      MockNotificationData.sharedStore.loadNotifications().catchError((_) {}),
    ]);
    await _persistLocalState();
  }

  void login({String? email, String? password}) {
    _isLoggedIn = true;
    if (email != null && email.trim().isNotEmpty) {
      _profile = _profile.copyWith(email: email.trim());
    }
    notifyListeners();
    unawaited(_persistLocalState());
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    notifyListeners();
    await Future.wait([
      _authRepository.logout().catchError((_) {}),
      _persistLocalState(),
    ]);
  }

  RegisteredVehicle? get primaryVehicle {
    if (_vehicles.isEmpty) return null;
    return _vehicles.firstWhere(
      (v) => v.isPrimary,
      orElse: () => _vehicles.first,
    );
  }

  List<ParkingLocation> get favoriteLocations {
    final all = ParkingStore.sharedStore.allLocations;
    return _favoriteParkingIds
        .map((id) => all.where((loc) => loc.id == id).firstOrNull)
        .whereType<ParkingLocation>()
        .toList();
  }

  Future<void> updateProfile(UserProfileData updated) async {
    _profile = updated;
    if (_isLoggedIn) {
      try {
        _profile = await _profileRepository.updateProfile(updated);
      } catch (_) {
        // Keep local update offline-first
      }
    }
    notifyListeners();
    await _persistLocalState();
  }

  Future<void> addVehicle({
    required String name,
    required String plateNumber,
    required VehicleType vehicleType,
    required String colorLabel,
    bool setAsPrimary = false,
  }) async {
    final normalizedName = name.trim();
    final normalizedPlate = plateNumber.trim().toUpperCase();
    final normalizedColor = colorLabel.trim().isEmpty
        ? 'Hitam'
        : colorLabel.trim();
    final shouldBePrimary = setAsPrimary || _vehicles.isEmpty;

    RegisteredVehicle newVehicle;
    if (_isLoggedIn) {
      try {
        newVehicle = await _profileRepository.addVehicle(
          name: normalizedName,
          plateNumber: normalizedPlate,
          vehicleType: vehicleType,
          colorLabel: normalizedColor,
          setAsPrimary: shouldBePrimary,
        );
      } catch (_) {
        newVehicle = RegisteredVehicle(
          id: 'veh_${DateTime.now().microsecondsSinceEpoch}',
          name: normalizedName,
          plateNumber: normalizedPlate,
          vehicleType: vehicleType,
          colorLabel: normalizedColor,
          isPrimary: shouldBePrimary,
        );
      }
    } else {
      newVehicle = RegisteredVehicle(
        id: 'veh_${DateTime.now().microsecondsSinceEpoch}',
        name: normalizedName,
        plateNumber: normalizedPlate,
        vehicleType: vehicleType,
        colorLabel: normalizedColor,
        isPrimary: shouldBePrimary,
      );
    }

    if (newVehicle.isPrimary) {
      _vehicles = _vehicles.map((v) => v.copyWith(isPrimary: false)).toList();
    }
    _vehicles = [..._vehicles, newVehicle];
    notifyListeners();
    await _persistLocalState();
  }

  Future<void> updateVehicle({
    required String id,
    required String name,
    required String plateNumber,
    required VehicleType vehicleType,
    required String colorLabel,
    bool? setAsPrimary,
  }) async {
    final normalizedName = name.trim();
    final normalizedPlate = plateNumber.trim().toUpperCase();
    final normalizedColor = colorLabel.trim().isEmpty
        ? 'Hitam'
        : colorLabel.trim();

    RegisteredVehicle? serverUpdated;
    if (_isLoggedIn && !id.startsWith('veh_')) {
      try {
        serverUpdated = await _profileRepository.updateVehicle(
          id: id,
          name: normalizedName,
          plateNumber: normalizedPlate,
          vehicleType: vehicleType,
          colorLabel: normalizedColor,
          setAsPrimary: setAsPrimary,
        );
      } catch (_) {
        // Fallback to local update
      }
    }

    final makePrimary = setAsPrimary ?? false;
    _vehicles = _vehicles.map((v) {
      if (v.id == id) {
        return serverUpdated ??
            v.copyWith(
              name: normalizedName,
              plateNumber: normalizedPlate,
              vehicleType: vehicleType,
              colorLabel: normalizedColor,
              isPrimary: setAsPrimary ?? v.isPrimary,
            );
      }
      return makePrimary ? v.copyWith(isPrimary: false) : v;
    }).toList();

    if (_vehicles.isNotEmpty && !_vehicles.any((v) => v.isPrimary)) {
      _vehicles[0] = _vehicles[0].copyWith(isPrimary: true);
    }

    notifyListeners();
    await _persistLocalState();
  }

  Future<void> setPrimaryVehicle(String id) async {
    if (_isLoggedIn && !id.startsWith('veh_')) {
      try {
        await _profileRepository.setPrimaryVehicle(id);
      } catch (_) {
        // Fallback to local update
      }
    }

    _vehicles = _vehicles
        .map((v) => v.copyWith(isPrimary: v.id == id))
        .toList();
    notifyListeners();
    await _persistLocalState();
  }

  Future<void> removeVehicle(String id) async {
    if (_isLoggedIn && !id.startsWith('veh_')) {
      try {
        await _profileRepository.removeVehicle(id);
      } catch (_) {
        // Fallback to local removal
      }
    }

    _vehicles = _vehicles.where((v) => v.id != id).toList();
    if (_vehicles.isNotEmpty && !_vehicles.any((v) => v.isPrimary)) {
      _vehicles[0] = _vehicles[0].copyWith(isPrimary: true);
    }
    notifyListeners();
    await _persistLocalState();
  }

  bool isFavoriteParking(String locationId) {
    return _favoriteParkingIds.contains(locationId);
  }

  /// Toggles favorite status for [locationId]. Returns the new favorite state.
  Future<bool> toggleFavoriteParking(String locationId) async {
    final wasFavorite = _favoriteParkingIds.contains(locationId);
    if (wasFavorite) {
      _favoriteParkingIds = _favoriteParkingIds
          .where((id) => id != locationId)
          .toList();
    } else {
      _favoriteParkingIds = [..._favoriteParkingIds, locationId];
    }

    if (_isLoggedIn) {
      try {
        _favoriteParkingIds = await _profileRepository.toggleFavoriteParking(
          locationId,
        );
      } catch (_) {
        // Keep local toggle offline-first
      }
    }

    notifyListeners();
    await _persistLocalState();
    return _favoriteParkingIds.contains(locationId);
  }

  Future<void> updateNotificationPreferences(
    NotificationPreferences updated,
  ) async {
    _notificationPreferences = updated;
    if (_isLoggedIn) {
      try {
        _notificationPreferences = await _profileRepository
            .updateNotificationPreferences(updated);
      } catch (_) {
        // Keep local update offline-first
      }
    }
    notifyListeners();
    await _persistLocalState();
  }

  Future<void> resetToDefault() async {
    _isLoggedIn = false;
    _profile = MockUserProfileData.defaultProfile;
    _vehicles = List<RegisteredVehicle>.from(
      MockUserProfileData.defaultVehicles,
    );
    _favoriteParkingIds = List<String>.from(
      MockUserProfileData.defaultFavoriteIds,
    );
    _notificationPreferences = const NotificationPreferences();
    notifyListeners();
    await _persistLocalState();
  }
}

class MockUserProfileData {
  MockUserProfileData._();

  static final UserProfileStore sharedStore = UserProfileStore();

  static const UserProfileData defaultProfile = UserProfileData(
    fullName: 'Rifky Muhammad Prayudhi',
    nim: '103022400003',
    faculty: 'Fakultas Informatika (FIF)',
    studyProgram: 'S1 Rekayasa Perangkat Lunak',
    email: 'rifkymuhammad@student.telkomuniversity.ac.id',
    phoneNumber: '+6281210714320',
    isSsoVerified: true,
  );

  static const List<RegisteredVehicle> defaultVehicles = [
    RegisteredVehicle(
      id: 'veh_1',
      name: 'Honda Vario 160',
      plateNumber: 'D 1945 TEL',
      vehicleType: VehicleType.motor,
      colorLabel: 'Hitam Matte',
      isPrimary: true,
    ),
    RegisteredVehicle(
      id: 'veh_2',
      name: 'Toyota Raize GR',
      plateNumber: 'D 1024 TLU',
      vehicleType: VehicleType.mobil,
      colorLabel: 'Putih',
      isPrimary: false,
    ),
  ];

  static const List<String> defaultFavoriteIds = [
    'tult_motor',
    'gku_motor',
    'tult_mobil',
  ];
}
