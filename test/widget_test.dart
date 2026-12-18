import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mobileeventkampus/controllers/auth_controller.dart';
import 'package:mobileeventkampus/controllers/multimedia_device_controller.dart';
import 'package:mobileeventkampus/main.dart';
import 'package:mobileeventkampus/pages/dashboard_page.dart';
import 'package:mobileeventkampus/pages/multimedia_device_page.dart';

class _TestAuthController extends AuthController {
  @override
  Future<void> checkLoginStatus() async {}

  @override
  Future<void> logout() async {
    isLoggedIn.value = false;
    userRole.value = 'user';
    userName.value = '';
    userEmail.value = '';
    userNim.value = '';
    Get.offAllNamed('/login');
  }
}

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Halaman Login EventKampus tampil saat belum login',
      (WidgetTester tester) async {
    final auth = _TestAuthController();
    Get.put<AuthController>(auth);

    await tester.pumpWidget(const EventKampusApp());
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Email atau NIM'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('Dashboard User dan navigasi ke Multimedia & Device berfungsi',
      (WidgetTester tester) async {
    final auth = _TestAuthController();
    auth.isLoggedIn.value = true;
    auth.userName.value = 'Adam Andika';
    auth.userEmail.value = 'adam@kampus.ac.id';
    auth.userRole.value = 'user';
    Get.put<AuthController>(auth);

    await tester.pumpWidget(const EventKampusApp());
    await tester.pumpAndSettle();

    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.text('Adam Andika'), findsOneWidget);
    expect(find.text('Multimedia & Device'), findsWidgets);
    expect(find.text('Kamera'), findsOneWidget);
    expect(find.text('Galeri'), findsOneWidget);
    expect(find.text('Lokasi GPS & Alamat'), findsOneWidget);
    expect(find.text('Keluar dari Akun'), findsOneWidget);

    await tester.tap(find.text('Multimedia & Device').first);
    await tester.pumpAndSettle();

    expect(find.byType(MultimediaDevicePage), findsOneWidget);
    expect(find.text('Kamera & Galeri'), findsOneWidget);
    expect(find.text('Ambil Foto'), findsOneWidget);
    expect(find.text('Pilih dari Galeri'), findsOneWidget);
    expect(find.text('Ambil Lokasi Saat Ini'), findsOneWidget);
    expect(find.text('Sensor Accelerometer'), findsOneWidget);
    expect(find.text('Sumbu X'), findsOneWidget);
    expect(find.text('Sumbu Y'), findsOneWidget);
    expect(find.text('Sumbu Z'), findsOneWidget);

    // Pastikan timer accelerometer dibersihkan saat keluar
    Get.delete<MultimediaDeviceController>(force: true);
  });

  testWidgets('Dark Mode Dashboard & MultimediaPage tidak overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final auth = _TestAuthController();
    auth.isLoggedIn.value = true;
    auth.userName.value = 'Mahasiswa Uji';
    Get.put<AuthController>(auth);
    Get.put<MultimediaDeviceController>(MultimediaDeviceController());

    await tester.pumpWidget(
      GetMaterialApp(
        themeMode: ThemeMode.dark,
        darkTheme: ThemeData.dark(),
        home: const MultimediaDevicePage(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Multimedia & Device'), findsOneWidget);
    expect(tester.takeException(), isNull);

    Get.delete<MultimediaDeviceController>(force: true);
  });
}
