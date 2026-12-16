import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_components.dart';

class RegisterPage extends StatefulWidget {
  final VoidCallback? onToggleTheme;

  const RegisterPage({super.key, this.onToggleTheme});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nimController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final AuthController authController = Get.find<AuthController>();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _wantsOrganizerAccess = false;

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showSocialInfo(String provider) {
    Get.snackbar(
      provider,
      'Daftar via $provider belum diaktifkan; silakan daftar menggunakan form di atas.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCardBg : AppColors.lightCardBg;
    final accent = isDark ? AppColors.primaryTealDark : AppColors.primaryTeal;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                EventKampusHeader(
                  isDark: isDark,
                  onToggleTheme: widget.onToggleTheme,
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    22,
                                    24,
                                    12,
                                  ),
                                  child: Form(
                                    key: _formKey,
                                    child: Column(
                                      children: [
                                        Text(
                                          'Buat Akun Baru',
                                          style: TextStyle(
                                            fontSize: 25,
                                            fontWeight: FontWeight.w800,
                                            color: textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Daftar untuk mendaftar event & tiket kampusmu',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                        AuthInputField(
                                          controller: _nameController,
                                          hintText: 'Nama Lengkap',
                                          prefixIcon: Icons.person_outline_rounded,
                                          validator: (v) =>
                                              (v == null || v.trim().isEmpty)
                                                  ? 'Nama lengkap wajib diisi'
                                                  : null,
                                        ),
                                        const SizedBox(height: 11),
                                        AuthInputField(
                                          controller: _nimController,
                                          hintText: 'NIM (Nomor Induk Mahasiswa)',
                                          prefixIcon: Icons.badge_outlined,
                                          keyboardType: TextInputType.number,
                                          validator: (v) =>
                                              (v == null || v.trim().isEmpty)
                                                  ? 'NIM wajib diisi'
                                                  : null,
                                        ),
                                        const SizedBox(height: 11),
                                        AuthInputField(
                                          controller: _emailController,
                                          hintText: 'Email (contoh: eve.holt@reqres.in)',
                                          prefixIcon: Icons.mail_outline_rounded,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          validator: (v) =>
                                              (v == null || !v.contains('@'))
                                                  ? 'Email tidak valid'
                                                  : null,
                                        ),
                                        const SizedBox(height: 11),
                                        AuthInputField(
                                          controller: _passwordController,
                                          hintText: 'Password',
                                          prefixIcon: Icons.lock_outline_rounded,
                                          obscureText: _obscurePassword,
                                          suffixIcon: IconButton(
                                            onPressed: () => setState(
                                              () => _obscurePassword =
                                                  !_obscurePassword,
                                            ),
                                            icon: Icon(
                                              _obscurePassword
                                                  ? Icons.visibility_off_outlined
                                                  : Icons.visibility_outlined,
                                              color: textSecondary,
                                              size: 20,
                                            ),
                                          ),
                                          validator: (v) =>
                                              (v == null || v.length < 6)
                                                  ? 'Minimal 6 karakter'
                                                  : null,
                                        ),
                                        const SizedBox(height: 11),
                                        AuthInputField(
                                          controller: _confirmPasswordController,
                                          hintText: 'Konfirmasi Password',
                                          prefixIcon: Icons.lock_reset_rounded,
                                          obscureText: _obscureConfirm,
                                          suffixIcon: IconButton(
                                            onPressed: () => setState(
                                              () => _obscureConfirm =
                                                  !_obscureConfirm,
                                            ),
                                            icon: Icon(
                                              _obscureConfirm
                                                  ? Icons.visibility_off_outlined
                                                  : Icons.visibility_outlined,
                                              color: textSecondary,
                                              size: 20,
                                            ),
                                          ),
                                          validator: (v) =>
                                              (v != _passwordController.text)
                                                  ? 'Konfirmasi password tidak sama'
                                                  : null,
                                        ),
                                        const SizedBox(height: 8),
                                        CheckboxListTile(
                                          value: _wantsOrganizerAccess,
                                          activeColor: accent,
                                          contentPadding: EdgeInsets.zero,
                                          controlAffinity:
                                              ListTileControlAffinity.leading,
                                          title: Text(
                                            'Saya juga berencana mengajukan akses Pembuat Event',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: textSecondary,
                                            ),
                                          ),
                                          onChanged: (val) {
                                            setState(
                                              () => _wantsOrganizerAccess =
                                                  val ?? false,
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 10),
                                        Obx(
                                          () => SizedBox(
                                            width: double.infinity,
                                            height: 50,
                                            child: ElevatedButton(
                                              onPressed: authController
                                                      .isLoading.value
                                                  ? null
                                                  : () {
                                                      if (_formKey.currentState!
                                                          .validate()) {
                                                        authController.register(
                                                          name: _nameController
                                                              .text,
                                                          nim: _nimController
                                                              .text,
                                                          email:
                                                              _emailController
                                                                  .text,
                                                          password:
                                                              _passwordController
                                                                  .text,
                                                          wantsCreatorRole:
                                                              _wantsOrganizerAccess,
                                                        );
                                                      }
                                                    },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: accent,
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(28),
                                                ),
                                              ),
                                              child: authController
                                                      .isLoading.value
                                                  ? const SizedBox(
                                                      width: 22,
                                                      height: 22,
                                                      child:
                                                          CircularProgressIndicator(
                                                        strokeWidth: 2.4,
                                                        color: Colors.white,
                                                      ),
                                                    )
                                                  : const Text(
                                                      'Daftar Akun',
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Sudah punya akun? ',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: textSecondary,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => Get.back(),
                                          child: Text(
                                            'Masuk di sini',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: accent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    SocialAuthRow(
                                      onGoogleTap: () =>
                                          _showSocialInfo('Google'),
                                      onAppleTap: () => _showSocialInfo('Apple'),
                                      onGitHubTap: () =>
                                          _showSocialInfo('GitHub'),
                                    ),
                                    const SizedBox(height: 8),
                                    BottomWaveDecoration(isDark: isDark),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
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