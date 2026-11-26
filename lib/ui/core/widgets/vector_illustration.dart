import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:poseidon/core/constants/app_colors.dart';

/// Centralized paths for Poseidon's custom vector SVG illustrations.
class AppVectorAssets {
  AppVectorAssets._();

  static const String cameraPermission =
      'assets/images/vector/camera_permission_vector.svg';
  static const String failed = 'assets/images/vector/failed_vector.svg';
  static const String gpsPermission =
      'assets/images/vector/gps_permission_vector.svg';
  static const String internetLost =
      'assets/images/vector/internet_lost_vector.svg';
  static const String loading = 'assets/images/vector/loading_vector.svg';
  static const String login = 'assets/images/vector/login_vector.svg';
  static const String notificationPermission =
      'assets/images/vector/notification_permission_vector.svg';
  static const String success = 'assets/images/vector/success_vector.svg';
  static const String warning = 'assets/images/vector/warning_vector.svg';
}

/// Playful, rounded pastel banner displaying one of Poseidon's SVG vector
/// illustrations inside bottom sheets and modals.
class VectorIllustrationBanner extends StatelessWidget {
  final String assetPath;
  final List<Color> gradientColors;
  final Color accentColor;
  final double height;
  final double illustrationHeight;

  const VectorIllustrationBanner({
    super.key,
    required this.assetPath,
    this.gradientColors = const [Color(0xFFFFE4E6), Color(0xFFFFF5F5)],
    this.accentColor = AppColors.primaryRed,
    this.height = 172.0,
    this.illustrationHeight = 142.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22.0),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: -28.0,
            top: -26.0,
            child: Container(
              width: 112.0,
              height: 112.0,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: -24.0,
            bottom: -30.0,
            child: Container(
              width: 132.0,
              height: 132.0,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.09),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: SvgPicture.asset(
              assetPath,
              height: illustrationHeight,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable floating circular close button placed above the top-right corner
/// of modal bottom sheets (Gojek signature detail).
class SheetFloatingCloseButton extends StatelessWidget {
  final Key? buttonKey;
  final VoidCallback onTap;

  const SheetFloatingCloseButton({
    super.key,
    this.buttonKey,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 18.0, bottom: 12.0),
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 4,
        shadowColor: Colors.black26,
        child: InkWell(
          key: buttonKey,
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox(
            width: 40.0,
            height: 40.0,
            child: Center(
              child: Icon(
                Icons.close_rounded,
                size: 20.0,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
