import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/data/mock/mock_parking_data.dart';
import 'package:poseidon/data/mock/mock_user_profile_data.dart';
import 'package:poseidon/data/models/building_distance.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/data/stores/parking_store.dart';
import 'package:poseidon/services/recommendation_service.dart';
import 'package:poseidon/services/routing_service.dart';
import 'package:poseidon/ui/core/widgets/app_toast.dart';
import 'package:poseidon/ui/core/widgets/drag_handle.dart';
import 'package:poseidon/ui/core/widgets/loading_dialog.dart';

class ParkingDetailSheet extends StatefulWidget {
  final ParkingLocation? location;
  final List<BuildingDistance>? buildingDistances;
  final VoidCallback? onStartNavigation;
  final VoidCallback? onOpenGoogleMaps;

  const ParkingDetailSheet({
    super.key,
    this.location,
    this.buildingDistances,
    this.onStartNavigation,
    this.onOpenGoogleMaps,
  });

  /// Helper to display the Parking Detail as a modal bottom sheet
  static Future<void> show(
    BuildContext context, {
    ParkingLocation? location,
    List<BuildingDistance>? buildingDistances,
    VoidCallback? onStartNavigation,
    VoidCallback? onOpenGoogleMaps,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) => ParkingDetailSheet(
        location: location,
        buildingDistances: buildingDistances,
        onStartNavigation: onStartNavigation,
        onOpenGoogleMaps: onOpenGoogleMaps,
      ),
    );
  }

  @override
  State<ParkingDetailSheet> createState() => _ParkingDetailSheetState();
}

class _ParkingDetailSheetState extends State<ParkingDetailSheet> {
  static const RecommendationService _recommendationService =
      RecommendationService();

