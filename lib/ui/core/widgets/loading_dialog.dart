import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/ui/core/widgets/vector_illustration.dart';

class LoadingDialog extends StatelessWidget {
  final String message;

  const LoadingDialog({
    super.key,
    this.message = 'Memproses permintaan...',
  });

  /// Runs [action] while displaying a smoothly animated, non-dismissible
  /// blocking loading modal with custom vector art. User interaction and back
  /// navigation are locked until [action] finishes.
  static Future<T> run<T>(
    BuildContext context, {
    required Future<T> Function() action,
    String message = 'Memproses permintaan...',
  }) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = RawDialogRoute<void>(
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => PopScope(
        canPop: false,
        child: LoadingDialog(message: message),
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );

    navigator.push(route);
    try {
      return await action();
    } finally {
      if (navigator.mounted && route.isActive) {
        navigator.removeRoute(route);
      }
    }
  }

  static Future<void> show(
    BuildContext context, {
    String message = 'Memproses permintaan...',
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Loading',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => PopScope(
        canPop: false,
        child: LoadingDialog(message: message),
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static void hide(BuildContext context) {
    final navigator = Navigator.of(context, rootNavigator: true);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 290.0),
          margin: const EdgeInsets.symmetric(horizontal: 28.0),
          padding: const EdgeInsets.fromLTRB(22.0, 20.0, 22.0, 22.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 24.0,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                height: 112.0,
                decoration: BoxDecoration(
                  color: AppColors.primaryRedSoft.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(10.0),
                child: SvgPicture.asset(
                  AppVectorAssets.loading,
                  height: 92.0,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 18.0,
                    height: 18.0,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppColors.primaryRed,
                    ),
                  ),
                  const SizedBox(width: 11.0),
                  Flexible(
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                      style: AppTypography.cardTitle.copyWith(fontSize: 13.8),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
