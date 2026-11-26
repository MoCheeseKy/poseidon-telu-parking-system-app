import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/data/mock/mock_user_profile_data.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/ui/core/widgets/app_toast.dart';
import 'package:poseidon/ui/core/widgets/loading_dialog.dart';
import 'package:poseidon/ui/core/widgets/login_prompt_sheet.dart';
import 'package:poseidon/ui/core/widgets/poseidon_app_bar.dart';
import 'package:poseidon/ui/features/auth/views/login_screen.dart';
import 'package:poseidon/ui/features/profile/views/about_us_screen.dart';
import 'package:poseidon/ui/features/profile/views/edit_profile_screen.dart';
import 'package:poseidon/ui/features/profile/views/favorite_parking_screen.dart';
import 'package:poseidon/ui/features/profile/views/help_center_screen.dart';
import 'package:poseidon/ui/features/profile/views/notification_settings_screen.dart';
import 'package:poseidon/ui/features/profile/views/registered_vehicles_screen.dart';

class ProfileScreen extends StatelessWidget {
  final bool showScaffold;
  final UserProfileStore? profileStore;
  final ValueChanged<ParkingLocation>? onNavigateToParking;
  final VoidCallback? onLoggedOut;

  const ProfileScreen({
    super.key,
    this.showScaffold = true,
    this.profileStore,
    this.onNavigateToParking,
    this.onLoggedOut,
  });

  UserProfileStore get _profileStore =>
      profileStore ?? MockUserProfileData.sharedStore;