  late VehicleType _selectedVehicle;
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    final loc = widget.location ?? MockParkingData.tultParking;
    _selectedVehicle = loc.vehicleType;
    _isBookmarked =
        MockUserProfileData.sharedStore.isFavoriteParking(loc.id);
  }

  void _toggleVehicle() {
    setState(() {
      _selectedVehicle = _selectedVehicle == VehicleType.motor
          ? VehicleType.mobil
          : VehicleType.motor;
    });
  }

  Future<void> _toggleBookmark() async {
    final loc = widget.location ?? MockParkingData.tultParking;
    final wasBookmarked = _isBookmarked;
    final nowBookmarked = await LoadingDialog.run(
      context,
      message: wasBookmarked
          ? 'Menghapus dari favorit...'
          : 'Menyimpan ke favorit...',
      action: () => MockUserProfileData.sharedStore.toggleFavoriteParking(loc.id),
    );
    if (!mounted) return;
    setState(() {
      _isBookmarked = nowBookmarked;
    });
    if (nowBookmarked) {
      AppToast.success(
        context,
        title: 'Disimpan ke Favorit',
        message: '${loc.name} ditambahkan ke lokasi favorit.',
      );
    } else {
      AppToast.info(
        context,
        title: 'Dihapus dari Favorit',
        message: '${loc.name} dihapus dari lokasi favorit.',
      );
    }
  }

  Color _statusColorFor(ParkingStatus status) {
    switch (status) {
      case ParkingStatus.available:
        return AppColors.statusGreen;
      case ParkingStatus.warning:
        return AppColors.statusOrange;
      case ParkingStatus.full:
        return AppColors.statusRed;
      case ParkingStatus.offline:
        return AppColors.statusGrey;
    }
  }

  List<BuildingDistance> _resolveDistances(ParkingLocation loc) {
    if (widget.buildingDistances != null) {
      return widget.buildingDistances!;
    }
    if (widget.location == null) {
      return MockParkingData.tultNearestBuildings;
    }
    final computed = _recommendationService.calculateNearestBuildings(
      location: loc,
      buildings: ParkingStore.sharedStore.buildings,
      limit: 3,
    );
    return computed.isNotEmpty ? computed : MockParkingData.tultNearestBuildings;
  }

  @override
  Widget build(BuildContext context) {
    // Default to TULT data matching reference image when previewed standalone
    final loc = widget.location ?? MockParkingData.tultParking;
    final distances = _resolveDistances(loc);
    final statusColor = _statusColorFor(loc.status);

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 600.0,
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragHandle(),

                // Title & Subtitle
                Text(
                  widget.location == null ? 'Lapangan Parkir TULT' : loc.name,
                  style: AppTypography.sheetTitle,
                ),
                const SizedBox(height: 4.0),
                Text(
                  loc.subArea.isNotEmpty
                      ? loc.subArea
                      : 'Kawasan Fakultas Informatika (FIF) & Fakultas Kedokteran (FK)',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 16.0),

                // Vehicle Selector Pill & Entrance Gate
                Row(
                  children: [
                    GestureDetector(
                      onTap: _toggleVehicle,
                      child: Container(
                        height: 36.0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14.0,
                          vertical: 6.0,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryRed,
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _selectedVehicle == VehicleType.motor
                                  ? Icons.two_wheeler_rounded
                                  : IconsaxPlusBold.car,
                              color: Colors.white,
                              size: 16.0,
                            ),
                            const SizedBox(width: 6.0),
                            Text(
                              _selectedVehicle == VehicleType.motor
                                  ? 'Motor'
                                  : 'Mobil',
                              style: AppTypography.label.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            IconsaxPlusBold.location,
                            size: 16.0,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 5.0),
                          Expanded(
                            child: Text(
                              loc.gateInfo,
                              style: AppTypography.cardTitle.copyWith(
                                fontSize: 14.0,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18.0),

                // Slot Availability Header (84 slot tersedia, 166 terisi)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${loc.availableSlots}',
                            style: TextStyle(
                              fontSize: 28.0,
                              fontWeight: FontWeight.w800,
                              color: statusColor,
                            ),
                          ),
                          const SizedBox(width: 6.0),
                          const Flexible(
                            child: Text(
                              'slot tersedia',
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Text(
                      '${loc.occupiedSlots} terisi',
                      style: const TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),

                // Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4.0),
                  child: Container(
                    height: 8.0,
                    width: double.infinity,
                    color: AppColors.cardSurface,
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: loc.availabilityRatio,
                      child: Container(color: statusColor),
                    ),
                  ),
                ),
                const SizedBox(height: 6.0),
                Text(
                  'Kapasitas Total ${loc.totalSlots} slot',
                  style: const TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20.0),

                // Nearest Buildings Section
                const Text(
                  'Jarak ke Gedung Terdekat',
                  style: TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10.0),
                ...distances.map(
                  (d) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            d.buildingName,
                            style: const TextStyle(
                              fontSize: 13.0,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          d.formattedDistance,
                          style: const TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24.0),

                // Bottom Action Buttons (CTA + Bookmark)
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48.0,
                        child: ElevatedButton(
                          onPressed: () {
                            if (widget.onStartNavigation != null) {
                              widget.onStartNavigation!();
                              if (Navigator.of(context).canPop()) {
                                Navigator.of(context).pop();
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryRed,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                IconsaxPlusBold.direct_up,
                                size: 17.0,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8.0),
                              Flexible(
                                child: Text(
                                  'Mulai Navigasi ke Parkir',
                                  style: AppTypography.button.copyWith(
                                    color: Colors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    Tooltip(
                      message: 'Buka di Google Maps',
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          key: const Key('detail_open_google_maps_button'),
                          onTap: () async {
                            if (widget.onOpenGoogleMaps != null) {
                              widget.onOpenGoogleMaps!();
                              return;
                            }
                            final launched = await RoutingService()
                                .openExternalGoogleMaps(destination: loc);
                            if (!launched && context.mounted) {
                              AppToast.error(
                                context,
                                title: 'Gagal Membuka Google Maps',
                                message: 'Google Maps tidak tersedia di perangkat ini.',
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(12.0),
                          child: Container(
                            width: 48.0,
                            height: 48.0,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(
                                color: AppColors.border,
                                width: 1.0,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                IconsaxPlusBold.map_1,
                                color: AppColors.primaryRed,
                                size: 21.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _toggleBookmark,
                        borderRadius: BorderRadius.circular(12.0),
                        child: Container(
                          width: 48.0,
                          height: 48.0,
                          decoration: BoxDecoration(
                            color: _isBookmarked
                                ? AppColors.primaryRedSoft
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: _isBookmarked
                                  ? AppColors.primaryRed.withValues(alpha: 0.35)
                                  : AppColors.border,
                              width: 1.0,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              _isBookmarked
                                  ? IconsaxPlusBold.bookmark
                                  : IconsaxPlusLinear.bookmark,
                              color: _isBookmarked
                                  ? AppColors.primaryRed
                                  : AppColors.textSecondary,
                              size: 21.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
