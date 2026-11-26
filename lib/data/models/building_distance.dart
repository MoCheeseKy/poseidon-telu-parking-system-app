class BuildingDistance {
  final String buildingName;
  final int distanceMeters;

  final bool isStraightLineEstimate;

  const BuildingDistance({
    required this.buildingName,
    required this.distanceMeters,
    this.isStraightLineEstimate = false,
  });

  String get formattedDistance => isStraightLineEstimate
      ? '±$distanceMeters m (garis lurus)'
      : '$distanceMeters m';

  factory BuildingDistance.fromJson(Map<String, dynamic> json) {
    return BuildingDistance(
      buildingName: (json['buildingName'] ?? '').toString(),
      distanceMeters: (json['distanceMeters'] as num?)?.toInt() ?? 0,
      isStraightLineEstimate:
          json['isStraightLineEstimate'] as bool? ?? false,
    );
  }
}
