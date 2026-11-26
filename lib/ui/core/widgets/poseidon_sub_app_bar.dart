import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_transitions.dart';
import 'package:poseidon/ui/core/widgets/poseidon_app_bar.dart';

/// Notch-safe, ultra-clean sub-page header with generous top breathing room:
/// - Left: tactile dashed-ring circular Back button (reference aesthetic).
/// - Right: optional tactile Notification bubble (no user avatar or header title
///   that could clash with device notches; titles live comfortably inside page body).
class PoseidonSubAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showActions;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onBackTap;

  const PoseidonSubAppBar({
    super.key,
    required this.title,
    this.showActions = true,
    this.onNotificationTap,
    this.onProfileTap,
    this.onBackTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(72.0);

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      color: AppColors.pageBackground,
      padding: EdgeInsets.fromLTRB(20.0, topPadding + 16.0, 20.0, 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Tooltip(
            message: 'Kembali',
            child: TactileScale(
              pressedScale: 0.88,
              onTap: onBackTap ?? () => Navigator.maybePop(context),
              child: SizedBox(
                key: const Key('sub_header_back_button'),
                width: 44.0,
                height: 44.0,
                child: CustomPaint(
                  painter: _DashedCircleRingPainter(
                    color: AppColors.textSecondary.withValues(alpha: 0.45),
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(2.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      IconsaxPlusLinear.arrow_left,
                      color: AppColors.textPrimary,
                      size: 19.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (showActions)
            NotificationBubbleButton(
              onTap: onNotificationTap,
              size: 44.0,
            )
          else
            const SizedBox(width: 44.0),
        ],
      ),
    );
  }
}

class _DashedCircleRingPainter extends CustomPainter {
  final Color color;

  const _DashedCircleRingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 1.0;
    const int dashCount = 14;
    const double sweepPerDash = (2 * math.pi) / dashCount;
    const double dashArc = sweepPerDash * 0.56;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * sweepPerDash;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        dashArc,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCircleRingPainter oldDelegate) =>
      oldDelegate.color != color;
}
