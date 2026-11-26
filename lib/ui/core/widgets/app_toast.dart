import 'package:flutter/material.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_transitions.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/ui/core/widgets/vector_illustration.dart';

enum AppToastType { success, error, warning, info }

/// Playful, Gojek-inspired feedback bottom sheet with custom vector art,
/// floating circular close button, optional action CTA, and optional
/// auto-close countdown (used for login/logout redirect flows).
class AppToast {
  AppToast._();

  static NavigatorState? _activeNavigator;
  static bool _isSheetOpen = false;

  static void dismiss() {
    if (_isSheetOpen &&
        _activeNavigator != null &&
        _activeNavigator!.mounted &&
        _activeNavigator!.canPop()) {
      _activeNavigator!.pop();
    }
    _isSheetOpen = false;
    _activeNavigator = null;
  }

  static String _resolveVectorAsset(
    AppToastType type,
    String title,
    String? message,
    String? explicitAsset,
  ) {
    if (explicitAsset != null) return explicitAsset;
    final combined = '${title.toLowerCase()} ${(message ?? '').toLowerCase()}';
    if (type == AppToastType.error &&
        (combined.contains('koneksi') ||
            combined.contains('internet') ||
            combined.contains('jaringan') ||
            combined.contains('server') ||
            combined.contains('offline'))) {
      return AppVectorAssets.internetLost;
    }
    switch (type) {
      case AppToastType.success:
        return AppVectorAssets.success;
      case AppToastType.error:
        return AppVectorAssets.failed;
      case AppToastType.warning:
        return AppVectorAssets.warning;
      case AppToastType.info:
        return AppVectorAssets.success;
    }
  }

  static Future<void> show(
    BuildContext context, {
    required String title,
    String? message,
    AppToastType type = AppToastType.info,
    Duration? autoCloseDuration,
    String? primaryLabel,
    String? actionLabel,
    VoidCallback? onAction,
    String? vectorAsset,
  }) async {
    if (!context.mounted) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    _activeNavigator = navigator;
    _isSheetOpen = true;

    final assetPath = _resolveVectorAsset(type, title, message, vectorAsset);
    bool triggeredAction = false;

    try {
      await showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.45),
        builder: (sheetContext) => _FeedbackBottomSheet(
          title: title,
          message: message,
          type: type,
          vectorAsset: assetPath,
          autoCloseDuration: autoCloseDuration,
          primaryLabel: primaryLabel,
          actionLabel: actionLabel,
          onActionPressed: onAction != null
              ? () {
                  triggeredAction = true;
                  Navigator.of(sheetContext).pop();
                }
              : null,
        ),
      );
    } finally {
      if (_activeNavigator == navigator) {
        _isSheetOpen = false;
        _activeNavigator = null;
      }
    }

    if (triggeredAction) {
      onAction?.call();
    }
  }

  static Future<void> success(
    BuildContext context, {
    required String title,
    String? message,
    Duration? autoCloseDuration,
    String? primaryLabel,
    String? vectorAsset,
  }) => show(
    context,
    title: title,
    message: message,
    type: AppToastType.success,
    autoCloseDuration: autoCloseDuration,
    primaryLabel: primaryLabel,
    vectorAsset: vectorAsset,
  );

  static Future<void> error(
    BuildContext context, {
    required String title,
    String? message,
    Duration? autoCloseDuration,
    String? primaryLabel,
    String? actionLabel,
    VoidCallback? onAction,
    String? vectorAsset,
  }) => show(
    context,
    title: title,
    message: message,
    type: AppToastType.error,
    autoCloseDuration: autoCloseDuration,
    primaryLabel: primaryLabel,
    actionLabel: actionLabel,
    onAction: onAction,
    vectorAsset: vectorAsset,
  );

  static Future<void> warning(
    BuildContext context, {
    required String title,
    String? message,
    Duration? autoCloseDuration,
    String? primaryLabel,
    String? actionLabel,
    VoidCallback? onAction,
    String? vectorAsset,
  }) => show(
    context,
    title: title,
    message: message,
    type: AppToastType.warning,
    autoCloseDuration: autoCloseDuration,
    primaryLabel: primaryLabel,
    actionLabel: actionLabel,
    onAction: onAction,
    vectorAsset: vectorAsset,
  );

  static Future<void> info(
    BuildContext context, {
    required String title,
    String? message,
    Duration? autoCloseDuration,
    String? primaryLabel,
    String? actionLabel,
    VoidCallback? onAction,
    String? vectorAsset,
  }) => show(
    context,
    title: title,
    message: message,
    type: AppToastType.info,
    autoCloseDuration: autoCloseDuration,
    primaryLabel: primaryLabel,
    actionLabel: actionLabel,
    onAction: onAction,
    vectorAsset: vectorAsset,
  );

  static Future<void> offline(
    BuildContext context, {
    String title = 'Koneksi Terputus',
    String? message =
        'Tidak dapat terhubung ke server. Periksa koneksi internetmu lalu coba lagi.',
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    title: title,
    message: message,
    type: AppToastType.error,
    actionLabel: actionLabel,
    onAction: onAction,
    vectorAsset: AppVectorAssets.internetLost,
  );
}

