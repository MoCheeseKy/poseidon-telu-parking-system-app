import 'package:flutter/foundation.dart';
import 'package:poseidon/data/mock/mock_building_data.dart';
import 'package:poseidon/data/mock/mock_parking_data.dart';
import 'package:poseidon/data/models/building.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/data/repositories/building_repository.dart';
import 'package:poseidon/data/repositories/parking_repository.dart';

class ParkingStore extends ChangeNotifier {
  static final ParkingStore sharedStore = ParkingStore();

  final ParkingRepository _parkingRepository;
  final BuildingRepository _buildingRepository;

  ParkingStore({
    ParkingRepository? parkingRepository,
    BuildingRepository? buildingRepository,
  }) : _parkingRepository = parkingRepository ?? ParkingRepository(),
       _buildingRepository = buildingRepository ?? BuildingRepository(),
       _locations = List<ParkingLocation>.from(MockParkingData.allLocations),
       _buildings = List<Building>.from(MockBuildingData.getAllBuildings());

  List<ParkingLocation> _locations;
  List<Building> _buildings;
  bool _isLoading = false;
  String? _errorMessage;

  List<ParkingLocation> get allLocations => List.unmodifiable(_locations);
  List<Building> get buildings => List.unmodifiable(_buildings);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<ParkingLocation> locationsByVehicle(VehicleType type) {
    return _locations.where((loc) => loc.vehicleType == type).toList();
  }

  List<ParkingLocation> favoritesByVehicle(
    VehicleType type,
    List<String> favoriteIds,
  ) {
    return _locations
        .where((loc) => loc.vehicleType == type && favoriteIds.contains(loc.id))
        .map((loc) => loc.copyWith(isFavorite: true))
        .toList();
  }

  ParkingLocation favoriteByVehicle(
    VehicleType type,
    List<String> favoriteIds,
  ) {
    final matchingFav = _locations
        .where((loc) => loc.vehicleType == type && favoriteIds.contains(loc.id))
        .firstOrNull;
    if (matchingFav != null) {
      return matchingFav.copyWith(isFavorite: true);
    }
    return primaryTultByVehicle(type);
  }

  ParkingLocation primaryTultByVehicle(VehicleType type) {
    final targetId = type == VehicleType.motor ? 'tult_motor' : 'tult_mobil';
    return _locations.where((loc) => loc.id == targetId).firstOrNull ??
        MockParkingData.primaryTultByVehicle(type);
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _parkingRepository.getParkings(),
        _buildingRepository.getBuildings(),
      ]);
      final fetchedParkings = results[0] as List<ParkingLocation>;
      final fetchedBuildings = results[1] as List<Building>;

      if (fetchedParkings.isNotEmpty) {
        _locations = fetchedParkings;
      }
      if (fetchedBuildings.isNotEmpty) {
        _buildings = fetchedBuildings;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
