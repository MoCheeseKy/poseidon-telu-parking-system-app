import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_transitions.dart';

/// Floating sculpted white bottom navigation bar:
/// - Pure icon-only navigation (zero text labels, zero underline bars).
/// - Smooth organic convex center dome cradling the Telkom Red (#ED1E28)
///   circular "Cari Gedung Tujuan" button.
/// - 100% of interactive hit targets stay strictly inside the widget's bounds
///   so taps never leak to map/list items underneath.
class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCenterAction;

  const AppBottomNavBar({
    super.key,
    this.currentIndex = 0,
    required this.onTabSelected,
    required this.onCenterAction,
  });

  static const Color _telkomRed = AppColors.primaryRed; // #ED1E28
  static const double _barHeight = 62.0;
  static const double _crestRise = 16.0;
  static const double _totalHeight = _barHeight + _crestRise;
  static const double _centerButtonSize = 54.0;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.0, 4.0, 16.0, bottomInset + 12.0),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460.0),
          child: SizedBox(
            height: _totalHeight,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // 1. Custom-painted dark capsule with smooth organic center dome
                Positioned.fill(
                  child: CustomPaint(
                    painter: _SculptedNavCapsulePainter(
                      barHeight: _barHeight,
                      crestRise: _crestRise,
                    ),
                  ),
                ),

                // 2. Pure icon-only navigation items anchored inside the dark pill
                Positioned(
                  left: 10.0,
                  right: 10.0,
                  bottom: 0.0,
                  height: _barHeight,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildNavItem(
                        activeIcon: IconsaxPlusBold.map_1,
                        inactiveIcon: IconsaxPlusLinear.map_1,
                        tooltip: 'Peta',
                        index: 0,
                      ),
                      _buildNavItem(
                        activeIcon: IconsaxPlusBold.flag,
                        inactiveIcon: IconsaxPlusLinear.flag,
                        tooltip: 'Laporan',
                        index: 1,
                      ),
                      const SizedBox(width: 78.0),
                      _buildNavItem(
                        activeIcon: IconsaxPlusBold.chart_21,
                        inactiveIcon: IconsaxPlusLinear.chart_21,
                        tooltip: 'Aktivitas',
                        index: 2,
                      ),
                      _buildNavItem(
                        activeIcon: IconsaxPlusBold.profile_circle,
                        inactiveIcon: IconsaxPlusLinear.profile_circle,
                        tooltip: 'Akun',
                        index: 3,
                      ),
                    ],
                  ),
                ),

                // 3. Telkom Red (#ED1E28) circular center CTA inside bounds
                Positioned(
                  top: 6.0,
                  child: Tooltip(
                    message: 'Cari Gedung Tujuan',
                    child: TactileScale(
                      pressedScale: 0.90,
                      onTap: onCenterAction,
                      child: Container(
                        width: _centerButtonSize,
                        height: _centerButtonSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _telkomRed,
                          boxShadow: [
                            BoxShadow(
                              color: _telkomRed.withValues(alpha: 0.32),
                              blurRadius: 14.0,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          shape: const CircleBorder(),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: const Key('center_action_button'),
                            onTap: onCenterAction,
                            customBorder: const CircleBorder(),
                            child: const Center(
                              child: Icon(
                                IconsaxPlusBold.direct_up,
                                color: Colors.white,
                                size: 24.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData activeIcon,
    required IconData inactiveIcon,
    required String tooltip,
    required int index,
  }) {
    final isSelected = currentIndex == index;
    const inactiveColor = AppColors.textSecondary;

    return Expanded(
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onTabSelected(index),
            borderRadius: BorderRadius.circular(18.0),
            splashColor: _telkomRed.withValues(alpha: 0.08),
            highlightColor: _telkomRed.withValues(alpha: 0.04),
            child: SizedBox(
              height: _barHeight,
              child: Center(
                child: AnimatedScale(
                  scale: isSelected ? 1.16 : 1.0,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  child: Icon(
                    isSelected ? activeIcon : inactiveIcon,
                    size: 24.0,
                    color: isSelected ? _telkomRed : inactiveColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the sculpted white capsule with a smooth organic top-center hill
/// that seamlessly cradles the floating circular CTA button.
class _SculptedNavCapsulePainter extends CustomPainter {
  final double barHeight;
  final double crestRise;

  const _SculptedNavCapsulePainter({
    required this.barHeight,
    required this.crestRise,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final topY = crestRise;
    final bottomY = size.height;
    final radius = 26.0;
    final cx = size.width / 2;

    const double hillHalfWidth = 52.0;
    const double shoulderPull = 26.0;
    const double crestPull = 24.0;

    final path = Path()
      ..moveTo(radius, topY)
      ..lineTo(cx - hillHalfWidth, topY)
      ..cubicTo(
        cx - hillHalfWidth + shoulderPull,
        topY,
        cx - crestPull,
        0.0,
        cx,
        0.0,
      )
      ..cubicTo(
        cx + crestPull,
        0.0,
        cx + hillHalfWidth - shoulderPull,
        topY,
        cx + hillHalfWidth,
        topY,
      )
      ..lineTo(size.width - radius, topY)
      ..arcToPoint(
        Offset(size.width, topY + radius),
        radius: Radius.circular(radius),
      )
      ..lineTo(size.width, bottomY - radius)
      ..arcToPoint(
        Offset(size.width - radius, bottomY),
        radius: Radius.circular(radius),
      )
      ..lineTo(radius, bottomY)
      ..arcToPoint(
        Offset(0.0, bottomY - radius),
        radius: Radius.circular(radius),
      )
      ..lineTo(0.0, topY + radius)
      ..arcToPoint(
        Offset(radius, topY),
        radius: Radius.circular(radius),
      )
      ..close();

    canvas.drawShadow(
      path.shift(const Offset(0, 4)),
      Colors.black.withValues(alpha: 0.14),
      18.0,
      true,
    );

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(path, paint);

    final rimPaint = Paint()
      ..color = AppColors.subtleCardBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..isAntiAlias = true;
    canvas.drawPath(path, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _SculptedNavCapsulePainter oldDelegate) {
    return oldDelegate.barHeight != barHeight ||
        oldDelegate.crestRise != crestRise;
  }
}
