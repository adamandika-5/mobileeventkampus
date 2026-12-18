import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/auth_controller.dart';
import 'controllers/multimedia_device_controller.dart';
import 'middlewares/auth_middleware.dart';
import 'pages/dashboard_page.dart';
import 'pages/login_page.dart';
import 'pages/multimedia_device_page.dart';
import 'pages/register_page.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Daftarkan AuthController sekali di awal dan cek token tersimpan
  final authController = Get.put(AuthController());
  await authController.checkLoginStatus();

  runApp(const EventKampusApp());
}

class EventKampusApp extends StatefulWidget {
  const EventKampusApp({super.key});

  @override
  State<EventKampusApp> createState() => _EventKampusAppState();
}

class _EventKampusAppState extends State<EventKampusApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return GetMaterialApp(
      title: 'EventKampus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      // Alur startup: cek token tersimpan -> ada ke /dashboard, tidak ada ke /login
      initialRoute: authController.isLoggedIn.value ? '/dashboard' : '/login',
      getPages: [
        GetPage(
          name: '/login',
          page: () => LoginPage(onToggleTheme: _toggleTheme),
        ),
        GetPage(
          name: '/register',
          page: () => RegisterPage(onToggleTheme: _toggleTheme),
        ),
        GetPage(
          name: '/dashboard',
          page: () => DashboardPage(onToggleTheme: _toggleTheme),
          middlewares: [AuthMiddleware()],
        ),
        GetPage(
          name: '/multimedia-device',
          page: () => MultimediaDevicePage(onToggleTheme: _toggleTheme),
          binding: BindingsBuilder(() {
            Get.lazyPut<MultimediaDeviceController>(
              () => MultimediaDeviceController(),
            );
          }),
          middlewares: [AuthMiddleware()],
        ),
      ],
    );
  }
}