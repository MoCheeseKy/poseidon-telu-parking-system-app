import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_transitions.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/data/models/report_item.dart';

/// Structured GoFood-style report history card with uniform alignment across
/// all status lengths (eliminates uneven wrapping).
class ReportCardItem extends StatelessWidget {
  final ReportItem report;
  final VoidCallback onTap;

  const ReportCardItem({
    super.key,
    required this.report,
    required this.onTap,
  });

  IconData get _statusIcon {
    switch (report.status) {
      case ReportStatus.selesai:
        return IconsaxPlusBold.tick_circle;
      case ReportStatus.sedangDitinjau:
        return IconsaxPlusBold.clock;
      case ReportStatus.ditindaklanjuti:
        return IconsaxPlusBold.warning_2;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TactileScale(
      pressedScale: 0.985,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.0),
          border: Border.all(color: AppColors.subtleCardBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.028),
              blurRadius: 12.0,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18.0),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row: Status badge on left, reference code on right
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                          vertical: 5.0,
                        ),
                        decoration: BoxDecoration(
                          color: report.status.backgroundColor,
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _statusIcon,
                              size: 13.5,
                              color: report.status.textColor,
                            ),
                            const SizedBox(width: 5.5),
                            Text(
                              report.status.label,
                              style: AppTypography.badge.copyWith(
                                color: report.status.textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Flexible(
                        child: Text(
                          report.reportNumber,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12.0),

                  // Body: Title + 2-line description
                  Text(
                    report.title,
                    style: AppTypography.cardTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5.0),
                  Text(
                    report.description,
                    style: AppTypography.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 14.0),

                  // Footer: Consistent single-line timestamp & detail cue
                  const Divider(height: 1.0, color: Color(0xFFF0F2F5)),
                  const SizedBox(height: 11.0),
                  Row(
                    children: [
                      const Icon(
                        IconsaxPlusLinear.clock,
                        size: 14.0,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 5.0),
                      Expanded(
                        child: Text(
                          report.timestamp,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Detail',
                            style: AppTypography.label.copyWith(
                              fontSize: 12.0,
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}
