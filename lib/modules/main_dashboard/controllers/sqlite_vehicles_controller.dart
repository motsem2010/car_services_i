import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/services_utils/sqlite_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SqliteVehiclesController extends GetxController {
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
      final result = await SqliteHelper.getVehicles();
      vehicles.assignAll(result);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load vehicles from SQLite: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addMockData() async {
    isLoading.value = true;
    // try {
    final mockCars = [
      VehicleModel(
        make: 'Toyota',
        model: 'Corolla',
        year: 2022,
        color: 'White',
        licensePlateNumber: 'MOCK-001',
        vinNumber: 'VIN1234567890',
        purchasePrice: 20000.0,
        ownerName: 'Alice Johnson',
        status: 'Active',
        manufacturingYear: '2022',
        engineType: 'Hybrid',
      ),
      VehicleModel(
        make: 'Honda',
        model: 'Civic',
        year: 2021,
        color: 'Black',
        licensePlateNumber: 'MOCK-002',
        vinNumber: 'VIN0987654321',
        purchasePrice: 22000.0,
        ownerName: 'Bob Smith',
        status: 'Service Due',
        manufacturingYear: '2021',
        engineType: 'Petrol',
      ),
      VehicleModel(
        make: 'Ford',
        model: 'Focus',
        year: 2020,
        color: 'Blue',
        licensePlateNumber: 'MOCK-003',
        vinNumber: 'VIN1122334455',
        purchasePrice: 18000.0,
        ownerName: 'Charlie Brown',
        status: 'Sold',
        manufacturingYear: '2020',
        engineType: 'Diesel',
      ),
    ];

    for (var car in mockCars) {
      await SqliteHelper.insertVehicle(car);
    }

    Get.snackbar(
      'Success',
      'Added 3 mock cars to SQLite',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withOpacity(0.1),
      colorText: Colors.green,
    );

    await loadVehicles();
    try {} catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add mock data: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createDatabase() async {
    isLoading.value = true;
    try {
      await SqliteHelper.reInitialize();
      Get.snackbar(
        'Success',
        'Database created/opened successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.1),
        colorText: Colors.green,
      );
      loadVehicles();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create database: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteDatabase() async {
    isLoading.value = true;
    try {
      await SqliteHelper.deleteDatabaseFile();
      vehicles.clear();
      Get.snackbar(
        'Success',
        'Database deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.1),
        colorText: Colors.green,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete database: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
