import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/multimedia_device_controller.dart';
import '../theme/app_theme.dart';

class AccelerometerSection extends StatelessWidget {
  const AccelerometerSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MultimediaDeviceController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightCardBg;
    final innerBg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final accent = isDark ? AppColors.primaryTealDark : AppColors.primaryTeal;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Obx(() {
        final active = controller.isSensorActive.value;
        final available = controller.isSensorAvailable.value;
        final statusMsg = controller.sensorStatusMessage.value;
        final shaking = controller.isShakeDetected.value;
        final count = controller.shakeCount.value;
        final lastTime = controller.lastShakeTime.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.sensors_rounded, color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sensor Accelerometer',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Pantau sumbu X, Y, Z & deteksi guncangan',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: controller.toggleAccelerometer,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accent,
                    side: BorderSide(color: accent),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    active ? 'Jeda' : 'Mulai',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!available)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        statusMsg,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.warning,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: _AxisCard(
                    axis: 'Sumbu X',
                    value: controller.accelX.value.toStringAsFixed(2),
                    bgColor: innerBg,
                    borderColor: border,
                    accent: accent,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _AxisCard(
                    axis: 'Sumbu Y',
                    value: controller.accelY.value.toStringAsFixed(2),
                    bgColor: innerBg,
                    borderColor: border,
                    accent: accent,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _AxisCard(
                    axis: 'Sumbu Z',
                    value: controller.accelZ.value.toStringAsFixed(2),
                    bgColor: innerBg,
                    borderColor: border,
                    accent: accent,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: shaking
                    ? accent.withValues(alpha: 0.16)
                    : innerBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: shaking ? accent : border,
                  width: shaking ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    shaking
                        ? Icons.vibration_rounded
                        : Icons.screen_rotation_alt_rounded,
                    color: shaking ? accent : textSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shaking
                              ? 'Guncangan Terdeteksi!'
                              : 'Deteksi Guncangan Siap',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: shaking ? accent : textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Total guncangan: $count${lastTime != null ? ' • Terakhir ${_formatTime(lastTime)}' : ''}',
                          style: TextStyle(
                            fontSize: 12,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (count > 0)
                    TextButton(
                      onPressed: controller.resetShakeCounter,
                      child: const Text('Reset'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Magnitudo total: ${controller.accelMagnitude.value.toStringAsFixed(2)} m/s² • Status: $statusMsg',
              style: TextStyle(
                fontSize: 11.5,
                color: textSecondary,
              ),
            ),
          ],
        );
      }),
    );
  }

  String _formatTime(DateTime time) {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    final ss = time.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }
}

class _AxisCard extends StatelessWidget {
  final String axis;
  final String value;
  final Color bgColor;
  final Color borderColor;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;

  const _AxisCard({
    required this.axis,
    required this.value,
    required this.bgColor,
    required this.borderColor,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Text(
            axis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          Text(
            'm/s²',
            style: TextStyle(
              fontSize: 10.5,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
