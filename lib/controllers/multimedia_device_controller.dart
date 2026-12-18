import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../theme/app_theme.dart';

/// Controller GetX untuk fitur Multimedia & Device:
/// - Kamera & Galeri (image_picker + permission_handler)
/// - Lokasi GPS & Alamat (geolocator + geocoding)
/// - Sensor Accelerometer & deteksi guncangan (sensors_plus)
class MultimediaDeviceController extends GetxController {
  final ImagePicker _picker = ImagePicker();

  // --- State Foto (Kamera & Galeri) ---
  final Rx<File?> selectedImageFile = Rx<File?>(null);
  final RxString selectedImageWebPath = ''.obs;
  final RxString imageSourceLabel = ''.obs;
  final RxBool isPickingImage = false.obs;
  final RxString imageStatusMessage = ''.obs;
  final RxString imageErrorMessage = ''.obs;
  final RxBool isCameraPermissionPermanentlyDenied = false.obs;

  bool get hasSelectedImage =>
      selectedImageFile.value != null || selectedImageWebPath.value.isNotEmpty;

  // --- State Lokasi (Geolocator & Geocoding) ---
  final RxBool isFetchingLocation = false.obs;
  final RxnDouble latitude = RxnDouble();
  final RxnDouble longitude = RxnDouble();
  final RxnDouble accuracyMeters = RxnDouble();
  final RxString formattedAddress = ''.obs;
  final RxString locationStatusMessage = ''.obs;
  final RxString locationErrorMessage = ''.obs;
  final RxBool isGpsDisabled = false.obs;
  final RxBool isLocationPermissionPermanentlyDenied = false.obs;

  bool get hasCoordinates => latitude.value != null && longitude.value != null;

  // --- State Sensor Accelerometer ---
  static const double _gravity = 9.8;
  static const double _shakeDeltaThreshold = 12.0;
  static const Duration _shakeCooldown = Duration(milliseconds: 2500);

  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  Timer? _sensorAvailabilityTimer;
  Timer? _shakeIndicatorTimer;
  bool _hasReceivedSensorEvent = false;
  DateTime? _lastShakeNotifiedAt;

