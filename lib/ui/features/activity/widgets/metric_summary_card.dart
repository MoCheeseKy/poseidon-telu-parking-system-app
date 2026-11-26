import 'package:flutter/material.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_typography.dart';

class MetricSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String? unit;
  final String subtitle;
  final IconData icon;
  final Color? iconColor;
  final Color? iconBgColor;
  final Color? valueColor;

  const MetricSummaryCard({
    super.key,
    required this.title,
    required this.value,
    this.unit,
    required this.subtitle,
    required this.icon,
    this.iconColor,
    this.iconBgColor,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.0),
        border: Border.all(color: AppColors.subtleCardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10.0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8.0),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        value,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: value.length > 5 ? 21.0 : 28.0,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: valueColor ?? AppColors.textPrimary,
                        ),
                      ),
                      if (unit != null) ...[
                        const SizedBox(width: 5.0),
                        Text(
                          unit!,
                          style: AppTypography.sectionTitle.copyWith(
                            color: valueColor ?? AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          const SizedBox(width: 14.0),
          Container(
            width: 46.0,
            height: 46.0,
            decoration: BoxDecoration(
              color: iconBgColor ?? AppColors.cardSurface,
              borderRadius: BorderRadius.circular(14.0),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 22.0,
              color: iconColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
