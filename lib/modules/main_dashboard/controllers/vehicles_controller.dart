import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/services_utils/odbc_connection.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VehiclesController extends GetxController {
  var vehicles = <VehicleModel>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadVehicles();
  }

  Future<void> loadVehicles() async {
    isLoading.value = true;
    try {
      // Assuming context is not strictly needed for the connection itself
      // but the method signature asks for it for errors.
      // In GetX we can use Get.context if available or a global key.
      if (Get.context != null) {
        final result = await OdbcConnection.getVehicles(Get.context!);
        if (result != null) {
          vehicles.assignAll(result);
        }
      } else {
        // Fallback or retry later?
        print("Context not available for OdbcConnection");
      }
    } catch (e) {
      print('Error loading vehicles: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> connectToDb() async {
    isLoading.value = true;
    try {
      await OdbcConnection.connect();
      Get.snackbar(
        'Success',
        'Connected to Access Database successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.1),
        colorText: Colors.green,
      );
      // Reload data after successful connection
      loadVehicles();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to connect: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
