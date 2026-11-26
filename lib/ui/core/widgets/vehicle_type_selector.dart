import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/data/models/parking_location.dart';

class VehicleTypeSelector extends StatelessWidget {
  final VehicleType selectedType;
  final ValueChanged<VehicleType> onTypeChanged;

  const VehicleTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46.0,
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: AppColors.subtleCardBorder),
      ),
      padding: const EdgeInsets.all(4.0),
      child: Row(
        children: [
          Expanded(
            child: _buildOption(
              type: VehicleType.motor,
              label: 'Motor',
              activeIcon: Icons.two_wheeler_rounded,
              inactiveIcon: Icons.two_wheeler_rounded,
              isSelected: selectedType == VehicleType.motor,
            ),
          ),
          const SizedBox(width: 4.0),
          Expanded(
            child: _buildOption(
              type: VehicleType.mobil,
              label: 'Mobil',
              activeIcon: IconsaxPlusBold.car,
              inactiveIcon: IconsaxPlusLinear.car,
              isSelected: selectedType == VehicleType.mobil,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required VehicleType type,
    required String label,
    required IconData activeIcon,
    required IconData inactiveIcon,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => onTypeChanged(type),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryRed : Colors.transparent,
          borderRadius: BorderRadius.circular(10.0),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryRed.withValues(alpha: 0.24),
                    blurRadius: 8.0,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? activeIcon : inactiveIcon,
                size: 18.0,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 8.0),
              Text(
                label,
                style: AppTypography.button.copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
