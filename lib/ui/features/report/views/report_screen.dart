import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_transitions.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/data/mock/mock_user_profile_data.dart';
import 'package:poseidon/data/models/report_item.dart';
import 'package:poseidon/data/stores/report_store.dart';
import 'package:poseidon/ui/core/widgets/app_bottom_nav_bar.dart';
import 'package:poseidon/ui/core/widgets/login_prompt_sheet.dart';
import 'package:poseidon/ui/core/widgets/poseidon_app_bar.dart';
import 'package:poseidon/ui/core/widgets/shimmer_skeleton.dart';
import 'package:poseidon/ui/features/auth/views/login_screen.dart';
import 'package:poseidon/ui/features/report/views/create_report_screen.dart';
import 'package:poseidon/ui/features/report/widgets/report_card_item.dart';
import 'package:poseidon/ui/features/report/widgets/report_detail_sheet.dart';

class ReportScreen extends StatefulWidget {
  final bool showScaffold;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onCenterAction;

  const ReportScreen({
    super.key,
    this.showScaffold = true,
    this.onTabSelected,
    this.onCenterAction,
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  ReportStore get _reportStore => ReportStore.sharedStore;

  @override
  void initState() {
    super.initState();
    _reportStore.loadReports();
  }

  Future<void> _openCreateReport() async {
    if (!MockUserProfileData.sharedStore.isLoggedIn) {
      final shouldLogin = await LoginPromptSheet.show(
        context,
        title: 'Masuk Dulu Yuk!',
        description:
            'Kamu harus login dengan akun SSO Telkom University dulu kalau mau membuat laporan kendala parkir dan memantau tindak lanjutnya.',
        primaryLabel: 'Masuk ke Akun SSO',
        secondaryLabel: 'Nanti Saja',
        icon: IconsaxPlusBold.flag,
      );
      if (!mounted || !shouldLogin) return;

      await Navigator.push(context, LoginScreen.route());
      if (!mounted || !MockUserProfileData.sharedStore.isLoggedIn) return;
    }

    if (!mounted) return;
    await Navigator.push(
      context,
      CreateReportScreen.route(
        onReportCreated: (newReport) {
          if (!_reportStore.reports.any((r) => r.id == newReport.id)) {
            _reportStore.addLocalReport(newReport);
          }
        },
      ),
    );
  }

  void _openReportDetail(ReportItem report) {
    ReportDetailSheet.show(
      context,
      report: report,
      onCancelReport: () => _reportStore.cancelReport(report.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = ListenableBuilder(
      listenable: _reportStore,
      builder: (context, _) => _buildContent(_reportStore.reports),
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
              currentIndex: 1,
              onTabSelected: widget.onTabSelected!,
              onCenterAction: widget.onCenterAction ?? () {},
            )
          : null,
    );
  }

  Widget _buildContent(List<ReportItem> reports) {
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600.0),
          child: RefreshIndicator(
            color: AppColors.primaryRed,
            onRefresh: () => _reportStore.loadReports(forceRefresh: true),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 116.0),
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
            children: [
              // Page Title
              const Text('Lapor', style: AppTypography.pageTitle),
              const SizedBox(height: 6.0),

              // Page Subtitle
              const Text(
                'Laporkan anomali yang anda temukan di sekitar area parkir untuk kami tindak lanjuti.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 20.0),

              // "+ Buat Laporan" Button
              SizedBox(
                width: double.infinity,
                height: 50.0,
                child: ElevatedButton.icon(
                  onPressed: _openCreateReport,
                  icon: const Icon(
                    IconsaxPlusLinear.add,
                    size: 19.0,
                    color: Colors.white,
                  ),
                  label: Text(
                    'Buat Laporan',
                    style: AppTypography.button.copyWith(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryRed,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.0),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 26.0),

              // Section Header: Riwayat Laporan & Count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(
                    child: Text(
                      'Riwayat Laporan',
                      style: AppTypography.sectionTitle,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10.0,
                      vertical: 4.0,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: AppColors.subtleCardBorder),
                    ),
                    child: Text(
                      '${reports.length} laporan',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14.0),

              // Report Items List (Seamless skeleton -> cards transition)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: _reportStore.isLoading && reports.isEmpty
                    ? const ReportListSkeleton(
                        key: ValueKey('report_list_skeleton'),
                        itemCount: 3,
                      )
                    : reports.isEmpty
                    ? Container(
                        key: const ValueKey('report_empty_state'),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24.0,
                          vertical: 36.0,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18.0),
                          border: Border.all(color: AppColors.subtleCardBorder),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              IconsaxPlusBold.flag,
                              size: 36.0,
                              color: AppColors.textMuted,
                            ),
                            SizedBox(height: 10.0),
                            Text(
                              'Belum ada riwayat laporan.',
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ),
                      )
                    : Column(
                        key: ValueKey('report_list_${reports.length}'),
                        children: [
                          for (int i = 0; i < reports.length; i++) ...[
                            if (i > 0) const SizedBox(height: 12.0),
                            SmoothEntrance(
                              delay: Duration(milliseconds: 35 * i.clamp(0, 5)),
                              offsetY: 10.0,
                              child: ReportCardItem(
                                report: reports[i],
                                onTap: () => _openReportDetail(reports[i]),
                              ),
                            ),
                          ],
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
