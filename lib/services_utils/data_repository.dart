import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/models/expenses_extended_model.dart';
import 'package:car_services_i/models/services_model.dart';
import 'package:car_services_i/models/services_record.dart';
import 'package:car_services_i/models/appointment_model.dart';
import 'package:car_services_i/services_utils/excel_helper.dart';
import 'package:car_services_i/services_utils/sqlite_helper.dart';
import 'package:car_services_i/services_utils/mysql_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

class DataRepository {
  static final _storage = GetStorage();
  static const String _keyDataSource = 'data_source_mode';

  static bool get isExcelMode => _storage.read(_keyDataSource) == 'excel';
  static bool get isLiveMode => _storage.read(_keyDataSource) == 'live';

  // --- Vehicles ---
  static Future<int> insertVehicle(VehicleModel vehicle) async {
    if (isLiveMode) return await MySqlHelper.insertVehicle(vehicle);
    if (isExcelMode) return await ExcelHelper.insertVehicle(vehicle);
    return await SqliteHelper.insertVehicle(vehicle);
  }

  static Future<List<VehicleModel>> getVehicles() async {
    debugPrint('Datbase MOde:' + _storage.read(_keyDataSource).toString());
    if (isLiveMode) return await MySqlHelper.getVehicles();
    if (isExcelMode) return await ExcelHelper.getVehicles();
    return await SqliteHelper.getVehicles();
  }

  static Future<int> updateVehicle(VehicleModel vehicle) async {
    if (isLiveMode) return await MySqlHelper.updateVehicle(vehicle);
    if (isExcelMode) return await ExcelHelper.updateVehicle(vehicle);
    return await SqliteHelper.updateVehicle(vehicle);
  }

  static Future<int> deleteVehicle(int id) async {
    if (isLiveMode) return await MySqlHelper.deleteVehicle(id);
    if (isExcelMode) return await ExcelHelper.deleteVehicle(id);
    return await SqliteHelper.deleteVehicle(id);
  }

  // --- Expenses ---
  static Future<List<ExpensesExtendedModel>> getExpenses() async {
    if (isExcelMode) return await ExcelHelper.getExpenses();
    return await SqliteHelper.getExpenses();
  }

  // --- Services ---
  static Future<int> insertService(Service service) async {
    if (isLiveMode) return await MySqlHelper.insertService(service);
    if (isExcelMode) return await ExcelHelper.insertService(service);
    return await SqliteHelper.insertService(service);
  }

  static Future<int> updateService(Service service) async {
    if (isLiveMode) return await MySqlHelper.updateService(service);
    // if (isExcelMode)
    // return await ExcelHelper.insertService(service); //must be handeld
    return await SqliteHelper.updateService(service);
  }

  static Future<List<Service>> getServices() async {
    if (isLiveMode) return await MySqlHelper.getServices();
    if (isExcelMode) return await ExcelHelper.getServices();
    return await SqliteHelper.getServices();
  }

  static Future<int> deleteService(int id) async {
    if (isLiveMode) return await MySqlHelper.deleteService(id);
    if (isExcelMode) return await ExcelHelper.deleteService(id);
    return await SqliteHelper.deleteService(id);
  }

  // --- Service Records ---
  static Future<int> insertServiceRecord(ServiceRecord record) async {
    if (isLiveMode) return await MySqlHelper.insertServiceRecord(record);
    if (isExcelMode) return await ExcelHelper.insertServiceRecord(record);
    return await SqliteHelper.insertServiceRecord(record);
  }

  static Future<List<ServiceRecord>> getServiceRecords() async {
    if (isLiveMode) return await MySqlHelper.getServiceRecords();
    if (isExcelMode) return await ExcelHelper.getServiceRecords();
    return await SqliteHelper.getServiceRecords();
  }

  static Future<List<ServiceRecord>> getServiceRecordsByVehicleId(
    int vehicleId,
  ) async {
    if (isLiveMode)
      return await MySqlHelper.getServiceRecordsByVehicleId(vehicleId);
    if (isExcelMode)
      return await ExcelHelper.getServiceRecordsByVehicleId(vehicleId);
    return await SqliteHelper.getServiceRecordsByVehicleId(vehicleId);
  }

  static Future<int> deleteServiceRecord(int id) async {
    if (isLiveMode) return await MySqlHelper.deleteServiceRecord(id);
    if (isExcelMode) return await ExcelHelper.deleteServiceRecord(id);
    return await SqliteHelper.deleteServiceRecord(id);
  }

  // --- Invoices ---
  static Future<int> insertInvoice(Map<String, dynamic> invoiceData) async {
    if (isLiveMode) return await MySqlHelper.insertInvoice(invoiceData);
    if (isExcelMode) return await ExcelHelper.insertInvoice(invoiceData);
    return await SqliteHelper.insertInvoice(invoiceData);
  }

  static Future<List<Map<String, dynamic>>> getInvoices() async {
    if (isLiveMode) return await MySqlHelper.getInvoices();
    if (isExcelMode) return await ExcelHelper.getInvoices();
    return await SqliteHelper.getInvoices();
  }

  static Future<List<Map<String, dynamic>>> getInvoicesByVehicleId(
    int vehicleId,
  ) async {
    if (isLiveMode) return await MySqlHelper.getInvoicesByVehicleId(vehicleId);
    if (isExcelMode) return await ExcelHelper.getInvoicesByVehicleId(vehicleId);
    return await SqliteHelper.getInvoicesByVehicleId(vehicleId);
  }

  static Future<Map<String, dynamic>?> getInvoiceById(int id) async {
    if (isLiveMode) return await MySqlHelper.getInvoiceById(id);
    if (isExcelMode) return await ExcelHelper.getInvoiceById(id);
    return await SqliteHelper.getInvoiceById(id);
  }

  static Future<List<ServiceRecord>> getServiceRecordsByInvoiceId(
    int invoiceId,
  ) async {
    if (isLiveMode)
      return await MySqlHelper.getServiceRecordsByInvoiceId(invoiceId);
    if (isExcelMode)
      return await ExcelHelper.getServiceRecordsByInvoiceId(invoiceId);
    return await SqliteHelper.getServiceRecordsByInvoiceId(invoiceId);
  }

  static Future<int> deleteInvoice(int id) async {
    if (isLiveMode) return await MySqlHelper.deleteInvoice(id);
    if (isExcelMode) return await ExcelHelper.deleteInvoice(id);
    return await SqliteHelper.deleteInvoice(id);
  }

  // --- Appointments ---
  static Future<int> insertAppointment(AppointmentModel appointment) async {
    if (isLiveMode) return await MySqlHelper.insertAppointment(appointment);
    return await SqliteHelper.insertAppointment(appointment);
  }

  static Future<List<AppointmentModel>> getAppointments() async {
    if (isLiveMode) return await MySqlHelper.getAppointments();
    return await SqliteHelper.getAppointments();
  }

  static Future<List<AppointmentModel>> getAppointmentsByVehicleId(
    int vehicleId,
  ) async {
    if (isLiveMode)
      return await MySqlHelper.getAppointmentsByVehicleId(vehicleId);
    return await SqliteHelper.getAppointmentsByVehicleId(vehicleId);
  }

  static Future<int> updateAppointment(AppointmentModel appointment) async {
    if (isLiveMode) return await MySqlHelper.updateAppointment(appointment);
    return await SqliteHelper.updateAppointment(appointment);
  }

  static Future<int> deleteAppointment(int id) async {
    if (isLiveMode) return await MySqlHelper.deleteAppointment(id);
    return await SqliteHelper.deleteAppointment(id);
  }
}
