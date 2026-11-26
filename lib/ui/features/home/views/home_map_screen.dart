import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_transitions.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/data/mock/mock_user_profile_data.dart';
import 'package:poseidon/data/models/building.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/data/models/route_info.dart';
import 'package:poseidon/data/stores/parking_store.dart';
import 'package:poseidon/services/location_service.dart';
import 'package:poseidon/services/recommendation_service.dart';
import 'package:poseidon/services/routing_service.dart';
import 'package:poseidon/ui/core/widgets/app_bottom_nav_bar.dart';
import 'package:poseidon/ui/core/widgets/app_toast.dart';
import 'package:poseidon/ui/core/widgets/drag_handle.dart';
import 'package:poseidon/ui/core/widgets/interactive_map_canvas.dart';
import 'package:poseidon/ui/core/widgets/loading_dialog.dart';
import 'package:poseidon/ui/core/widgets/parking_full_sheet.dart';
import 'package:poseidon/ui/core/widgets/parking_item_tile.dart';
import 'package:poseidon/ui/core/widgets/permission_request_sheet.dart';
import 'package:poseidon/ui/core/widgets/poseidon_app_bar.dart';
import 'package:poseidon/ui/core/widgets/selected_parking_sheet.dart';
import 'package:poseidon/ui/core/widgets/shimmer_skeleton.dart';
import 'package:poseidon/ui/core/widgets/vector_illustration.dart';
import 'package:poseidon/ui/core/widgets/vehicle_type_selector.dart';
import 'package:poseidon/ui/features/activity/views/activity_screen.dart';
import 'package:poseidon/ui/features/detail/views/parking_detail_sheet.dart';
import 'package:poseidon/ui/features/profile/views/profile_screen.dart';
import 'package:poseidon/ui/features/report/views/report_screen.dart';
import 'package:poseidon/ui/features/search/views/search_destination_sheet.dart';

class HomeMapScreen extends StatefulWidget {
  final LocationService locationService;
  final RoutingService? routingService;

  const HomeMapScreen({
    super.key,
    this.locationService = const LocationService(),
    this.routingService,
  });

