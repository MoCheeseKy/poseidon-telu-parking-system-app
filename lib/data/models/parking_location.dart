import 'package:latlong2/latlong.dart';

enum ParkingStatus { available, warning, full, offline }

enum VehicleType { motor, mobil }

class ParkingLocation {
  final String id;
  final String name;
  final String? mapName;
  final String subArea;
  final String gateInfo;
  final VehicleType vehicleType;
  final int availableSlots;
  final int occupiedSlots;
  final int totalSlots;
  final ParkingStatus status;
  final bool isFavorite;
  final String? customStatusText;
  final double latitude;
  final double longitude;
  final double relativeMapX;
  final double relativeMapY;
  final String mapLabel;

  const ParkingLocation({
    required this.id,
    required this.name,
    this.mapName,
    this.subArea = '',
    this.gateInfo = 'Masuk Dari Gate 1',
    this.vehicleType = VehicleType.motor,
    required this.availableSlots,
    required this.occupiedSlots,
    required this.totalSlots,
    required this.status,
    this.isFavorite = false,
    this.customStatusText,
    required this.latitude,
    required this.longitude,
    this.relativeMapX = 0.0,
    this.relativeMapY = 0.0,
    this.mapLabel = '',
  });

  LatLng get coordinates => LatLng(latitude, longitude);

  bool get hasValidCoordinates =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90.0 &&
      latitude <= 90.0 &&
      longitude >= -180.0 &&
      longitude <= 180.0 &&
      !(latitude == 0.0 && longitude == 0.0);

  String get displayMapName => mapName ?? name;

  double get availabilityRatio =>
      totalSlots > 0 ? (availableSlots / totalSlots).clamp(0.0, 1.0) : 0.0;

  ParkingLocation copyWith({
    bool? isFavorite,
    int? availableSlots,
    int? occupiedSlots,
    ParkingStatus? status,
    String? customStatusText,
  }) {
    return ParkingLocation(
      id: id,
      name: name,
      mapName: mapName,
      subArea: subArea,
      gateInfo: gateInfo,
      vehicleType: vehicleType,
      availableSlots: availableSlots ?? this.availableSlots,
      occupiedSlots: occupiedSlots ?? this.occupiedSlots,
      totalSlots: totalSlots,
      status: status ?? this.status,
      isFavorite: isFavorite ?? this.isFavorite,
      customStatusText: customStatusText ?? this.customStatusText,
      latitude: latitude,
      longitude: longitude,
      relativeMapX: relativeMapX,
      relativeMapY: relativeMapY,
      mapLabel: mapLabel,
    );
  }

  factory ParkingLocation.fromJson(Map<String, dynamic> json) {
    final vehicleStr = (json['vehicleType'] ?? 'motor').toString();
    final statusStr = (json['status'] ?? 'available').toString();

    return ParkingLocation(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      mapName: json['mapName'] as String?,
      subArea: (json['subArea'] ?? '').toString(),
      gateInfo: (json['gateInfo'] ?? 'Masuk Dari Gate 1').toString(),
      vehicleType: vehicleStr == 'mobil'
          ? VehicleType.mobil
          : VehicleType.motor,
      availableSlots: (json['availableSlots'] as num?)?.toInt() ?? 0,
      occupiedSlots: (json['occupiedSlots'] as num?)?.toInt() ?? 0,
      totalSlots: (json['totalSlots'] as num?)?.toInt() ?? 0,
      status: ParkingStatus.values.firstWhere(
        (e) => e.name == statusStr,
        orElse: () => ParkingStatus.available,
      ),
      isFavorite: json['isFavorite'] as bool? ?? false,
      customStatusText: json['customStatusText'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      relativeMapX: (json['relativeMapX'] as num?)?.toDouble() ?? 0.0,
      relativeMapY: (json['relativeMapY'] as num?)?.toDouble() ?? 0.0,
      mapLabel: (json['mapLabel'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'mapName': mapName,
      'subArea': subArea,
      'gateInfo': gateInfo,
      'vehicleType': vehicleType.name,
      'availableSlots': availableSlots,
      'occupiedSlots': occupiedSlots,
      'totalSlots': totalSlots,
      'status': status.name,
      'isFavorite': isFavorite,
      'customStatusText': customStatusText,
      'latitude': latitude,
      'longitude': longitude,
      'relativeMapX': relativeMapX,
      'relativeMapY': relativeMapY,
      'mapLabel': mapLabel,
    };
  }
}
