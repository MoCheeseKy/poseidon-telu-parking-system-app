import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/data/models/activity_analytics.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/data/stores/activity_store.dart';
import 'package:poseidon/ui/core/widgets/app_bottom_nav_bar.dart';
import 'package:poseidon/ui/core/widgets/loading_dialog.dart';
import 'package:poseidon/ui/core/widgets/poseidon_app_bar.dart';
import 'package:poseidon/ui/core/widgets/shimmer_skeleton.dart';
import 'package:poseidon/ui/features/activity/widgets/activity_filter_pills.dart';
import 'package:poseidon/ui/features/activity/widgets/busy_time_pattern_card.dart';
import 'package:poseidon/ui/features/activity/widgets/metric_summary_card.dart';
import 'package:poseidon/ui/features/activity/widgets/occupancy_bar_chart.dart';

class ActivityScreen extends StatefulWidget {
  final bool showScaffold;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onCenterAction;

  const ActivityScreen({
    super.key,
    this.showScaffold = true,
    this.onTabSelected,
    this.onCenterAction,
  });

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  TimeRangeFilter _timeRange = TimeRangeFilter.days7;
  VehicleType _vehicle = VehicleType.motor;

  ActivityStore get _store => ActivityStore.sharedStore;

  @override
  void initState() {
    super.initState();
    _store.loadAnalytics(vehicleType: _vehicle, timeRange: _timeRange);
  }

  Future<void> _switchFilter({
    required VehicleType vehicle,
    required TimeRangeFilter timeRange,
  }) async {
    setState(() {
      _vehicle = vehicle;
      _timeRange = timeRange;
    });

    if (_store.hasCachedAnalytics(vehicleType: vehicle, timeRange: timeRange)) {
      return;
    }

    await LoadingDialog.run(
      context,
      message: 'Memuat data analitik...',
      action: () => _store.loadAnalytics(
        vehicleType: vehicle,
        timeRange: timeRange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final analytics = _store.getAnalytics(
          vehicleType: _vehicle,
          timeRange: _timeRange,
        );
        return _buildContent(analytics);
      },
    );

    if (!widget.showScaffold) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const PoseidonAppBar(),
      body: content,
      bottomNavigationBar: widget.onTabSelected != null
          ? AppBottomNavBar(
              currentIndex: 2,
              onTabSelected: widget.onTabSelected!,
              onCenterAction: widget.onCenterAction ?? () {},
            )
          : null,
    );
  }

  Widget _buildContent(ActivityAnalytics analytics) {
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600.0),
          child: RefreshIndicator(
            color: AppColors.primaryRed,
            onRefresh: () => _store.loadAnalytics(
              vehicleType: _vehicle,
              timeRange: _timeRange,
              forceRefresh: true,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 116.0),
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
            children: [
              // Page Title
              const Text('Aktivitas', style: AppTypography.pageTitle),
              const SizedBox(height: 6.0),

              // Subtitle
              const Text(
                'Analitik penggunaan parkir kampus',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 18.0),

              // Filter Controls (Time Range & Vehicle)
              ActivityFilterPills(
                selectedTimeRange: _timeRange,
                onTimeRangeChanged: (val) {
                  if (_timeRange == val) return;
                  _switchFilter(vehicle: _vehicle, timeRange: val);
                },
                selectedVehicle: _vehicle,
                onVehicleChanged: (val) {
                  if (_vehicle == val) return;
                  _switchFilter(vehicle: val, timeRange: _timeRange);
                },
              ),
              const SizedBox(height: 18.0),

              // Analytics Content with seamless Skeleton -> Data transition
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: _store.isLoading &&
                        !_store.hasCachedAnalytics(
                          vehicleType: _vehicle,
                          timeRange: _timeRange,
                        )
                    ? const ActivityAnalyticsSkeleton(
                        key: ValueKey('activity_skeleton'),
                      )
                    : Column(
                        key: ValueKey(
                          'activity_${_vehicle.name}_${_timeRange.name}',
                        ),
                        children: [
                          // Metric 1: Rata-rata Keterisian
                          MetricSummaryCard(
                            title: 'Rata-rata Keterisian',
                            value: '${analytics.avgOccupancy}',
                            unit: analytics.avgOccupancyUnit,
                            subtitle: analytics.avgOccupancySub,
                            icon: IconsaxPlusBold.trend_up,
                          ),
                          const SizedBox(height: 12.0),

                          // Metric 2: Area Terpantau
                          MetricSummaryCard(
                            title: 'Area Terpantau',
                            value: '${analytics.monitoredAreas}',
                            unit: analytics.monitoredAreasUnit,
                            subtitle: analytics.monitoredAreasSub,
                            icon: IconsaxPlusBold.radar_2,
                          ),
                          const SizedBox(height: 12.0),

                          // Metric 3: Puncak Kepadatan
                          MetricSummaryCard(
                            title: 'Puncak Kepadatan',
                            value: analytics.peakTime,
                            subtitle: analytics.peakTimeSub,
                            icon: IconsaxPlusBold.clock,
                            iconColor: AppColors.primaryRed,
                            iconBgColor: AppColors.primaryRedSoft,
                            valueColor: AppColors.primaryRed,
                          ),
                          const SizedBox(height: 16.0),

                          // Chart: Tren Okupansi Harian
                          OccupancyBarChart(
                            title: analytics.chartTitle,
                            subtitle: analytics.chartSubtitle,
                            bars: analytics.bars,
                          ),
                          const SizedBox(height: 16.0),

                          // List: Pola Waktu Tersibuk
                          BusyTimePatternCard(
                            title: 'Pola Waktu Tersibuk',
                            subtitle: 'Berdasarkan rekap sensor harian',
                            slots: analytics.busySlots,
                          ),
                        ],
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