  @override
  State<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends State<HomeMapScreen> {
  static const double _rerouteDistanceThresholdMeters = 25.0;

  int _currentNavIndex = 0;
  VehicleType _selectedVehicle = VehicleType.motor;

  late final RoutingService _routingService;
  late final ValueNotifier<ParkingLocation?> _selectedLocationNotifier;
  late final ValueNotifier<LatLng?> _userLocationNotifier;
  late final ValueNotifier<bool> _isRouteVisibleNotifier;
  late final ValueNotifier<bool> _isFocusModeNotifier;
  late final ValueNotifier<RouteInfo?> _routeInfoNotifier;
  late final ValueNotifier<bool> _isRoutingLoadingNotifier;
  late final ParkingMapController _parkingMapController;

  StreamSubscription<LatLng>? _positionStreamSubscription;
  LatLng? _lastRoutedOrigin;
  int _routeRequestGeneration = 0;

  @override
  void initState() {
    super.initState();
    _routingService = widget.routingService ?? RoutingService();
    _selectedVehicle =
        MockUserProfileData.sharedStore.primaryVehicle?.vehicleType ??
        VehicleType.motor;
    _selectedLocationNotifier = ValueNotifier<ParkingLocation?>(null);
    _userLocationNotifier = ValueNotifier<LatLng?>(null);
    _isRouteVisibleNotifier = ValueNotifier<bool>(true);
    _isFocusModeNotifier = ValueNotifier<bool>(false);
    _routeInfoNotifier = ValueNotifier<RouteInfo?>(null);
    _isRoutingLoadingNotifier = ValueNotifier<bool>(false);
    _parkingMapController = ParkingMapController();

    _selectedLocationNotifier.addListener(_syncFocusModeState);
    _userLocationNotifier.addListener(_syncFocusModeState);
    _isRouteVisibleNotifier.addListener(_syncFocusModeState);
  }

  @override
  void dispose() {
    _stopLiveLocationTracking();
    _selectedLocationNotifier.removeListener(_syncFocusModeState);
    _userLocationNotifier.removeListener(_syncFocusModeState);
    _isRouteVisibleNotifier.removeListener(_syncFocusModeState);
    _selectedLocationNotifier.dispose();
    _userLocationNotifier.dispose();
    _isRouteVisibleNotifier.dispose();
    _isFocusModeNotifier.dispose();
    _routeInfoNotifier.dispose();
    _isRoutingLoadingNotifier.dispose();
    super.dispose();
  }

  void _syncFocusModeState() {
    final active = _isFocusModeActive;
    if (_isFocusModeNotifier.value != active) {
      _isFocusModeNotifier.value = active;
    }
  }

  bool get _isFocusModeActive {
    final hasSelection = _selectedLocationNotifier.value != null;
    final userPos = _userLocationNotifier.value;
    final hasUserPos = userPos != null &&
        Building.isValidCoordinate(userPos.latitude, userPos.longitude);
    final isRouteVisible = _isRouteVisibleNotifier.value;
    return isRouteVisible && hasSelection && hasUserPos;
  }

  void _openSearchSheet() {
    SearchDestinationSheet.show(
      context,
      initialVehicleType: _selectedVehicle,
      buildings: ParkingStore.sharedStore.buildings,
      parkingLocations: ParkingStore.sharedStore.allLocations,
      onParkingSelected: (loc) =>
          _handleParkingSelected(loc, focusCamera: true),
    );
  }

  void _openParkingListSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return ListenableBuilder(
              listenable: Listenable.merge([
                ParkingStore.sharedStore,
                MockUserProfileData.sharedStore,
              ]),
              builder: (context, _) {
                final favoriteIds =
                    MockUserProfileData.sharedStore.favoriteParkingIds;
                final visibleLocations = ParkingStore.sharedStore
                    .locationsByVehicle(_selectedVehicle)
                    .map(
                      (loc) => loc.copyWith(
                        isFavorite: favoriteIds.contains(loc.id),
                      ),
                    )
                    .toList();
                final favoriteLocations = ParkingStore.sharedStore
                    .favoritesByVehicle(_selectedVehicle, favoriteIds);

                return DraggableScrollableSheet(
                  initialChildSize: 0.72,
                  minChildSize: 0.42,
                  maxChildSize: 0.94,
                  expand: false,
                  snap: true,
                  snapSizes: const [0.42, 0.72, 0.94],
                  builder: (context, scrollController) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SheetFloatingCloseButton(
                          buttonKey: const Key('parking_list_close_button'),
                          onTap: () => Navigator.of(sheetContext).pop(),
                        ),
                        Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(28.0),
                              ),
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 600.0,
                                ),
                                child: ListView(
                                  controller: scrollController,
                                  padding: const EdgeInsets.fromLTRB(
                                    20.0,
                                    10.0,
                                    20.0,
                                    32.0,
                                  ),
                                  physics: const BouncingScrollPhysics(),
                                  children: [
                                    const DragHandle(),
                                    Text(
                                      'Halo, ${MockUserProfileData.sharedStore.profile.firstName}',
                                      style: AppTypography.sheetTitle,
                                    ),
                                    const SizedBox(height: 4.0),
                                    const Text(
                                      'Temukan area parkir terbaik di Telkom University.',
                                      style: AppTypography.bodySmall,
                                    ),
                                    const SizedBox(height: 16.0),

                                    // Quick Destination Search Pill
                                    Material(
                                      color: AppColors.surfaceGrey,
                                      borderRadius: BorderRadius.circular(16.0),
                                      child: InkWell(
                                        onTap: () {
                                          Navigator.of(sheetContext).pop();
                                          _openSearchSheet();
                                        },
                                        borderRadius: BorderRadius.circular(
                                          16.0,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14.0,
                                            vertical: 13.0,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              16.0,
                                            ),
                                            border: Border.all(
                                              color: AppColors.subtleCardBorder,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 34.0,
                                                height: 34.0,
                                                decoration: BoxDecoration(
                                                  color:
                                                      AppColors.primaryRedSoft,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        10.0,
                                                      ),
                                                ),
                                                alignment: Alignment.center,
                                                child: const Icon(
                                                  IconsaxPlusLinear
                                                      .search_normal_1,
                                                  size: 18.0,
                                                  color: AppColors.primaryRed,
                                                ),
                                              ),
                                              const SizedBox(width: 12.0),
                                              Expanded(
                                                child: Text(
                                                  'Mau ke gedung mana hari ini?',
                                                  style: AppTypography.body
                                                      .copyWith(
                                                        color: AppColors
                                                            .textSecondary,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 8.0),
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
                                    const SizedBox(height: 16.0),

                                    // Vehicle Type Selector
                                    VehicleTypeSelector(
                                      selectedType: _selectedVehicle,
                                      onTypeChanged: (type) {
                                        if (_selectedVehicle == type) return;
                                        if (_selectedLocationNotifier
                                                .value
                                                ?.vehicleType !=
                                            type) {
                                          _selectedLocationNotifier.value =
                                              null;
                                        }
                                        setState(() {
                                          _selectedVehicle = type;
                                        });
                                        setModalState(() {});
                                      },
                                    ),
                                    const SizedBox(height: 22.0),

                                    // FAVORIT TERSIMPAN
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'FAVORIT TERSIMPAN',
                                          style: AppTypography.overline,
                                        ),
                                        if (favoriteLocations.isNotEmpty)
                                          Text(
                                            '${favoriteLocations.length} lokasi',
                                            style: AppTypography.caption,
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 10.0),

                                    if (favoriteLocations.isEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14.0,
                                          vertical: 14.0,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceGrey,
                                          borderRadius: BorderRadius.circular(
                                            14.0,
                                          ),
                                          border: Border.all(
                                            color: AppColors.subtleCardBorder,
                                          ),
                                        ),
                                        child: const Text(
                                          'Belum ada lokasi parkir favorit tersimpan.',
                                          style: AppTypography.caption,
                                        ),
                                      )
                                    else
                                      ...favoriteLocations.map(
                                        (favLoc) => ParkingItemTile(
                                          location: favLoc,
                                          onTap: () {
                                            Navigator.of(sheetContext).pop();
                                            _openParkingDetail(favLoc);
                                          },
                                        ),
                                      ),
                                    const SizedBox(height: 20.0),

                                    // SEMUA LOKASI PARKIR
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'SEMUA LOKASI PARKIR',
                                          style: AppTypography.overline,
                                        ),
                                        Text(
                                          '${visibleLocations.length} area',
                                          style: AppTypography.caption,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10.0),

                                    if (ParkingStore.sharedStore.isLoading &&
                                        visibleLocations.isEmpty)
                                      const ParkingListSkeleton(itemCount: 4)
                                    else
                                      ...visibleLocations.map(
                                        (loc) => ParkingItemTile(
                                          location: loc,
                                          onTap: () {
                                            Navigator.of(sheetContext).pop();
                                            _openParkingDetail(loc);
                                          },
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  /// Blocks routing to FULL parking areas (showing nearest alternatives sheet),
  /// then triggers GPS request before entering Mode Fokus.
  Future<void> _handleParkingSelected(
    ParkingLocation location, {
    bool focusCamera = false,
  }) async {
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;

    // Prevent directing the user to a FULL parking lot -> show alternatives sheet
    if (location.status == ParkingStatus.full || location.availableSlots <= 0) {
      final alternative = await ParkingFullSheet.show(
        context,
        fullLocation: location,
        allLocations: ParkingStore.sharedStore.allLocations,
      );
      if (!mounted || alternative == null) return;
      await _handleParkingSelected(alternative, focusCamera: true);
      return;
    }

    // Check if valid GPS coordinates are already available
    final currentUserPos = _userLocationNotifier.value;
    if (currentUserPos != null &&
        Building.isValidCoordinate(
          currentUserPos.latitude,
          currentUserPos.longitude,
        )) {
      await _enterFocusMode(location, focusCamera: focusCamera);
      return;
    }

    // GPS is not ready yet -> ask nicely with Gojek-style permission sheet first
    final allowed = await PermissionRequestSheet.ensureAccepted(
      context,
      kind: AppPermissionKind.location,
    );
    if (!mounted || !allowed) return;

    // Trigger blocking modal & native/browser GPS prompt
    final result = await LoadingDialog.run(
      context,
      message: 'Mencari posisi GPS...',
      action: () => widget.locationService.getCurrentLocation(),
    );
    if (!mounted) return;

    if (result.isSuccess && result.coordinates != null) {
      _userLocationNotifier.value = result.coordinates;
      await _enterFocusMode(location, focusCamera: focusCamera);
      return;
    }

    String? actionLabel;
    VoidCallback? onAction;
    if (result.status == LocationResultStatus.permissionPermanentlyDenied) {
      actionLabel = 'Pengaturan';
      onAction = () => widget.locationService.openAppSettings();
    } else if (result.status == LocationResultStatus.serviceDisabled) {
      actionLabel = 'Aktifkan';
      onAction = () => widget.locationService.openLocationSettings();
    }
    await AppToast.warning(
      context,
      title: 'Akses GPS Diperlukan',
      message:
          result.status == LocationResultStatus.permissionDenied ||
                  result.status ==
                      LocationResultStatus.permissionPermanentlyDenied
              ? 'Izinkan akses lokasi agar rute ke tujuan parkir dapat ditampilkan.'
              : result.message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  Future<void> _enterFocusMode(
    ParkingLocation location, {
    bool focusCamera = false,
  }) async {
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    final needsStateSync =
        _currentNavIndex != 0 || _selectedVehicle != location.vehicleType;
    if (needsStateSync) {
      setState(() {
        _currentNavIndex = 0;
        _selectedVehicle = location.vehicleType;
      });
    }

    _selectedLocationNotifier.value = location;
    _isRouteVisibleNotifier.value = true;
    _routeInfoNotifier.value = null;
    _lastRoutedOrigin = null;

    _startLiveLocationTracking();

    await LoadingDialog.run(
      context,
      message: 'Menyiapkan rute jalan...',
      action: () => _refreshRoute(fitCamera: focusCamera),
    );
  }

  void _startLiveLocationTracking() {
    if (_positionStreamSubscription != null) return;
    _positionStreamSubscription = widget.locationService
        .watchUserLocation(distanceFilterMeters: 8)
        .listen((position) {
          if (!mounted || !_isFocusModeActive) return;
          _userLocationNotifier.value = position;

          final lastOrigin = _lastRoutedOrigin;
          if (lastOrigin == null) {
            _refreshRoute(fitCamera: false);
            return;
          }

          final movedMeters =
              RecommendationService.calculateStraightLineDistanceMeters(
                startLatitude: lastOrigin.latitude,
                startLongitude: lastOrigin.longitude,
                endLatitude: position.latitude,
                endLongitude: position.longitude,
              );
          if (!movedMeters.isFinite ||
              movedMeters >= _rerouteDistanceThresholdMeters) {
            _refreshRoute(fitCamera: false);
          }
        });
  }

  void _stopLiveLocationTracking() {
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
  }

  Future<void> _refreshRoute({required bool fitCamera}) async {
    final origin = _userLocationNotifier.value;
    final destination = _selectedLocationNotifier.value;
    if (origin == null ||
        destination == null ||
        !destination.hasValidCoordinates ||
        !Building.isValidCoordinate(origin.latitude, origin.longitude) ||
        !_isRouteVisibleNotifier.value) {
      return;
    }

    final requestId = ++_routeRequestGeneration;
    _lastRoutedOrigin = origin;
    _isRoutingLoadingNotifier.value = true;

    final info = await _routingService.fetchRoute(
      origin: origin,
      destination: destination.coordinates,
      vehicleType: destination.vehicleType,
    );

    if (!mounted || requestId != _routeRequestGeneration) return;
    if (_selectedLocationNotifier.value?.id != destination.id ||
        !_isRouteVisibleNotifier.value) {
      _isRoutingLoadingNotifier.value = false;
      return;
    }

    _routeInfoNotifier.value = info;
    _isRoutingLoadingNotifier.value = false;

    if (fitCamera && info.points.length >= 2) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _parkingMapController.fitRouteBounds(info.points);
      });
    }
  }

  Future<void> _openGoogleMaps(ParkingLocation location) async {
    final launched = await _routingService.openExternalGoogleMaps(
      destination: location,
      origin: _userLocationNotifier.value,
    );
    if (!launched && mounted) {
      await AppToast.error(
        context,
        title: 'Gagal Membuka Google Maps',
        message: 'Aplikasi Google Maps tidak ditemukan di perangkat ini.',
      );
    }
  }

  void _openParkingDetail(ParkingLocation location) {
    ParkingDetailSheet.show(
      context,
      location: location,
      onStartNavigation: () => _handleParkingSelected(location, focusCamera: true),
      onOpenGoogleMaps: () => _openGoogleMaps(location),
    );
  }

  void _handleMarkerSelected(ParkingLocation location) {
    _handleParkingSelected(location, focusCamera: true);
  }

  void _clearSelectedLocation() {
    if (_isFocusModeActive) {
      return;
    }
    if (_selectedLocationNotifier.value != null) {
      _selectedLocationNotifier.value = null;
    }
  }

  void _cancelFocusMode() {
    _routeRequestGeneration++;
    _stopLiveLocationTracking();
    _isRouteVisibleNotifier.value = false;
    _selectedLocationNotifier.value = null;
    _routeInfoNotifier.value = null;
    _isRoutingLoadingNotifier.value = false;
    _lastRoutedOrigin = null;
  }

  void _handleUserLocationUpdated(LatLng position) {
    _userLocationNotifier.value = position;
    _isRouteVisibleNotifier.value = true;
    if (_selectedLocationNotifier.value != null) {
      _startLiveLocationTracking();
      _refreshRoute(fitCamera: false);
    }
  }

  void _clearDemoRoute() {
    _routeRequestGeneration++;
    _stopLiveLocationTracking();
    if (_isRouteVisibleNotifier.value) {
      _isRouteVisibleNotifier.value = false;
    }
    _routeInfoNotifier.value = null;
    _isRoutingLoadingNotifier.value = false;
    _lastRoutedOrigin = null;
  }

  String? _calculateCurrentDistanceText(ParkingLocation location) {
    final userPos = _userLocationNotifier.value;
    if (userPos == null ||
        !Building.isValidCoordinate(userPos.latitude, userPos.longitude) ||
        !location.hasValidCoordinates) {
      return null;
    }
    final meters = RecommendationService.calculateStraightLineDistanceMeters(
      startLatitude: userPos.latitude,
      startLongitude: userPos.longitude,
      endLatitude: location.latitude,
      endLongitude: location.longitude,
    );
    return RecommendationService.formatStraightLineDistance(meters);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isFocusModeNotifier,
      builder: (context, isFocusMode, _) {
        final showHeaderBar = !isFocusMode && _currentNavIndex != 0;

        return Scaffold(
          extendBody: !isFocusMode,
          backgroundColor: _currentNavIndex == 0
              ? AppColors.mapBg
              : AppColors.pageBackground,
          appBar: showHeaderBar
              ? PoseidonAppBar(
                  currentTabIndex: _currentNavIndex,
                )
              : null,
          body: _buildBody(isFocusMode),
          bottomNavigationBar: isFocusMode
              ? null
              : AppBottomNavBar(
                  currentIndex: _currentNavIndex,
                  onTabSelected: (index) {
                    if (_currentNavIndex == index) return;
                    setState(() {
                      _currentNavIndex = index;
                    });
                  },
                  onCenterAction: _openSearchSheet,
                ),
        );
      },
    );
  }

  Widget _buildBody(bool isFocusMode) {
    final tabs = <Widget>[
      _buildMapBody(isFocusMode),
      const ReportScreen(showScaffold: false),
      const ActivityScreen(showScaffold: false),
      ProfileScreen(
        showScaffold: false,
        onNavigateToParking: (loc) =>
            _handleParkingSelected(loc, focusCamera: true),
        onLoggedOut: () {
          if (mounted && _currentNavIndex != 0) {
            setState(() => _currentNavIndex = 0);
          }
        },
      ),
    ];

    return SeamlessTabStack(
      currentIndex: _currentNavIndex,
      backgroundColors: const [
        AppColors.mapBg,
        AppColors.pageBackground,
        AppColors.pageBackground,
        AppColors.pageBackground,
      ],
      children: tabs,
    );
  }

  Widget _buildMapBody(bool isFocusMode) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: Listenable.merge([
        ParkingStore.sharedStore,
        MockUserProfileData.sharedStore,
      ]),
      builder: (context, _) {
        final favoriteIds = MockUserProfileData.sharedStore.favoriteParkingIds;
        final visibleLocations = ParkingStore.sharedStore
            .locationsByVehicle(_selectedVehicle)
            .map(
              (loc) => loc.copyWith(
                isFavorite: favoriteIds.contains(loc.id),
              ),
            )
            .toList();

        return Stack(
          children: [
            // Full-Screen Interactive Geographic Parking Map
            Positioned.fill(
              child: InteractiveMapCanvas(
                locations: visibleLocations,
                selectedLocationListenable: _selectedLocationNotifier,
                userLocationListenable: _userLocationNotifier,
                routeVisibleListenable: _isRouteVisibleNotifier,
                routeInfoListenable: _routeInfoNotifier,
                isRoutingLoadingListenable: _isRoutingLoadingNotifier,
                controller: _parkingMapController,
                locationService: widget.locationService,
                initialBottomSheetFraction: 0.0,
                onMarkerTap: _handleMarkerSelected,
                onUserLocationUpdated: _handleUserLocationUpdated,
                onClearRoute: _clearDemoRoute,
                onMapTap: _clearSelectedLocation,
              ),
            ),

            // Top-Left Floating Notification Button (Full-Map mode only, notch-safe)
            if (!isFocusMode)
              Positioned(
                top: 16.0,
                left: 16.0,
                child: SafeArea(
                  top: true,
                  bottom: false,
                  child: const NotificationBubbleButton(size: 44.0),
                ),
              ),

            // Bottom Overlay: Dedicated "Daftar Parkir" Pill vs Floating Route Card
            ValueListenableBuilder<ParkingLocation?>(
              valueListenable: _selectedLocationNotifier,
              builder: (context, selectedLocation, _) {
                if (selectedLocation == null) {
                  return Positioned(
                    left: 16.0,
                    right: 16.0,
                    bottom: bottomInset + 104.0,
                    child: Center(
                      child: TactileScale(
                        pressedScale: 0.94,
                        onTap: _openParkingListSheet,
                        child: Container(
                          key: const Key('open_parking_list_sheet_button'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18.0,
                            vertical: 12.0,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(999.0),
                            border: Border.all(
                              color: AppColors.subtleCardBorder,
                              width: 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 18.0,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 30.0,
                                height: 30.0,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryRedSoft,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  IconsaxPlusBold.buildings_2,
                                  size: 16.0,
                                  color: AppColors.primaryRed,
                                ),
                              ),
                              const SizedBox(width: 10.0),
                              Text(
                                'Daftar Parkir',
                                style: AppTypography.button.copyWith(
                                  fontSize: 13.5,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 8.0),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 3.0,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceGrey,
                                  borderRadius: BorderRadius.circular(999.0),
                                ),
                                child: Text(
                                  '${visibleLocations.length} area',
                                  style: AppTypography.badge.copyWith(
                                    fontSize: 11.0,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6.0),
                              const Icon(
                                IconsaxPlusLinear.arrow_up_2,
                                size: 15.0,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }

                // Mode Fokus: Floating compact route card
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.16),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: AnimatedBuilder(
                      key: ValueKey('selected_${selectedLocation.id}'),
                      animation: Listenable.merge([
                        _routeInfoNotifier,
                        _isRoutingLoadingNotifier,
                      ]),
                      builder: (context, _) {
                        final routeInfo = _routeInfoNotifier.value;
                        final isLoadingRoute =
                            _isRoutingLoadingNotifier.value &&
                            routeInfo == null;
                        final distanceText = routeInfo != null
                            ? routeInfo.formattedDistance
                            : _calculateCurrentDistanceText(selectedLocation);
                        final durationText =
                            (routeInfo != null && routeInfo.isRoadRoute)
                            ? routeInfo.formattedDuration
                            : null;

                        return SelectedParkingSheet(
                          location: selectedLocation,
                          distanceText: distanceText,
                          durationText: durationText,
                          isRoadRoute: routeInfo?.isRoadRoute ?? false,
                          isLoadingRoute: isLoadingRoute,
                          onClose: _cancelFocusMode,
                          onCancelDestination: _cancelFocusMode,
                          onOpenDetail: () =>
                              _openParkingDetail(selectedLocation),
                          onOpenGoogleMaps: () =>
                              _openGoogleMaps(selectedLocation),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
