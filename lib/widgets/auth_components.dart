import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class EventKampusHeader extends StatelessWidget {
  final VoidCallback? onToggleTheme;
  final bool isDark;

  const EventKampusHeader({
    super.key,
    this.onToggleTheme,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isDark ? AppColors.primaryTealDark : AppColors.primaryTeal;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final subColor =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              height: 32,
              child: IconButton(
                onPressed: onToggleTheme,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: accent,
                  size: 21,
                ),
              ),
            ),
          ),
          // Diperlebar & diperbesar agar proporsional dengan banner mahasiswa
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.35),
                      width: 1.4,
                    ),
                  ),
                  child: Icon(Icons.school_rounded, size: 44, color: accent),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.7,
                              color: textColor,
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
                        const SizedBox(height: 2),
                        Text(
                          'Temukan • Ikuti • Rasakan',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: textColor.withValues(alpha: 0.9),
                          ),
                        ),
                        Text(
                          'Event Kampus Terbaik!',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: subColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner gambar mahasiswa diperbesar & responsif mengikuti ukuran layar
class CampusStudentsBanner extends StatelessWidget {
  final String imagePath;
  final bool isDark;

  const CampusStudentsBanner({
    super.key,
    this.imagePath = 'assets/images/login_students.png',
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final bannerHeight = (screenHeight * 0.27).clamp(165.0, 265.0);

    final Widget imageWidget = Image.asset(
      imagePath,
      width: double.infinity,
      height: bannerHeight,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: bannerHeight,
          alignment: Alignment.center,
          child: Text(
            'Taruh gambarmu di: $imagePath',
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        );
      },
    );

    final Widget blendedImage = ColorFiltered(
      colorFilter: ColorFilter.mode(
        isDark ? AppColors.darkBgTop : AppColors.lightBgTop,
        isDark ? BlendMode.lighten : BlendMode.darken,
      ),
      child: imageWidget,
    );

    return ShaderMask(
      shaderCallback: (rect) {
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black,
            Colors.black,
            Colors.transparent,
          ],
          stops: [0.0, 0.84, 1.0],
        ).createShader(Rect.fromLTRB(0, 0, rect.width, rect.height));
      },
      blendMode: BlendMode.dstIn,
      child: SizedBox(
        height: bannerHeight,
        width: double.infinity,
        child: blendedImage,
      ),
    );
  }
}

class BottomWaveDecoration extends StatelessWidget {
  final bool isDark;

  const BottomWaveDecoration({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      width: double.infinity,
      child: CustomPaint(
        painter: _WavePainter(isDark: isDark),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final bool isDark;

  _WavePainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(0, h * 0.45)
      ..quadraticBezierTo(w * 0.25, h * 0.05, w * 0.52, h * 0.55)
      ..quadraticBezierTo(w * 0.78, h * 1.05, w, h * 0.35)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = isDark
            ? const Color(0xFF14B8A6).withValues(alpha: 0.24)
            : const Color(0xFF99F6E4).withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}

class AuthInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const AuthInputField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? AppColors.darkFieldBg : AppColors.lightFieldBg;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final iconColor =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final accent = isDark ? AppColors.primaryTealDark : AppColors.primaryTeal;

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(
        fontSize: 15,
        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: iconColor, fontSize: 14),
        filled: true,
        fillColor: fillColor,
        prefixIcon: Icon(prefixIcon, color: iconColor, size: 20),
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: accent, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.6),
        ),
      ),
    );
  }
}

/// Tombol sosial Google, Apple, GitHub dengan ikon vector yang bersih
class SocialAuthRow extends StatelessWidget {
  final VoidCallback onGoogleTap;
  final VoidCallback onAppleTap;
  final VoidCallback onGitHubTap;

  const SocialAuthRow({
    super.key,
    required this.onGoogleTap,
    required this.onAppleTap,
    required this.onGitHubTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final buttonWidth = ((screenWidth - 116) / 3).clamp(60.0, 82.0);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SocialButton(
          width: buttonWidth,
          onTap: onGoogleTap,
          tooltip: 'Google',
          child: const SizedBox(
            width: 24,
            height: 24,
            child: CustomPaint(painter: _GoogleGMarkPainter()),
          ),
        ),
        const SizedBox(width: 18),
        _SocialButton(
          width: buttonWidth,
          onTap: onAppleTap,
          tooltip: 'Apple',
          child: Icon(
            Icons.apple,
            size: 29,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(width: 18),
        _SocialButton(
          width: buttonWidth,
          onTap: onGitHubTap,
          tooltip: 'GitHub',
          child: SizedBox(
            width: 25,
            height: 25,
            child: CustomPaint(
              painter: _GitHubMarkPainter(
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GoogleGMarkPainter extends CustomPainter {
  const _GoogleGMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.20;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    Paint arcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Merah atas, kuning kiri, hijau bawah, biru kanan
    canvas.drawArc(rect, -2.35, 1.55, false, arcPaint(const Color(0xFFEA4335)));
    canvas.drawArc(rect, 2.35, 1.58, false, arcPaint(const Color(0xFFFBBC05)));
    canvas.drawArc(rect, 0.80, 1.55, false, arcPaint(const Color(0xFF34A853)));
    canvas.drawArc(rect, -0.75, 1.55, false, arcPaint(const Color(0xFF4285F4)));

    // Palang horizontal biru ke kanan
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.52, size.height * 0.52),
      Offset(size.width * 0.92, size.height * 0.52),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleGMarkPainter oldDelegate) => false;
}

class _GitHubMarkPainter extends CustomPainter {
  final Color color;

  const _GitHubMarkPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Kepala octocat + telinga
    canvas.drawCircle(Offset(w * 0.50, h * 0.54), w * 0.40, paint);

    final leftEar = Path()
      ..moveTo(w * 0.16, h * 0.34)
      ..lineTo(w * 0.24, h * 0.10)
      ..lineTo(w * 0.38, h * 0.24)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.84, h * 0.34)
      ..lineTo(w * 0.76, h * 0.10)
      ..lineTo(w * 0.62, h * 0.24)
      ..close();
    canvas.drawPath(leftEar, paint);
    canvas.drawPath(rightEar, paint);
  }

  @override
  bool shouldRepaint(covariant _GitHubMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _SocialButton extends StatelessWidget {
  final double width;
  final VoidCallback onTap;
  final String tooltip;
  final Widget child;

  const _SocialButton({
    required this.width,
    required this.onTap,
    required this.tooltip,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: width,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkFieldBg : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}