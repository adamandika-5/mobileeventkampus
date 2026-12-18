import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class AuthController extends GetxController {
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  var isLoggedIn = false.obs;
  var isLoading = false.obs;
  var userRole = 'user'.obs; // user, creator, admin
  var userName = ''.obs;
  var userEmail = ''.obs;
  var userNim = ''.obs;

  String get displayName {
    if (userName.value.trim().isNotEmpty) {
      return userName.value.trim();
    }
    if (userEmail.value.trim().isNotEmpty) {
      return userEmail.value.trim();
    }
    return 'Pengguna EventKampus';
  }

  // URL API latihan sesuai materi Pertemuan 11 (bisa diganti ke backend EventKampus nanti)
  static const String _baseUrl = 'https://reqres.in/api';

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  /// Mengecek apakah token sudah tersimpan di Secure Storage saat aplikasi dibuka
  Future<void> checkLoginStatus() async {
    final String? token = await storage.read(key: 'token');
    final String? savedRole = await storage.read(key: 'role');
    final String? savedName = await storage.read(key: 'name');
    final String? savedEmail = await storage.read(key: 'email');
    final String? savedNim = await storage.read(key: 'nim');
    if (token != null && token.isNotEmpty) {
      isLoggedIn.value = true;
      userRole.value = savedRole ?? 'user';
      userName.value = savedName ?? '';
      userEmail.value = savedEmail ?? '';
      userNim.value = savedNim ?? '';
    } else {
      isLoggedIn.value = false;
      userRole.value = 'user';
      userName.value = '';
      userEmail.value = '';
      userNim.value = '';
    }
  }

  /// Request POST Login ke REST API dan mengembalikan token
  Future<String> loginApi(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': 'reqres-free-v1',
      },
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['token'] as String;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['error'] ?? 'Email atau password salah');
    }
  }

  /// Request POST Register ke REST API dan mengembalikan token
  Future<String> registerApi(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/register'),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': 'reqres-free-v1',
      },
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['token'] as String;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['error'] ?? 'Registrasi gagal');
    }
  }

  /// Proses Login utama: panggil API -> simpan token di Secure Storage -> pindah ke Dashboard
  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      final token = await loginApi(email, password);

      await storage.write(key: 'token', value: token);
      await storage.write(key: 'email', value: email.trim());
      await storage.write(key: 'role', value: 'user');

      isLoggedIn.value = true;
      userRole.value = 'user';
      userEmail.value = email.trim();
      userName.value = await storage.read(key: 'name') ?? '';
      userNim.value = await storage.read(key: 'nim') ?? '';

      Get.offAllNamed('/dashboard');
    } catch (e) {
      Get.snackbar(
        'Login Gagal',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Proses Register utama: buat akun -> simpan token di Secure Storage -> masuk Dashboard
  Future<void> register({
    required String name,
    required String nim,
    required String email,
    required String password,
    bool wantsCreatorRole = false,
  }) async {
    try {
      isLoading.value = true;
      final token = await registerApi(email, password);
      final role = wantsCreatorRole ? 'creator' : 'user';

      await storage.write(key: 'token', value: token);
      await storage.write(key: 'name', value: name.trim());
      await storage.write(key: 'nim', value: nim.trim());
      await storage.write(key: 'email', value: email.trim());
      await storage.write(key: 'role', value: role);

      isLoggedIn.value = true;
      userRole.value = role;
      userName.value = name.trim();
      userNim.value = nim.trim();
      userEmail.value = email.trim();

      Get.offAllNamed('/dashboard');
    } catch (e) {
      Get.snackbar(
        'Registrasi Gagal',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Hapus token & data sesi dari Secure Storage saat Logout lalu kembali ke Login
  Future<void> logout() async {
    await storage.delete(key: 'token');
    await storage.delete(key: 'role');
    await storage.delete(key: 'email');
    await storage.delete(key: 'name');
    await storage.delete(key: 'nim');

    isLoggedIn.value = false;
    userRole.value = 'user';
    userName.value = '';
    userEmail.value = '';
    userNim.value = '';
    Get.offAllNamed('/login');
  }
}