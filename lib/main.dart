import 'dart:async';

import 'package:flutter/material.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_theme.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/data/mock/mock_notification_data.dart';
import 'package:poseidon/data/mock/mock_user_profile_data.dart';
import 'package:poseidon/data/models/activity_analytics.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/data/stores/activity_store.dart';
import 'package:poseidon/data/stores/parking_store.dart';
import 'package:poseidon/data/stores/report_store.dart';
import 'package:poseidon/services/location_service.dart';
import 'package:poseidon/ui/core/widgets/poseidon_brand_logo.dart';
import 'package:poseidon/ui/features/home/views/home_map_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PoseidonApp());
}

Future<void> _bootstrapStores() async {
  await MockUserProfileData.sharedStore.initializeSession();
  await Future.wait([
    ParkingStore.sharedStore.loadAll(),
    ReportStore.sharedStore.loadReports(),
    MockNotificationData.sharedStore.loadNotifications(),
    ActivityStore.sharedStore.loadAnalytics(
      vehicleType: VehicleType.motor,
      timeRange: TimeRangeFilter.days7,
    ),
  ]);
}

class PoseidonApp extends StatelessWidget {
  final LocationService locationService;
  final bool skipSplash;

  const PoseidonApp({
    super.key,
    this.locationService = const LocationService(),
    this.skipSplash = false,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Poseidon Smart Parking',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: skipSplash
          ? HomeMapScreen(locationService: locationService)
          : _PoseidonSplashScreen(locationService: locationService),
    );
  }
}

/// Branded app loading screen (one of only two places the Poseidon logo
/// appears, alongside the About Us screen) that smoothly cross-fades into
/// the full-screen map once initial stores finish bootstrapping.
class _PoseidonSplashScreen extends StatefulWidget {
  final LocationService locationService;

  const _PoseidonSplashScreen({required this.locationService});

  @override
  State<_PoseidonSplashScreen> createState() => _PoseidonSplashScreenState();
}

class _PoseidonSplashScreenState extends State<_PoseidonSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.82, end: 1.0).animate(curved);
    _controller.forward();
    unawaited(_initAndNavigate());
  }

  Future<void> _initAndNavigate() async {
    await Future.wait([
      _bootstrapStores().timeout(
        const Duration(seconds: 3),
        onTimeout: () {},
      ),
      Future<void>.delayed(const Duration(milliseconds: 1100)),
    ]);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, _, _) =>
            HomeMapScreen(locationService: widget.locationService),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24.0),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryRed.withValues(alpha: 0.24),
                        blurRadius: 24.0,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24.0),
                    child: Image.asset(
                      'assets/images/poseidong_logo.jpg',
                      width: 88.0,
                      height: 88.0,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const PoseidonBrandLogo(
                        size: 88.0,
                        borderRadius: 24.0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18.0),
                Text(
                  'Poseidon',
                  style: AppTypography.pageTitle.copyWith(fontSize: 26.0),
                ),
                const SizedBox(height: 4.0),
                const Text(
                  'Smart Parking Telkom University',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 28.0),
                const SizedBox(
                  width: 24.0,
                  height: 24.0,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primaryRed,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
