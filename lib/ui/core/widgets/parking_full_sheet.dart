import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_transitions.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/services/recommendation_service.dart';
import 'package:poseidon/ui/core/widgets/vector_illustration.dart';

/// Playful bottom sheet shown when a user attempts to navigate to a FULL
/// parking area, preventing wasted trips and presenting the nearest available
/// alternative parking locations to route to immediately.
class ParkingFullSheet extends StatelessWidget {
  final ParkingLocation fullLocation;
  final List<({ParkingLocation location, String distanceLabel})> alternatives;

  const ParkingFullSheet({
    super.key,
    required this.fullLocation,
    required this.alternatives,
  });

  /// Computes up to 3 nearest available alternatives of the same vehicle type
  /// and displays the sheet. Returns the chosen alternative [ParkingLocation],
  /// or `null` if dismissed.
  static Future<ParkingLocation?> show(
    BuildContext context, {
    required ParkingLocation fullLocation,
    required List<ParkingLocation> allLocations,
  }) {
    final candidates = allLocations.where((loc) {
      return loc.id != fullLocation.id &&
          loc.vehicleType == fullLocation.vehicleType &&
          loc.status != ParkingStatus.full &&
          loc.status != ParkingStatus.offline &&
          loc.availableSlots > 0;
    }).toList();

    final scored = candidates.map((loc) {
      final meters = RecommendationService.calculateStraightLineDistanceMeters(
        startLatitude: fullLocation.latitude,
        startLongitude: fullLocation.longitude,
        endLatitude: loc.latitude,
        endLongitude: loc.longitude,
      );
      final distanceLabel = meters.isFinite
          ? RecommendationService.formatStraightLineDistance(meters)
          : 'Area kampus';
      return (location: loc, meters: meters, distanceLabel: distanceLabel);
    }).toList()
      ..sort((a, b) => a.meters.compareTo(b.meters));

    final topAlternatives = scored
        .take(3)
        .map((e) => (location: e.location, distanceLabel: e.distanceLabel))
        .toList();

    return showModalBottomSheet<ParkingLocation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => ParkingFullSheet(
        fullLocation: fullLocation,
        alternatives: topAlternatives,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560.0,
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: SmoothEntrance(
          offsetY: 22.0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SheetFloatingCloseButton(
                buttonKey: const Key('parking_full_close_button'),
                onTap: () => Navigator.pop(context),
              ),
              Flexible(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28.0),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        22.0,
                        22.0,
                        22.0,
                        24.0,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const VectorIllustrationBanner(
                            assetPath: AppVectorAssets.warning,
                            gradientColors: [
                              Color(0xFFFEF3C7),
                              Color(0xFFFFFBEB),
                            ],
                            accentColor: AppColors.statusOrange,
                            height: 152.0,
                            illustrationHeight: 124.0,
                          ),
                          const SizedBox(height: 18.0),
                          Text(
                            'Yah, ${fullLocation.name} Penuh!',
                            textAlign: TextAlign.center,
                            style: AppTypography.sheetTitle.copyWith(
                              fontSize: 19.5,
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          Text(
                            alternatives.isNotEmpty
                                ? 'Area parkir ini sedang tidak memiliki slot kosong. Pilih alternatif terdekat di bawah ini untuk langsung diarahkan:'
                                : 'Saat ini semua area parkir sejenis sedang penuh. Coba periksa kembali beberapa saat lagi.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 13.0,
                              height: 1.5,
                            ),
                          ),
                          if (alternatives.isNotEmpty) ...[
                            const SizedBox(height: 18.0),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'ALTERNATIF PARKIRAN TERDEKAT',
                                style: AppTypography.overline,
                              ),
                            ),
                            const SizedBox(height: 10.0),
                            for (int i = 0; i < alternatives.length; i++) ...[
                              if (i > 0) const SizedBox(height: 10.0),
                              _buildAlternativeCard(context, alternatives[i]),
                            ],
                          ],
                          const SizedBox(height: 20.0),
                          SizedBox(
                            width: double.infinity,
                            height: 46.0,
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primaryRed,
                                side: const BorderSide(
                                  color: AppColors.primaryRed,
                                  width: 1.2,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                'Tutup',
                                style: AppTypography.button.copyWith(
                                  color: AppColors.primaryRed,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlternativeCard(
    BuildContext context,
    ({ParkingLocation location, String distanceLabel}) alt,
  ) {
    final loc = alt.location;
    final isWarning = loc.status == ParkingStatus.warning;
    final badgeBg = isWarning
        ? AppColors.statusOrangeBadgeBg
        : AppColors.statusGreenBadgeBg;
    final badgeFg = isWarning
        ? AppColors.statusOrangeBadgeText
        : AppColors.statusGreenBadgeText;

    return Material(
      color: AppColors.surfaceGrey,
      borderRadius: BorderRadius.circular(16.0),
      child: InkWell(
        key: ValueKey('full_alt_${loc.id}'),
        borderRadius: BorderRadius.circular(16.0),
        onTap: () => Navigator.pop(context, loc),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 13.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: AppColors.subtleCardBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 40.0,
                height: 40.0,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.0),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  IconsaxPlusBold.direct_up,
                  size: 19.0,
                  color: AppColors.primaryRed,
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle.copyWith(fontSize: 14.0),
                    ),
                    const SizedBox(height: 3.0),
                    Text(
                      alt.distanceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9.0,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Text(
                  '${loc.availableSlots} slot',
                  style: AppTypography.badge.copyWith(color: badgeFg),
                ),
              ),
              const SizedBox(width: 6.0),
              const Icon(
                IconsaxPlusLinear.arrow_right_3,
                size: 16.0,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
