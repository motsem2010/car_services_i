import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dart_odbc/dart_odbc.dart';
import 'package:car_services_i/services_utils/ui_helpers.dart';
import 'package:car_services_i/services_utils/constants.dart';
import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/models/expenses_extended_model.dart';

class OdbcConnection {
  static DartOdbc? _client;
  static const String _dsnName = 'carto';

  static Future<void> connect() async {
    try {
      if (_client == null) {
        // Initialize client with DSN
        _client = DartOdbc(dsn: _dsnName);
        // Connect using the DSN (username/password are required args but can be empty for Access)
        await _client!.connect(username: '', password: '');
        // await _client!.connectWithConnectionString(
        //   'Driver={Microsoft Access Driver (*.mdb)};Dbq=C://carto.mdb;',
        // );
        print('Connected to Access Database via DSN: $_dsnName');
      }
    } catch (e) {
      print('Error connecting to Access Database: $e');
      _client = null; // Reset on failure
      rethrow;
    }
  }

  static Future<void> disconnect() async {
    try {
      await _client?.disconnect();
      _client = null;
      print('Disconnected from Access Database');
    } catch (e) {
      print('Error disconnecting: $e');
    }
  }

  static Future<List<T>?> getTableList<T>({
    required BuildContext context,
    required String tableName,
    required T Function(Map<String, dynamic>) fromJson,
    String orderBy = 'ID',
  }) async {
    List<T> returnData = [];
    try {
      if (_client == null) await connect();

      final result = await _client!.execute(
        'SELECT * FROM [$tableName] ORDER BY [$orderBy]',
      );

      if (result.isNotEmpty) {
        returnData = result.map((e) => fromJson(e)).toList();
      } else {
        Get.log('Empty result for $tableName');
      }
    } catch (e) {
      Get.log(e.toString());
      if (context.mounted) {
        show_snackBar(
          context,
          ConstantsData.absentClr,
          'Error retrieving $tableName: ${e.toString()}'.tr,
        );
      }
    }
    return returnData;
  }

  // Specific method for Vehicles
  static Future<List<VehicleModel>?> getVehicles(BuildContext context) async {
    return await getTableList<VehicleModel>(
      context: context,
      tableName: 'cars',
      fromJson: VehicleModel.fromJson,
    );
  }

  // Specific method for Expenses Extended
  static Future<List<ExpensesExtendedModel>?> getExpensesExtended(
    BuildContext context,
  ) async {
    return await getTableList<ExpensesExtendedModel>(
      context: context,
      tableName: 'Expenses Extended',
      fromJson: ExpensesExtendedModel.fromJson,
    );
  }

  static Future<List<Map<String, dynamic>>> query(String sql) async {
    try {
      if (_client == null) await connect();
      final result = await _client!.execute(sql);
      return result;
    } catch (e) {
      print('Query error: $e');
      return [];
    }
  }
}
