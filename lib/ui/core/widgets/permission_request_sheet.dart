import 'package:flutter/material.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/storage/local_cache_storage.dart';
import 'package:poseidon/core/theme/app_transitions.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/ui/core/widgets/vector_illustration.dart';

enum AppPermissionKind { location, camera, gallery, notifications }

/// Gojek-inspired permission rationale bottom sheet with a floating close
/// button, playful SVG vector illustration, reassuring copy, and side-by-side
/// pill CTA buttons ("Nanti aja" & "Boleh, silakan").
class PermissionRequestSheet extends StatelessWidget {
  final AppPermissionKind kind;
  final String title;
  final String description;
  final String acceptLabel;
  final String declineLabel;

  const PermissionRequestSheet({
    super.key,
    required this.kind,
    required this.title,
    required this.description,
    this.acceptLabel = 'Boleh, silakan',
    this.declineLabel = 'Nanti aja',
  });

  static String _cacheKeyFor(AppPermissionKind kind) =>
      'poseidon_perm_prompted_${kind.name}_v1';

  /// Shows the permission sheet only if the user has not already accepted it
  /// before (unless [forceShow] is true). Returns `true` if allowed.
  static Future<bool> ensureAccepted(
    BuildContext context, {
    required AppPermissionKind kind,
    bool forceShow = false,
  }) async {
    final cache = LocalCacheStorage.instance;
    if (!forceShow) {
      final stored = await cache.readJsonMap(_cacheKeyFor(kind));
      if (stored?['accepted'] == true) {
        return true;
      }
    }

    if (!context.mounted) return false;
    final accepted = await show(context, kind: kind);
    if (accepted) {
      await cache.writeJsonMap(_cacheKeyFor(kind), {'accepted': true});
    }
    return accepted;
  }

  static Future<bool> show(
    BuildContext context, {
    required AppPermissionKind kind,
    String? title,
    String? description,
    String acceptLabel = 'Boleh, silakan',
    String declineLabel = 'Nanti aja',
  }) async {
    final defaults = _defaultsFor(kind);
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => PermissionRequestSheet(
        kind: kind,
        title: title ?? defaults.title,
        description: description ?? defaults.description,
        acceptLabel: acceptLabel,
        declineLabel: declineLabel,
      ),
    );
    return result ?? false;
  }

  static ({String title, String description}) _defaultsFor(
    AppPermissionKind kind,
  ) {
    switch (kind) {
      case AppPermissionKind.location:
        return (
          title: 'Boleh kami akses lokasimu?',
          description:
              'Ini untuk menampilkan posisimu di peta dan menyiapkan rute jalan terbaik menuju area parkir. Tenang, data lokasimu tidak dibagikan ke pihak di luar Poseidon.',
        );
      case AppPermissionKind.camera:
        return (
          title: 'Boleh kami akses kameramu?',
          description:
              'Ini untuk mengambil foto bukti kendala parkir secara langsung di lapangan agar petugas bisa segera menindaklanjuti laporanmu.',
        );
      case AppPermissionKind.gallery:
        return (
          title: 'Boleh kami akses galerimu?',
          description:
              'Ini untuk melampirkan foto bukti kendala parkir yang sudah tersimpan di perangkatmu. Hanya foto yang kamu pilih yang akan diunggah.',
        );
      case AppPermissionKind.notifications:
        return (
          title: 'Boleh kami kirim notifikasi?',
          description:
              'Ini agar kamu langsung mendapat kabar saat laporan ditindaklanjuti, kantong parkir favorit penuh, atau ada pengalihan arus kampus.',
        );
    }
  }

  ({String asset, List<Color> gradient, Color accent}) get _visual {
    switch (kind) {
      case AppPermissionKind.location:
        return (
          asset: AppVectorAssets.gpsPermission,
          gradient: const [Color(0xFFFFE4E6), Color(0xFFFFF5F5)],
          accent: AppColors.primaryRed,
        );
      case AppPermissionKind.camera:
        return (
          asset: AppVectorAssets.cameraPermission,
          gradient: const [Color(0xFFFEF3C7), Color(0xFFFFFBEB)],
          accent: AppColors.statusOrange,
        );
      case AppPermissionKind.gallery:
        return (
          asset: AppVectorAssets.cameraPermission,
          gradient: const [Color(0xFFECFDF5), Color(0xFFF0FDF4)],
          accent: AppColors.statusGreen,
        );
      case AppPermissionKind.notifications:
        return (
          asset: AppVectorAssets.notificationPermission,
          gradient: const [Color(0xFFFFE4E6), Color(0xFFFFF5F5)],
          accent: AppColors.primaryRed,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final visual = _visual;

    return Center(
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560.0),
        child: SmoothEntrance(
          offsetY: 22.0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SheetFloatingCloseButton(
                buttonKey: const Key('permission_sheet_close_button'),
                onTap: () => Navigator.pop(context, false),
              ),
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28.0),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22.0, 22.0, 22.0, 24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        VectorIllustrationBanner(
                          assetPath: visual.asset,
                          gradientColors: visual.gradient,
                          accentColor: visual.accent,
                        ),
                        const SizedBox(height: 22.0),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: AppTypography.sheetTitle.copyWith(
                            fontSize: 20.5,
                          ),
                        ),
                        const SizedBox(height: 10.0),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6.0),
                          child: Text(
                            description,
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 13.5,
                              height: 1.55,
                            ),
                          ),
                        ),
                        const SizedBox(height: 26.0),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 48.0,
                                child: OutlinedButton(
                                  key: const Key('permission_decline_button'),
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primaryRed,
                                    side: const BorderSide(
                                      color: AppColors.primaryRed,
                                      width: 1.3,
                                    ),
                                    shape: const StadiumBorder(),
                                  ),
                                  child: Text(
                                    declineLabel,
                                    style: AppTypography.button.copyWith(
                                      color: AppColors.primaryRed,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12.0),
                            Expanded(
                              child: SizedBox(
                                height: 48.0,
                                child: ElevatedButton(
                                  key: const Key('permission_accept_button'),
                                  onPressed: () => Navigator.pop(context, true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryRed,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: const StadiumBorder(),
                                  ),
                                  child: Text(
                                    acceptLabel,
                                    style: AppTypography.button.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
