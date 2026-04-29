import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../configs/app_config.dart';

class AuthController extends GetxController {
  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;

  bool get isLoggedIn => user.value != null;

  @override
  void onInit() {
    super.onInit();
    _loadSession();
  }

  Future<void> login(String email, String password) async {
    isLoading.value = true;
    try {
      final res = await http
          .post(
            Uri.parse(AppConfig.loginUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));
      final body = jsonDecode(res.body);
      if (res.statusCode == 200 && body['success'] == true) {
        // FIXED: Changed from body['data']['user'] to body['data']
        final u = UserModel.fromJson(body['data']);
        user.value = u;
        await _saveSession(u);
        Get.offAllNamed(AppConfig.dashboardRoute);
      } else {
        _snack(
          'Login Failed',
          body['error'] ?? 'Invalid credentials',
          isError: true,
        );
      }
    } catch (_) {
      _snack('Error', 'Cannot connect. Is XAMPP running?', isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    isLoading.value = true;
    try {
      final res = await http
          .post(
            Uri.parse(AppConfig.registerUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'first_name': firstName,
              'last_name': lastName,
              'email': email,
              'phone': phone,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));
      final body = jsonDecode(res.body);
      if (res.statusCode == 200 && body['success'] == true) {
        // FIXED: Changed from body['data']['user'] to body['data']
        final u = UserModel.fromJson(body['data']);
        user.value = u;
        await _saveSession(u);
        Get.offAllNamed(AppConfig.dashboardRoute);
      } else {
        _snack('Failed', body['error'] ?? 'Registration error', isError: true);
      }
    } catch (_) {
      _snack('Error', 'Cannot connect. Is XAMPP running?', isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _clearSession();
    user.value = null;
    Get.offAllNamed(AppConfig.loginRoute);
  }

  Future<void> _saveSession(UserModel u) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('user', jsonEncode(u.toJson()));
  }

  Future<void> _loadSession() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString('user');
      if (raw != null) user.value = UserModel.fromJson(jsonDecode(raw));
    } catch (_) {}
  }

  Future<void> _clearSession() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('user');
  }

  void _snack(String title, String msg, {bool isError = false}) => Get.snackbar(
        title,
        msg,
        backgroundColor:
            isError ? const Color(0xFFEF4444) : const Color(0xFF10B981),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
}
