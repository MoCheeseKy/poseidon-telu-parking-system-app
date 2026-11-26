import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/data/models/parking_location.dart';

/// Clean floating route destination card displayed during Mode Fokus.
/// Floats with generous horizontal & bottom breathing room (matching the
/// floating bottom navbar) and stays focused strictly on route essentials:
/// title + status pill, gate address, distance/ETA, slot availability bar,
/// and Google Maps + Batalkan buttons (zero title dot, zero redundant X button).
class SelectedParkingSheet extends StatelessWidget {
  final ParkingLocation location;
  final VoidCallback onClose;
  final VoidCallback onOpenDetail;
  final VoidCallback onCancelDestination;
  final VoidCallback? onOpenGoogleMaps;
  final String? distanceText;
  final String? durationText;
  final bool isRoadRoute;
  final bool isLoadingRoute;

  const SelectedParkingSheet({
    super.key,
    required this.location,
    required this.onClose,
    required this.onOpenDetail,
    required this.onCancelDestination,
    this.onOpenGoogleMaps,
    this.distanceText,
    this.durationText,
    this.isRoadRoute = false,
    this.isLoadingRoute = false,
  });

  Color get _statusColor {
    switch (location.status) {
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

  Color get _badgeBgColor {
    switch (location.status) {
      case ParkingStatus.available:
        return AppColors.statusGreenBadgeBg;
      case ParkingStatus.warning:
        return AppColors.statusOrangeBadgeBg;
      case ParkingStatus.full:
        return AppColors.statusRedBadgeBg;
      case ParkingStatus.offline:
        return AppColors.cardSurface;
    }
  }

  Color get _badgeTextColor {
    switch (location.status) {
      case ParkingStatus.available:
        return AppColors.statusGreenBadgeText;
      case ParkingStatus.warning:
        return AppColors.statusOrangeBadgeText;
      case ParkingStatus.full:
        return AppColors.statusRed;
      case ParkingStatus.offline:
        return AppColors.textSecondary;
    }
  }

  String get _statusBadgeLabel {
    switch (location.status) {
      case ParkingStatus.available:
        return 'Tersedia';
      case ParkingStatus.warning:
        return 'Terbatas';
      case ParkingStatus.full:
        return 'Penuh';
      case ParkingStatus.offline:
        return 'Offline';
    }
  }

  String get _capacitySummary {
    switch (location.status) {
      case ParkingStatus.offline:
        return 'Data slot tidak tersedia';
      case ParkingStatus.full:
        return '0 dari ${location.totalSlots} slot tersedia';
      case ParkingStatus.available:
      case ParkingStatus.warning:
        return '${location.availableSlots} dari ${location.totalSlots} slot tersedia';
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, bottomInset + 16.0),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480.0),
          child: Container(
            key: const Key('selected_parking_compact_sheet'),
            padding: const EdgeInsets.fromLTRB(18.0, 18.0, 18.0, 18.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(color: AppColors.subtleCardBorder, width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 24.0,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Title + Status Badge (NO dot, NO redundant X button)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: InkWell(
                        key: const Key('open_parking_detail_button'),
                        onTap: onOpenDetail,
                        borderRadius: BorderRadius.circular(8.0),
                        child: Text(
                          location.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.sheetTitle.copyWith(
                            fontSize: 18.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: _badgeBgColor,
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Text(
                        _statusBadgeLabel,
                        style: AppTypography.badge.copyWith(
                          color: _badgeTextColor,
                        ),
                      ),
                    ),
                  ],
                ),

                // Gate & Sub-Area Address
                if (location.gateInfo.isNotEmpty ||
                    location.subArea.isNotEmpty) ...[
                  const SizedBox(height: 6.0),
                  Row(
                    children: [
                      const Icon(
                        IconsaxPlusBold.location,
                        size: 15.0,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6.0),
                      Expanded(
                        child: Text(
                          location.subArea.isNotEmpty
                              ? '${location.gateInfo}, ${location.subArea}'
                              : location.gateInfo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption,
                        ),
                      ),
                    ],
                  ),
                ],

                // Route Distance & Duration Metric Chips
                _buildRouteMetricsSection(),
                const SizedBox(height: 14.0),

                // Slot Availability Summary & Progress Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        _capacitySummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (location.status != ParkingStatus.offline) ...[
                      const SizedBox(width: 8.0),
                      Text(
                        '${location.occupiedSlots} terisi',
                        style: AppTypography.caption,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 7.0),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4.0),
                  child: Container(
                    height: 6.0,
                    width: double.infinity,
                    color: AppColors.cardSurface,
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: location.availabilityRatio,
                      child: Container(color: statusColor),
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),

                // Primary Actions: Google Maps + Batalkan
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRouteMetricsSection() {
    if (isLoadingRoute && (distanceText == null || distanceText!.isEmpty)) {
      return const Padding(
        padding: EdgeInsets.only(top: 10.0),
        child: Row(
          children: [
            SizedBox(
              width: 13.0,
              height: 13.0,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                color: AppColors.primaryRed,
              ),
            ),
            SizedBox(width: 8.0),
            Text(
              'Menghitung rute jalan...',
              style: AppTypography.caption,
            ),
          ],
        ),
      );
    }

    if (distanceText != null && distanceText!.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 10.0),
        child: Wrap(
          spacing: 8.0,
          runSpacing: 6.0,
          children: [
            _buildMetricChip(
              icon: isRoadRoute
                  ? IconsaxPlusBold.routing_2
                  : IconsaxPlusLinear.discover,
              label: distanceText!,
              highlight: true,
            ),
            if (durationText != null && durationText!.isNotEmpty)
              _buildMetricChip(
                icon: IconsaxPlusBold.clock,
                label: durationText!,
                highlight: false,
              ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildActionButtons() {
    if (onOpenGoogleMaps != null) {
      return Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 46.0,
              child: OutlinedButton(
                key: const Key('open_google_maps_button'),
                onPressed: onOpenGoogleMaps,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(
                    color: AppColors.border,
                    width: 1.2,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      IconsaxPlusBold.map_1,
                      size: 18.0,
                      color: AppColors.primaryRed,
                    ),
                    const SizedBox(width: 7.0),
                    Flexible(
                      child: Text(
                        'Google Maps',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.button.copyWith(
                          fontSize: 13.0,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10.0),
          Expanded(
            child: SizedBox(
              height: 46.0,
              child: ElevatedButton(
                key: const Key('cancel_destination_button'),
                onPressed: onCancelDestination,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.close_rounded,
                      size: 16.0,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6.0),
                    Flexible(
                      child: Text(
                        'Batalkan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.button.copyWith(
                          fontSize: 13.0,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 46.0,
      child: ElevatedButton(
        key: const Key('cancel_destination_button'),
        onPressed: onCancelDestination,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryRed,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.0),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.close_rounded,
              size: 16.0,
              color: Colors.white,
            ),
            const SizedBox(width: 8.0),
            Text(
              'Batalkan Tujuan',
              style: AppTypography.button.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricChip({
    required IconData icon,
    required String label,
    required bool highlight,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
      decoration: BoxDecoration(
        color: highlight ? AppColors.primaryRedSoft : AppColors.cardSurface,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14.0,
            color: highlight ? AppColors.primaryRed : AppColors.textSecondary,
          ),
          const SizedBox(width: 5.0),
          Text(
            label,
            style: AppTypography.badge.copyWith(
              color: highlight ? AppColors.primaryRed : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
