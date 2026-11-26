import 'package:latlong2/latlong.dart';

class Building {
  final String id;
  final String name;
  final String code;
  final String area;
  final double latitude;
  final double longitude;
  final double entranceLatitude;
  final double entranceLongitude;

  const Building({
    required this.id,
    required this.name,
    required this.code,
    this.area = '',
    required this.latitude,
    required this.longitude,
    required this.entranceLatitude,
    required this.entranceLongitude,
  });

  LatLng get centerCoordinates => LatLng(latitude, longitude);

  LatLng get entranceCoordinates => LatLng(entranceLatitude, entranceLongitude);

  bool get hasValidCenterCoordinates =>
      isValidCoordinate(latitude, longitude);

  bool get hasValidEntranceCoordinates =>
      isValidCoordinate(entranceLatitude, entranceLongitude);

  bool get hasValidCoordinates =>
      hasValidCenterCoordinates && hasValidEntranceCoordinates;

  static bool isValidCoordinate(double lat, double lng) {
    if (!lat.isFinite || !lng.isFinite) return false;
    if (lat < -90.0 || lat > 90.0) return false;
    if (lng < -180.0 || lng > 180.0) return false;
    if (lat == 0.0 && lng == 0.0) return false;
    return true;
  }

  factory Building.fromJson(Map<String, dynamic> json) {
    return Building(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      area: (json['area'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      entranceLatitude: (json['entranceLatitude'] as num?)?.toDouble() ?? 0.0,
      entranceLongitude: (json['entranceLongitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'area': area,
      'latitude': latitude,
      'longitude': longitude,
      'entranceLatitude': entranceLatitude,
      'entranceLongitude': entranceLongitude,
    };
  }
}

