import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';

class DashboardPage extends StatelessWidget {
  final VoidCallback? onToggleTheme;

  const DashboardPage({super.key, this.onToggleTheme});

  String _greetingByTime() {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 11) return 'Selamat Pagi';
    if (hour >= 11 && hour < 15) return 'Selamat Siang';
    if (hour >= 15 && hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'creator':
        return 'Pembuat Event';
      case 'admin':
        return 'Administrator';
      default:
        return 'Pengguna';
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightCardBg;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final accent = isDark ? AppColors.primaryTealDark : AppColors.primaryTeal;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.school_rounded, color: accent, size: 20),
            ),
            const SizedBox(width: 10),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                ),
                children: [
                  const TextSpan(text: 'Event'),
                  TextSpan(
                    text: 'Kampus',
                    style: TextStyle(color: accent),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (onToggleTheme != null)
            IconButton(
              tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
              icon: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                color: accent,
              ),
              onPressed: onToggleTheme,
            ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            onPressed: () => authController.logout(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Obx(() {
                final displayName = authController.displayName;
                final email = authController.userEmail.value;
                final nim = authController.userNim.value;
                final role = authController.userRole.value;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1 & 2. Header sapaan pengguna + informasi nama pengguna
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryTeal,
                            isDark
                                ? AppColors.darkCardBg
                                : AppColors.primaryTealDark,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryTeal.withValues(alpha: 0.22),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor:
                                    AppColors.accentTeal.withValues(alpha: 0.22),
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${_greetingByTime()},',
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        color: AppColors.accentTeal,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _UserInfoChip(
                                icon: Icons.verified_user_rounded,
                                label: 'Peran: ${_roleLabel(role)}',
                              ),
                              if (nim.isNotEmpty)
                                _UserInfoChip(
                                  icon: Icons.badge_outlined,
                                  label: 'NIM: $nim',
                                ),
                              if (email.isNotEmpty && email != displayName)
                                _UserInfoChip(
                                  icon: Icons.mail_outline_rounded,
                                  label: email,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // 3. Menu Multimedia & Device
                    Text(
                      'Menu Utama',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Material(
                      color: surface,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        onTap: () => Get.toNamed('/multimedia-device'),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.45),
                              width: 1.4,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Icon(
                                  Icons.devices_other_rounded,
                                  color: accent,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Multimedia & Device',
                                      style: TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w800,
                                        color: textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Akses kamera, galeri foto, lokasi GPS, alamat, dan sensor accelerometer.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        height: 1.35,
                                        color: textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: accent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // 4. Ringkasan fitur kamera, galeri, dan lokasi
                    Text(
                      'Ringkasan Fitur Perangkat',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _FeatureSummaryTile(
                      icon: Icons.photo_camera_rounded,
                      title: 'Kamera',
                      description:
                          'Ambil foto langsung dengan pemeriksaan izin kamera dan preview instan.',
                      surface: surface,
                      border: border,
                      accent: accent,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onTap: () => Get.toNamed('/multimedia-device'),
                    ),
                    const SizedBox(height: 10),
                    _FeatureSummaryTile(
                      icon: Icons.photo_library_rounded,
                      title: 'Galeri',
                      description:
                          'Pilih gambar dari galeri perangkat dan tampilkan preview foto dengan mudah.',
                      surface: surface,
                      border: border,
                      accent: accent,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onTap: () => Get.toNamed('/multimedia-device'),
                    ),
                    const SizedBox(height: 10),
                    _FeatureSummaryTile(
                      icon: Icons.location_on_rounded,
                      title: 'Lokasi GPS & Alamat',
                      description:
                          'Deteksi status GPS, ambil latitude & longitude, serta konversi ke alamat.',
                      surface: surface,
                      border: border,
                      accent: accent,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onTap: () => Get.toNamed('/multimedia-device'),
                    ),
                    const SizedBox(height: 10),
                    _FeatureSummaryTile(
                      icon: Icons.sensors_rounded,
                      title: 'Sensor Accelerometer',
                      description:
                          'Pantau nilai sumbu X, Y, Z secara real-time dan deteksi guncangan perangkat.',
                      surface: surface,
                      border: border,
                      accent: accent,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onTap: () => Get.toNamed('/multimedia-device'),
                    ),
                    const SizedBox(height: 22),

                    // 6. Tombol Logout yang terhubung dengan AuthController
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => authController.logout(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: BorderSide(
                            color: AppColors.error.withValues(alpha: 0.45),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text(
                          'Keluar dari Akun',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
      // 5. Navigasi dasar
      bottomNavigationBar: NavigationBar(
        backgroundColor: surface,
        indicatorColor: accent.withValues(alpha: 0.16),
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            Get.toNamed('/multimedia-device');
          }
        },
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined, color: textSecondary),
            selectedIcon: Icon(Icons.dashboard_rounded, color: accent),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.perm_device_information_outlined,
                color: textSecondary),
            selectedIcon:
                Icon(Icons.perm_device_information_rounded, color: accent),
            label: 'Multimedia & Device',
          ),
        ],
      ),
    );
  }
}

class _UserInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _UserInfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.accentTeal),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureSummaryTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color surface;
  final Color border;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onTap;

  const _FeatureSummaryTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.surface,
    required this.border,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
