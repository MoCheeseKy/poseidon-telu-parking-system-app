import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_transitions.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/ui/core/widgets/vector_illustration.dart';

/// Playful Gojek-inspired bottom sheet displayed before redirecting guest users
/// to Login, featuring custom SVG vector illustration and floating close button.
class LoginPromptSheet extends StatelessWidget {
  final String title;
  final String description;
  final String primaryLabel;
  final String secondaryLabel;
  final IconData icon;
  final String vectorAsset;

  const LoginPromptSheet({
    super.key,
    required this.title,
    required this.description,
    this.primaryLabel = 'Masuk ke Akun SSO',
    this.secondaryLabel = 'Nanti Saja',
    this.icon = IconsaxPlusBold.lock,
    this.vectorAsset = AppVectorAssets.login,
  });

  /// Returns `true` if the user chose to proceed to Login, `false` otherwise.
  static Future<bool> show(
    BuildContext context, {
    String title = 'Masuk Dulu Yuk!',
    String description =
        'Kamu harus login dengan akun SSO Telkom University dulu untuk menggunakan fitur ini.',
    String primaryLabel = 'Masuk ke Akun SSO',
    String secondaryLabel = 'Nanti Saja',
    IconData icon = IconsaxPlusBold.lock,
    String vectorAsset = AppVectorAssets.login,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => LoginPromptSheet(
        title: title,
        description: description,
        primaryLabel: primaryLabel,
        secondaryLabel: secondaryLabel,
        icon: icon,
        vectorAsset: vectorAsset,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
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
                          assetPath: vectorAsset,
                          gradientColors: const [
                            Color(0xFFFFE4E6),
                            Color(0xFFFFF5F5),
                          ],
                          accentColor: AppColors.primaryRed,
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
                        const SizedBox(height: 24.0),
                        SizedBox(
                          width: double.infinity,
                          height: 48.0,
                          child: ElevatedButton.icon(
                            key: const Key('login_prompt_proceed_button'),
                            onPressed: () => Navigator.pop(context, true),
                            icon: const Icon(
                              IconsaxPlusBold.login,
                              size: 18.0,
                              color: Colors.white,
                            ),
                            label: Text(
                              primaryLabel,
                              style: AppTypography.button.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryRed,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10.0),
                        SizedBox(
                          width: double.infinity,
                          height: 46.0,
                          child: OutlinedButton(
                            key: const Key('login_prompt_cancel_button'),
                            onPressed: () => Navigator.pop(context, false),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primaryRed,
                              side: const BorderSide(
                                color: AppColors.primaryRed,
                                width: 1.2,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              secondaryLabel,
                              style: AppTypography.button.copyWith(
                                color: AppColors.primaryRed,
                              ),
                            ),
                          ),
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

/// Reusable smooth confirmation bottom sheet with vector illustration
/// (replaces harsh stock AlertDialogs).
class ActionConfirmSheet extends StatelessWidget {
  final String title;
  final String description;
  final String confirmLabel;
  final String cancelLabel;
  final IconData icon;
  final bool isDestructive;
  final String vectorAsset;

  const ActionConfirmSheet({
    super.key,
    required this.title,
    required this.description,
    required this.confirmLabel,
    this.cancelLabel = 'Batal',
    required this.icon,
    this.isDestructive = true,
    this.vectorAsset = AppVectorAssets.warning,
  });

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String description,
    required String confirmLabel,
    String cancelLabel = 'Batal',
    required IconData icon,
    bool isDestructive = true,
    String vectorAsset = AppVectorAssets.warning,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => ActionConfirmSheet(
        title: title,
        description: description,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        icon: icon,
        isDestructive: isDestructive,
        vectorAsset: vectorAsset,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final accent = isDestructive ? AppColors.primaryRed : AppColors.textPrimary;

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
                          assetPath: vectorAsset,
                          gradientColors: isDestructive
                              ? const [Color(0xFFFEF3C7), Color(0xFFFFFBEB)]
                              : const [Color(0xFFFFE4E6), Color(0xFFFFF5F5)],
                          accentColor: isDestructive
                              ? AppColors.statusOrange
                              : AppColors.primaryRed,
                        ),
                        const SizedBox(height: 20.0),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: AppTypography.sheetTitle.copyWith(
                            fontSize: 20.0,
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
                        const SizedBox(height: 24.0),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 48.0,
                                child: OutlinedButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: accent,
                                    side: BorderSide(color: accent, width: 1.3),
                                    shape: const StadiumBorder(),
                                  ),
                                  child: Text(
                                    cancelLabel,
                                    style: AppTypography.button.copyWith(
                                      color: accent,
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
                                  key: const Key('confirm_action_sheet_button'),
                                  onPressed: () => Navigator.pop(context, true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: accent,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: const StadiumBorder(),
                                  ),
                                  child: Text(
                                    confirmLabel,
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
