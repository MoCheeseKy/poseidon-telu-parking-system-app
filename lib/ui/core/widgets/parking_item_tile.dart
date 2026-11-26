import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/data/models/parking_location.dart';

class ParkingItemTile extends StatelessWidget {
  final ParkingLocation location;
  final VoidCallback? onTap;
  final bool isCardStyle;
  final String? customSubtitle;
  final String? distanceText;

  const ParkingItemTile({
    super.key,
    required this.location,
    this.onTap,
    this.isCardStyle = false,
    this.customSubtitle,
    this.distanceText,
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

  String get _statusText {
    if (location.customStatusText != null) {
      return location.customStatusText!;
    }
    return '${location.availableSlots} slot';
  }

  @override
  Widget build(BuildContext context) {
    if (isCardStyle) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.0),
          border: Border.all(color: AppColors.subtleCardBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 10.0,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18.0),
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildLeadingBadge(size: 42.0),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            location.name,
                            style: AppTypography.cardTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (location.subArea.isNotEmpty) ...[
                            const SizedBox(height: 3.0),
                            Text(
                              location.subArea,
                              style: AppTypography.caption,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    _buildSlotBadge(),
                  ],
                ),
                if (distanceText != null || customSubtitle != null) ...[
                  const SizedBox(height: 12.0),
                  const Divider(height: 1.0, color: Color(0xFFF0F2F5)),
                  const SizedBox(height: 10.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            IconsaxPlusBold.routing_2,
                            size: 15.0,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 5.0),
                          Text(
                            distanceText ?? customSubtitle!,
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Pilih',
                            style: AppTypography.label.copyWith(
                              color: AppColors.primaryRed,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 3.0),
                          const Icon(
                            IconsaxPlusLinear.arrow_right_3,
                            size: 14.0,
                            color: AppColors.primaryRed,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    // Crisp, breathable Gojek-style list tile for Home Map sheet
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.0),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14.0,
              vertical: 13.0,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: AppColors.subtleCardBorder),
            ),
            child: Row(
              children: [
                _buildLeadingBadge(size: 40.0),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        location.name,
                        style: AppTypography.cardTitle.copyWith(fontSize: 14.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (location.gateInfo.isNotEmpty) ...[
                        const SizedBox(height: 2.0),
                        Text(
                          location.gateInfo,
                          style: AppTypography.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10.0),
                _buildSlotBadge(),
                const SizedBox(width: 6.0),
                const Icon(
                  IconsaxPlusLinear.arrow_right_3,
                  size: 15.0,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSlotBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
      decoration: BoxDecoration(
        color: _badgeBgColor,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Text(
        _statusText,
        style: AppTypography.badge.copyWith(color: _badgeTextColor),
      ),
    );
  }

  Widget _buildLeadingBadge({required double size}) {
    if (location.isFavorite) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.primaryRedSoft,
          borderRadius: BorderRadius.circular(12.0),
        ),
        alignment: Alignment.center,
        child: const Icon(
          IconsaxPlusBold.bookmark,
          size: 19.0,
          color: AppColors.primaryRed,
        ),
      );
    }

    final IconData icon;
    switch (location.status) {
      case ParkingStatus.offline:
        icon = IconsaxPlusBold.wifi_square;
        break;
      case ParkingStatus.full:
        icon = IconsaxPlusBold.forbidden_2;
        break;
      case ParkingStatus.available:
      case ParkingStatus.warning:
        icon = location.vehicleType == VehicleType.motor
            ? Icons.two_wheeler_rounded
            : IconsaxPlusBold.car;
        break;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _badgeBgColor,
        borderRadius: BorderRadius.circular(12.0),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 20.0,
        color: _statusColor,
      ),
    );
  }
}