  final RxDouble accelX = 0.0.obs;
  final RxDouble accelY = 0.0.obs;
  final RxDouble accelZ = 0.0.obs;
  final RxDouble accelMagnitude = 0.0.obs;
  final RxBool isSensorActive = false.obs;
  final RxBool isSensorAvailable = true.obs;
  final RxString sensorStatusMessage =
      'Menghubungkan ke sensor accelerometer...'.obs;
  final RxInt shakeCount = 0.obs;
  final RxBool isShakeDetected = false.obs;
  final Rxn<DateTime> lastShakeTime = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    startAccelerometer();
  }

  @override
  void onClose() {
    _stopAccelerometerInternal();
    super.onClose();
  }

  // =========================================================================
  // 1. IMAGE PICKER & CAMERA PERMISSION
  // =========================================================================

  Future<void> pickFromCamera() => _pickImage(ImageSource.camera);

  Future<void> pickFromGallery() => _pickImage(ImageSource.gallery);

  Future<void> _pickImage(ImageSource source) async {
    if (isPickingImage.value) return;

    imageErrorMessage.value = '';
    imageStatusMessage.value = '';

    if (source == ImageSource.camera) {
      final allowed = await _ensureCameraPermission();
      if (!allowed) return;
    }

    isPickingImage.value = true;
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (picked == null) {
        imageStatusMessage.value = source == ImageSource.camera
            ? 'Pengambilan foto dibatalkan oleh pengguna.'
            : 'Pemilihan gambar dari galeri dibatalkan oleh pengguna.';
        return;
      }

      if (kIsWeb) {
        selectedImageFile.value = null;
        selectedImageWebPath.value = picked.path;
      } else {
        selectedImageFile.value = File(picked.path);
        selectedImageWebPath.value = '';
      }

      imageSourceLabel.value =
          source == ImageSource.camera ? 'Kamera' : 'Galeri';
      imageStatusMessage.value = source == ImageSource.camera
          ? 'Foto berhasil diambil dari kamera.'
          : 'Gambar berhasil dipilih dari galeri.';
      isCameraPermissionPermanentlyDenied.value = false;

      _showSnackBar(
        title: 'Foto Siap',
        message: imageStatusMessage.value,
        isError: false,
      );
    } on PlatformException catch (e) {
      imageErrorMessage.value = _mapImagePickerError(source, e);
      _showSnackBar(
        title: 'Gagal Mengakses Media',
        message: imageErrorMessage.value,
        isError: true,
      );
    } catch (_) {
      imageErrorMessage.value = source == ImageSource.camera
          ? 'Kamera tidak dapat digunakan pada perangkat atau browser ini.'
          : 'Gagal membuka galeri gambar.';
      _showSnackBar(
        title: 'Terjadi Kendala',
        message: imageErrorMessage.value,
        isError: true,
      );
    } finally {
      isPickingImage.value = false;
    }
  }

  Future<bool> _ensureCameraPermission() async {
    final bool isMobileNative = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (!isMobileNative) {
      return true;
    }

    try {
      PermissionStatus status = await Permission.camera.status;

      if (status.isGranted || status.isLimited) {
        isCameraPermissionPermanentlyDenied.value = false;
        return true;
      }

      if (status.isPermanentlyDenied || status.isRestricted) {
        isCameraPermissionPermanentlyDenied.value = true;
        imageErrorMessage.value =
            'Izin kamera ditolak permanen. Buka Pengaturan Aplikasi untuk mengaktifkan izin kamera.';
        _showSnackBar(
          title: 'Izin Kamera Ditolak Permanen',
          message: imageErrorMessage.value,
          isError: true,
        );
        return false;
      }

      status = await Permission.camera.request();

      if (status.isGranted || status.isLimited) {
        isCameraPermissionPermanentlyDenied.value = false;
        return true;
      }

      if (status.isPermanentlyDenied || status.isRestricted) {
        isCameraPermissionPermanentlyDenied.value = true;
        imageErrorMessage.value =
            'Izin kamera ditolak permanen. Buka Pengaturan Aplikasi untuk mengaktifkan izin kamera.';
        _showSnackBar(
          title: 'Izin Kamera Diperlukan',
          message: imageErrorMessage.value,
          isError: true,
        );
        return false;
      }

      isCameraPermissionPermanentlyDenied.value = false;
      imageErrorMessage.value =
          'Izin kamera ditolak. Berikan izin kamera agar Anda dapat mengambil foto.';
      _showSnackBar(
        title: 'Izin Kamera Ditolak',
        message: imageErrorMessage.value,
        isError: true,
      );
      return false;
    } catch (_) {
      imageErrorMessage.value = 'Gagal memeriksa izin kamera perangkat.';
      return false;
    }
  }

  String _mapImagePickerError(ImageSource source, PlatformException e) {
    final code = e.code.toLowerCase();
    if (code.contains('camera_access_denied') || code.contains('permission')) {
      return 'Izin akses kamera ditolak oleh sistem.';
    }
    if (code.contains('photo_access_denied')) {
      return 'Izin akses galeri foto ditolak oleh sistem.';
    }
    if (source == ImageSource.camera) {
      return 'Kamera tidak tersedia atau gagal dibuka (${e.message ?? e.code}).';
    }
    return 'Galeri tidak dapat dibuka (${e.message ?? e.code}).';
  }

  void clearImage() {
    selectedImageFile.value = null;
    selectedImageWebPath.value = '';
    imageSourceLabel.value = '';
    imageErrorMessage.value = '';
    imageStatusMessage.value = 'Preview foto telah dihapus.';
  }

  Future<void> openDeviceAppSettings() async {
    final opened = await openAppSettings();
    if (!opened) {
      _showSnackBar(
        title: 'Pengaturan Tidak Tersedia',
        message: 'Buka pengaturan izin secara manual di menu Pengaturan perangkat.',
        isError: true,
      );
    }
  }

  // =========================================================================
  // 2. GEOLOCATOR & GEOCODING
  // =========================================================================

  Future<void> fetchCurrentLocation() async {
    if (isFetchingLocation.value) return;

    isFetchingLocation.value = true;
    locationErrorMessage.value = '';
    locationStatusMessage.value = 'Memeriksa layanan GPS...';
    isGpsDisabled.value = false;
    isLocationPermissionPermanentlyDenied.value = false;

    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        isGpsDisabled.value = true;
        locationStatusMessage.value = '';
        locationErrorMessage.value =
            'Layanan GPS tidak aktif. Silakan aktifkan GPS perangkat Anda terlebih dahulu.';
        _showSnackBar(
          title: 'GPS Tidak Aktif',
          message: locationErrorMessage.value,
          isError: true,
        );
        return;
      }

      locationStatusMessage.value = 'Memeriksa izin lokasi...';
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          locationStatusMessage.value = '';
          locationErrorMessage.value =
              'Izin lokasi ditolak. Izinkan akses lokasi untuk mengambil koordinat Anda.';
          _showSnackBar(
            title: 'Izin Lokasi Ditolak',
            message: locationErrorMessage.value,
            isError: true,
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        isLocationPermissionPermanentlyDenied.value = true;
        locationStatusMessage.value = '';
        locationErrorMessage.value =
            'Izin lokasi ditolak permanen. Buka Pengaturan Aplikasi untuk mengaktifkan izin lokasi.';
        _showSnackBar(
          title: 'Izin Lokasi Ditolak Permanen',
          message: locationErrorMessage.value,
          isError: true,
        );
        return;
      }

      locationStatusMessage.value = 'Mengambil koordinat lokasi...';
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      latitude.value = position.latitude;
      longitude.value = position.longitude;
      accuracyMeters.value = position.accuracy;
      formattedAddress.value = '';

      await _resolveAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );
    } on LocationServiceDisabledException {
      isGpsDisabled.value = true;
      locationStatusMessage.value = '';
      locationErrorMessage.value =
          'Layanan GPS dimatikan saat proses berlangsung. Aktifkan GPS lalu coba lagi.';
      _showSnackBar(
        title: 'GPS Nonaktif',
        message: locationErrorMessage.value,
        isError: true,
      );
    } on PermissionDeniedException {
      locationStatusMessage.value = '';
      locationErrorMessage.value = 'Izin akses lokasi ditolak oleh perangkat.';
      _showSnackBar(
        title: 'Izin Ditolak',
        message: locationErrorMessage.value,
        isError: true,
      );
    } on TimeoutException {
      locationStatusMessage.value = '';
      locationErrorMessage.value =
          'Waktu pengambilan lokasi habis. Pastikan sinyal GPS cukup baik lalu coba lagi.';
      _showSnackBar(
        title: 'Lokasi Timeout',
        message: locationErrorMessage.value,
        isError: true,
      );
    } catch (_) {
      locationStatusMessage.value = '';
      locationErrorMessage.value =
          'Lokasi tidak berhasil diperoleh. Periksa koneksi GPS atau coba lagi.';
      _showSnackBar(
        title: 'Gagal Mengambil Lokasi',
        message: locationErrorMessage.value,
        isError: true,
      );
    } finally {
      isFetchingLocation.value = false;
    }
  }

  Future<void> _resolveAddressFromCoordinates(
    double lat,
    double lng,
  ) async {
    if (GeocodingPlatformFactory.instance == null) {
      locationStatusMessage.value =
          'Koordinat berhasil diambil. Reverse geocoding native hanya tersedia di Android/iOS.';
      return;
    }

    locationStatusMessage.value = 'Mengubah koordinat menjadi alamat...';
    try {
      final List<Placemark> placemarks =
          await Geocoding().placemarkFromCoordinates(lat, lng);

      if (placemarks.isEmpty) {
        formattedAddress.value = '';
        locationStatusMessage.value =
            'Koordinat berhasil diperoleh, namun alamat tidak tersedia.';
        return;
      }

      final String readable = _formatPlacemark(placemarks.first);
      if (readable.isEmpty) {
        formattedAddress.value = '';
        locationStatusMessage.value =
            'Koordinat berhasil diperoleh, namun detail alamat tidak tersedia.';
        return;
      }

      formattedAddress.value = readable;
      locationStatusMessage.value = 'Lokasi dan alamat berhasil diperoleh.';
      _showSnackBar(
        title: 'Lokasi Diperbarui',
        message: readable,
        isError: false,
      );
    } catch (_) {
      formattedAddress.value = '';
      locationStatusMessage.value = 'Koordinat lokasi berhasil diperoleh.';
      locationErrorMessage.value =
          'Koordinat ditemukan, tetapi reverse geocoding gagal (periksa koneksi internet atau layanan geocoder).';
    }
  }

  String _formatPlacemark(Placemark place) {
    final rawParts = <String?>[
      place.street,
      place.subLocality,
      place.locality,
      place.subAdministrativeArea,
      place.administrativeArea,
      place.postalCode,
      place.country,
    ];

    final seen = <String>{};
    final cleanParts = <String>[];
    for (final part in rawParts) {
      final trimmed = part?.trim() ?? '';
      if (trimmed.isNotEmpty && seen.add(trimmed.toLowerCase())) {
        cleanParts.add(trimmed);
      }
    }
    return cleanParts.join(', ');
  }

  Future<void> openGpsSettings() async {
    final opened = await Geolocator.openLocationSettings();
    if (!opened) {
      _showSnackBar(
        title: 'Pengaturan Lokasi',
        message: 'Silakan aktifkan layanan GPS melalui Pengaturan perangkat.',
        isError: true,
      );
    }
  }

  // =========================================================================
  // 3. ACCELEROMETER (SENSORS_PLUS)
  // =========================================================================

  void startAccelerometer() {
    if (_accelerometerSubscription != null) return;

    _hasReceivedSensorEvent = false;
    isSensorActive.value = true;
    isSensorAvailable.value = true;
    sensorStatusMessage.value = 'Mendengarkan sensor accelerometer...';

    _sensorAvailabilityTimer?.cancel();
    _sensorAvailabilityTimer = Timer(const Duration(seconds: 2), () {
      if (!_hasReceivedSensorEvent && isSensorActive.value) {
        isSensorAvailable.value = false;
        sensorStatusMessage.value =
            'Sensor accelerometer tidak tersedia atau tidak mengirim data pada platform ini. Uji di perangkat Android fisik untuk hasil akurat.';
      }
    });

    try {
      _accelerometerSubscription = accelerometerEventStream().listen(
        (AccelerometerEvent event) {
          _hasReceivedSensorEvent = true;
          isSensorAvailable.value = true;
          sensorStatusMessage.value = 'Sensor accelerometer aktif.';

          accelX.value = event.x;
          accelY.value = event.y;
          accelZ.value = event.z;

          final double magnitude = math.sqrt(
            event.x * event.x + event.y * event.y + event.z * event.z,
          );
          accelMagnitude.value = magnitude;

          final double netDelta = (magnitude - _gravity).abs();
          if (netDelta >= _shakeDeltaThreshold) {
            _handleShakeDetected();
          }
        },
        onError: (_) {
          isSensorAvailable.value = false;
          isSensorActive.value = false;
          sensorStatusMessage.value =
              'Sensor accelerometer tidak didukung atau gagal diakses pada perangkat ini.';
          _stopAccelerometerInternal();
        },
        cancelOnError: true,
      );
    } catch (_) {
      isSensorAvailable.value = false;
      isSensorActive.value = false;
      sensorStatusMessage.value =
          'Sensor accelerometer tidak tersedia pada platform pengujian ini.';
      _stopAccelerometerInternal();
    }
  }

  void _handleShakeDetected() {
    final now = DateTime.now();
    if (_lastShakeNotifiedAt != null &&
        now.difference(_lastShakeNotifiedAt!) < _shakeCooldown) {
      return;
    }

    _lastShakeNotifiedAt = now;
    shakeCount.value += 1;
    lastShakeTime.value = now;
    isShakeDetected.value = true;

    _shakeIndicatorTimer?.cancel();
    _shakeIndicatorTimer = Timer(const Duration(milliseconds: 1600), () {
      isShakeDetected.value = false;
    });

    if (!Get.isSnackbarOpen) {
      _showSnackBar(
        title: 'Guncangan Terdeteksi!',
        message:
            'Gerakan guncangan ke-${shakeCount.value} terdeteksi oleh accelerometer.',
        isError: false,
      );
    }
  }

  void toggleAccelerometer() {
    if (isSensorActive.value) {
      stopAccelerometer();
    } else {
      startAccelerometer();
    }
  }

  void stopAccelerometer() {
    _stopAccelerometerInternal();
    isSensorActive.value = false;
    isShakeDetected.value = false;
    sensorStatusMessage.value = 'Sensor accelerometer dijeda.';
  }

  void resetShakeCounter() {
    shakeCount.value = 0;
    lastShakeTime.value = null;
    isShakeDetected.value = false;
  }

  void _stopAccelerometerInternal() {
    _sensorAvailabilityTimer?.cancel();
    _sensorAvailabilityTimer = null;
    _shakeIndicatorTimer?.cancel();
    _shakeIndicatorTimer = null;
    _accelerometerSubscription?.cancel();
    _accelerometerSubscription = null;
  }

  // =========================================================================
  // HELPERS
  // =========================================================================

  void _showSnackBar({
    required String title,
    required String message,
    required bool isError,
  }) {
    if (Get.context == null) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(12),
      backgroundColor: isError ? AppColors.error : AppColors.primaryTeal,
      colorText: Colors.white,
    );
  }
}