class _FeedbackBottomSheet extends StatefulWidget {
  final String title;
  final String? message;
  final AppToastType type;
  final String vectorAsset;
  final Duration? autoCloseDuration;
  final String? primaryLabel;
  final String? actionLabel;
  final VoidCallback? onActionPressed;

  const _FeedbackBottomSheet({
    required this.title,
    this.message,
    required this.type,
    required this.vectorAsset,
    this.autoCloseDuration,
    this.primaryLabel,
    this.actionLabel,
    this.onActionPressed,
  });

  @override
  State<_FeedbackBottomSheet> createState() => _FeedbackBottomSheetState();
}

class _FeedbackBottomSheetState extends State<_FeedbackBottomSheet>
    with SingleTickerProviderStateMixin {
  AnimationController? _countdownController;
  bool _hasPopped = false;

  @override
  void initState() {
    super.initState();
    final duration = widget.autoCloseDuration;
    if (duration != null && duration > Duration.zero) {
      _countdownController = AnimationController(
        vsync: this,
        duration: duration,
      )
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _safePop();
          }
        })
        ..forward();
    }
  }

  void _safePop() {
    if (_hasPopped || !mounted) return;
    _hasPopped = true;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _countdownController?.dispose();
    super.dispose();
  }

  ({List<Color> gradient, Color accent, Color ctaColor}) get _palette {
    switch (widget.type) {
      case AppToastType.success:
        return (
          gradient: const [Color(0xFFECFDF5), Color(0xFFF0FDF4)],
          accent: AppColors.statusGreen,
          ctaColor: AppColors.primaryRed,
        );
      case AppToastType.error:
        return (
          gradient: const [Color(0xFFFFE4E6), Color(0xFFFFF1F2)],
          accent: AppColors.statusRed,
          ctaColor: AppColors.primaryRed,
        );
      case AppToastType.warning:
        return (
          gradient: const [Color(0xFFFEF3C7), Color(0xFFFFFBEB)],
          accent: AppColors.statusOrange,
          ctaColor: AppColors.primaryRed,
        );
      case AppToastType.info:
        return (
          gradient: const [Color(0xFFFFE4E6), Color(0xFFFFF5F5)],
          accent: AppColors.primaryRed,
          ctaColor: AppColors.primaryRed,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette;
    final hasAction =
        widget.actionLabel != null && widget.onActionPressed != null;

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
                buttonKey: const Key('feedback_sheet_close_button'),
                onTap: _safePop,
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
                          assetPath: widget.vectorAsset,
                          gradientColors: palette.gradient,
                          accentColor: palette.accent,
                        ),
                        const SizedBox(height: 20.0),
                        Text(
                          widget.title,
                          textAlign: TextAlign.center,
                          style: AppTypography.sheetTitle.copyWith(
                            fontSize: 20.0,
                          ),
                        ),
                        if (widget.message != null &&
                            widget.message!.isNotEmpty) ...[
                          const SizedBox(height: 8.0),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6.0,
                            ),
                            child: Text(
                              widget.message!,
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 13.5,
                                height: 1.55,
                              ),
                            ),
                          ),
                        ],
                        if (_countdownController != null) ...[
                          const SizedBox(height: 18.0),
                          AnimatedBuilder(
                            animation: _countdownController!,
                            builder: (context, _) {
                              final totalMs =
                                  widget.autoCloseDuration!.inMilliseconds;
                              final remainingSec =
                                  (((1.0 - _countdownController!.value) *
                                              totalMs) /
                                          1000.0)
                                      .ceil()
                                      .clamp(1, 99);
                              return Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999.0),
                                    child: Container(
                                      height: 5.0,
                                      width: double.infinity,
                                      color: AppColors.cardSurface,
                                      child: FractionallySizedBox(
                                        alignment: Alignment.centerLeft,
                                        widthFactor:
                                            (1.0 - _countdownController!.value)
                                                .clamp(0.0, 1.0),
                                        child: Container(
                                          color: palette.accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8.0),
                                  Text(
                                    'Otomatis beralih dalam $remainingSec detik...',
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                        const SizedBox(height: 22.0),
                        if (hasAction)
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 48.0,
                                  child: OutlinedButton(
                                    key: const Key(
                                      'feedback_sheet_primary_button',
                                    ),
                                    onPressed: _safePop,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.primaryRed,
                                      side: const BorderSide(
                                        color: AppColors.primaryRed,
                                        width: 1.3,
                                      ),
                                      shape: const StadiumBorder(),
                                    ),
                                    child: Text(
                                      widget.primaryLabel ?? 'Tutup',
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
                                    key: const Key(
                                      'feedback_sheet_action_button',
                                    ),
                                    onPressed: widget.onActionPressed,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: palette.ctaColor,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: const StadiumBorder(),
                                    ),
                                    child: Text(
                                      widget.actionLabel!,
                                      style: AppTypography.button.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          SizedBox(
                            width: double.infinity,
                            height: 48.0,
                            child: ElevatedButton(
                              key: const Key('feedback_sheet_primary_button'),
                              onPressed: _safePop,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: palette.ctaColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                widget.primaryLabel ?? 'Mengerti',
                                style: AppTypography.button.copyWith(
                                  color: Colors.white,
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