  @override
  Widget build(BuildContext context) {
    final content = _buildContent(context);
    if (!showScaffold) return content;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const PoseidonAppBar(),
      body: content,
    );
  }

  Widget _buildContent(BuildContext context) {
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600.0),
          child: ListenableBuilder(
            listenable: _profileStore,
            builder: (context, _) {
              final profile = _profileStore.profile;

              return ListView(
                padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 116.0),
                physics: const BouncingScrollPhysics(),
                children: [
                  // Profile Card (Animated transition between Logged-in & Guest)
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.97, end: 1.0).animate(
                          animation,
                        ),
                        child: child,
                      ),
                    ),
                    child: _profileStore.isLoggedIn
                        ? Container(
                            key: const Key('logged_in_profile_card'),
                            padding: const EdgeInsets.all(18.0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18.0),
                              border: Border.all(
                                color: AppColors.subtleCardBorder,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.02),
                                  blurRadius: 8.0,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 54.0,
                                  height: 54.0,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryRedSoft,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      IconsaxPlusBold.profile_circle,
                                      color: AppColors.primaryRed,
                                      size: 30.0,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14.0),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        profile.fullName,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.sectionTitle,
                                      ),
                                      const SizedBox(height: 3.0),
                                      Text(
                                        profile.email,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.caption,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Container(
                            key: const Key('guest_profile_card'),
                            padding: const EdgeInsets.all(18.0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18.0),
                              border: Border.all(
                                color: AppColors.subtleCardBorder,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.02),
                                  blurRadius: 8.0,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 25.0,
                                      backgroundColor: AppColors.cardSurface,
                                      child: Icon(
                                        IconsaxPlusBold.profile_circle,
                                        color: AppColors.textSecondary,
                                        size: 28.0,
                                      ),
                                    ),
                                    SizedBox(width: 14.0),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Belum Masuk Akun',
                                            style: AppTypography.sectionTitle,
                                          ),
                                          SizedBox(height: 3.0),
                                          Text(
                                            'Masuk dengan akun SSO Telkom University',
                                            style: AppTypography.caption,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16.0),
                                SizedBox(
                                  width: double.infinity,
                                  height: 46.0,
                                  child: ElevatedButton.icon(
                                    key: const Key('profile_login_button'),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        LoginScreen.route(store: _profileStore),
                                      );
                                    },
                                    icon: const Icon(
                                      IconsaxPlusBold.login,
                                      size: 18.0,
                                      color: Colors.white,
                                    ),
                                    label: Text(
                                      'Masuk ke Akun',
                                      style: AppTypography.button.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryRed,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          14.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: 24.0),

                  // Section 1: AKUN & PARKIR
                  const Text('AKUN & PARKIR', style: AppTypography.overline),
                  const SizedBox(height: 10.0),

                  _buildGroupedMenuCard([
                    _ProfileMenuItem(
                      icon: IconsaxPlusBold.profile_circle,
                      title: 'Edit Profil',
                      onTap: () {
                        Navigator.push(
                          context,
                          EditProfileScreen.route(store: _profileStore),
                        );
                      },
                    ),
                    _ProfileMenuItem(
                      icon: IconsaxPlusBold.car,
                      title: 'Kendaraan Terdaftar',
                      onTap: () {
                        Navigator.push(
                          context,
                          RegisteredVehiclesScreen.route(store: _profileStore),
                        );
                      },
                    ),
                    _ProfileMenuItem(
                      icon: IconsaxPlusBold.bookmark,
                      title: 'Lokasi Parkir Favorit',
                      onTap: () {
                        Navigator.push(
                          context,
                          FavoriteParkingScreen.route(
                            store: _profileStore,
                            onNavigateToMap: onNavigateToParking,
                          ),
                        );
                      },
                    ),
                  ]),
                  const SizedBox(height: 24.0),

                  // Section 2: PENGATURAN & INFORMASI
                  const Text(
                    'PENGATURAN & INFORMASI',
                    style: AppTypography.overline,
                  ),
                  const SizedBox(height: 10.0),

                  _buildGroupedMenuCard([
                    _ProfileMenuItem(
                      icon: IconsaxPlusBold.notification_bing,
                      title: 'Pengaturan Notifikasi',
                      onTap: () {
                        Navigator.push(
                          context,
                          NotificationSettingsScreen.route(
                            store: _profileStore,
                          ),
                        );
                      },
                    ),
                    _ProfileMenuItem(
                      icon: IconsaxPlusBold.message_question,
                      title: 'Pusat Bantuan',
                      onTap: () {
                        Navigator.push(context, HelpCenterScreen.route());
                      },
                    ),
                    _ProfileMenuItem(
                      icon: IconsaxPlusBold.info_circle,
                      title: 'Tentang Kami',
                      onTap: () {
                        Navigator.push(context, AboutUsScreen.route());
                      },
                    ),
                  ]),
                  // Logout Action Button (Only shown when logged in)
                  if (_profileStore.isLoggedIn) ...[
                    const SizedBox(height: 24.0),
                    SizedBox(
                      width: double.infinity,
                      height: 48.0,
                      child: OutlinedButton.icon(
                        key: const Key('profile_logout_button'),
                        onPressed: () => _showLogoutDialog(context),
                        icon: const Icon(
                          IconsaxPlusBold.logout,
                          size: 18.0,
                          color: AppColors.primaryRed,
                        ),
                        label: Text(
                          'Keluar dari Akun',
                          style: AppTypography.button.copyWith(
                            color: AppColors.primaryRed,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFFED7D7)),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.0),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    final confirmed = await ActionConfirmSheet.show(
      context,
      title: 'Keluar dari Akun?',
      description:
          'Kamu akan keluar dari akun SSO Telkom University. Kamu tetap bisa melihat peta parkir, namun perlu login kembali untuk mengirim laporan.',
      confirmLabel: 'Ya, Keluar',
      cancelLabel: 'Batal',
      icon: IconsaxPlusBold.logout,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    await LoadingDialog.run(
      context,
      message: 'Mengeluarkan akun...',
      action: () => _profileStore.logout(),
    );
    if (!context.mounted) return;
    await AppToast.success(
      context,
      title: 'Berhasil Keluar',
      message: 'Kamu telah keluar dari akun SSO Telkom University.',
      autoCloseDuration: const Duration(seconds: 3),
      primaryLabel: 'Kembali ke Beranda',
    );
    if (!context.mounted) return;
    onLoggedOut?.call();
  }

  Widget _buildGroupedMenuCard(List<_ProfileMenuItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.0),
        border: Border.all(color: AppColors.subtleCardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8.0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1.0,
                thickness: 1.0,
                color: Color(0xFFF3F4F6),
                indent: 18.0,
                endIndent: 18.0,
              ),
            _buildMenuRow(items[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildMenuRow(_ProfileMenuItem item) {
    return InkWell(
      borderRadius: BorderRadius.circular(18.0),
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 15.0),
        child: Row(
          children: [
            Container(
              width: 36.0,
              height: 36.0,
              decoration: BoxDecoration(
                color: AppColors.surfaceGrey,
                borderRadius: BorderRadius.circular(10.0),
              ),
              alignment: Alignment.center,
              child: Icon(
                item.icon,
                size: 19.0,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 14.0),
            Expanded(
              child: Text(
                item.title,
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const Icon(
              IconsaxPlusLinear.arrow_right_3,
              size: 16.0,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });
}
