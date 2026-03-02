import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/services_utils/odbc_connection.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mysql1/mysql1.dart';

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

  MySqlConnection? mySQLConn;
  Future<void> connectToMYSQLDb() async {
    isLoading.value = true;
    try {
      var settings = new ConnectionSettings(
        host: 'sql12.freesqldatabase.com',
        port: 3306,
        user: 'sql12818497',
        password: 'Ld6exlWjQh',
        db: 'sql12818497',
      );
      mySQLConn = await MySqlConnection.connect(settings);

      Get.snackbar(
        'Success',
        'Connected to MYSQL Database successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.1),
        colorText: Colors.green,
      );
      // Reload data after successful connection
      loadVehiclesFromMYSQL();
    } catch (e) {
      debugPrint(e.toString());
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

  Future<void> loadVehiclesFromMYSQL() async {
    isLoading.value = true;
    try {
      // Assuming context is not strictly needed for the connection itself
      // but the method signature asks for it for errors.
      // In GetX we can use Get.context if available or a global key.
      if (Get.context != null) {
        var results = await mySQLConn?.query('select * from Vehicles');
        if (results != null) {
          debugPrint(results.toString());
          // vehicles.assignAll(results);
        }
      } else {
        // Fallback or retry later?
        print("Context not available for MYSQLConnection");
      }
    } catch (e) {
      print('Error loading MYSQL vehicles: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
