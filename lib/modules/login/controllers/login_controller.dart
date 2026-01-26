import 'package:car_services_i/modules/main_dashboard/bindings/dashboard_binding.dart';
import 'package:car_services_i/modules/main_dashboard/views/dashboard_view.dart';
import 'package:car_services_i/services_utils/supa_auth_api.dart';
import 'package:car_services_i/services_utils/translation_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  var isPasswordVisible = false.obs;
  var rememberMe = false.obs;
  var isLoading = false.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? false;
  }

  void changeLanguage() {
    if (TranslationService().isLocaleArabic()) {
      TranslationService().changeLocale('en_US');
    } else {
      TranslationService().changeLocale('ar_SA');
    }
  }

  Future<void> login() async {
    isLoading.value = true;
    try {
      // Mock login or use AuthController if ready
      await AuthController.signIn(
        emailController.text,
        passwordController.text,
      );
      // Navigate to home or show success
      Get.offAll(() => DashboardView(), binding: DashboardBinding());
      Get.snackbar(
        "Success",
        "Logged in successfully",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        "Login failed: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
