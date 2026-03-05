import 'dart:io';
import 'package:car_services_i/modules/login/bindings/login_binding.dart';
import 'package:car_services_i/modules/login/views/login_view.dart';
import 'package:flutter/material.dart';
import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/models/services_model.dart';
import 'package:car_services_i/models/services_record.dart';
import 'package:car_services_i/services_utils/data_repository.dart';
import 'package:car_services_i/services_utils/sqlite_helper.dart';
import 'package:car_services_i/services_utils/excel_helper.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:printing/printing.dart';

class DashboardController extends GetxController {
  var selectedTab = 0.obs;
  var searchQuery = ''.obs;

  var cars = <VehicleModel>[].obs;
  var MainCars = <VehicleModel>[].obs;

  var selectedCar = Rxn<VehicleModel>();

  var services = <Service>[].obs;
  var carInvoices = <Map<String, dynamic>>[]
      .obs; // Changed from carServiceHistory to carInvoices
  var selectedCategory = 'allServices'.obs;
  var serviceSearchQuery = ''.obs;

  // Debt Tabs
  var allServiceRecords = <ServiceRecord>[].obs;
  var debtSearchQuery = ''.obs;
  var debtSelectedServiceId = Rxn<int>();
  var debtSelectedVehicleId = Rxn<int>();

  Future<void> loadAllServiceRecords() async {
    try {
      final records = await DataRepository.getServiceRecords();
      allServiceRecords.assignAll(records);
    } catch (e) {
      print("Error loading all service records: $e");
    }
  }

  Map<int, double> get carDebts {
    Map<int, double> debts = {};
    for (var record in allServiceRecords) {
      if (record.vehicle_id != null) {
        bool matchesService =
            debtSelectedServiceId.value == null ||
            record.service_id == debtSelectedServiceId.value;
        bool matchesVehicle =
            debtSelectedVehicleId.value == null ||
            record.vehicle_id == debtSelectedVehicleId.value;

        if (matchesService && matchesVehicle) {
          double debtValue = double.tryParse(record.debt ?? '0') ?? 0.0;
          debts[record.vehicle_id!] =
              (debts[record.vehicle_id!] ?? 0.0) + debtValue;
        }
      }
    }
    return debts;
  }

  double get totalIncome {
    return allServiceRecords.fold(0.0, (sum, record) {
      return sum + (double.tryParse(record.paid ?? '0') ?? 0.0);
    });
  }

  Map<String, int> get carStatusCounts {
    Map<String, int> counts = {};
    for (var car in cars) {
      String status = car.status ?? 'Unknown';
      counts[status] = (counts[status] ?? 0) + 1;
    }
    return counts;
  }

  Map<int, int> get servicePopularity {
    Map<int, int> counts = {};
    for (var record in allServiceRecords) {
      if (record.service_id != null) {
        counts[record.service_id!] = (counts[record.service_id!] ?? 0) + 1;
      }
    }
    return counts;
  }

  @override
  void onInit() {
    super.onInit();
    loadCarsFromSqlite();
    loadAllServiceRecords();
  }

  void changeTab(int index) {
    selectedTab.value = index;
  }

  void selectCar(VehicleModel car) {
    selectedCar.value = car;
    if (car.id != null) {
      loadServiceHistory(car.id!);
    }
  }

  Future<void> loadServiceHistory(int carId) async {
    try {
      final invoices = await DataRepository.getInvoicesByVehicleId(carId);
      carInvoices.assignAll(invoices);
    } catch (e) {
      print("Error loading invoices: $e");
      carInvoices.clear();
    }
  }

  Future<void> loadCarsFromSqlite() async {
    try {
      final dbCars = await DataRepository.getVehicles();
      cars.assignAll(dbCars);
      MainCars = cars;
      if (cars.isNotEmpty) {
        selectedCar.value = cars[0];
        if (cars[0].id != null) {
          loadServiceHistory(cars[0].id!);
        }
      } else {
        selectedCar.value = null; // Clear if no cars
      }
      // try {
    } catch (e) {
      print("Error loading cars from SQLite: $e");
    }
    await loadServicesData();
  }

  Future<void> loadServicesData() async {
    try {
      final dbServices = await DataRepository.getServices();
      services.assignAll(dbServices);
    } catch (e) {
      print("Error loading services from SQLite: $e");
    }
  }

  Future<int> addService(Service service) async {
    try {
      int _res = await DataRepository.insertService(service);
      await loadServicesData();
      return _res;
    } catch (e) {
      print("Error adding service: $e");
      return -1;
    }
  }

  Future<void> updateService(Service updatedService) async {
    try {
      // For updates, we usually use updateService if ID exists, or insert if conflict replace strategy
      // But DataRepository has separate update logic for Vehicles, but maybe not for Services?
      // Check DataRepository... It has deleteService and insertService.
      // SqliteHelper.insertService used conflictAlgorithm.replace.
      // ExcelHelper.insertService appends.
      // If we want update, we might need delete then insert for Excel, or implement updateService in Repo.
      // Current DashboardController calls insertService for update.
      // I should update DataRepository to handle updateService or use insertService with logic.
      // But for now replacing SqliteHelper.insertService.
      await DataRepository.updateService(updatedService);
      await loadServicesData();
    } catch (e) {
      print("Error updating service: $e");
    }
  }

  Future<void> toggleServiceStatus(int serviceId) async {
    try {
      final service = services.firstWhereOrNull((s) => s.id == serviceId);
      if (service != null) {
        final updatedService = Service(
          id: service.id,
          nameEn: service.nameEn,
          nameAr: service.nameAr,
          imagePath: service.imagePath,
          category: service.category,
          subServices: service.subServices,
          price: service.price,
          location: service.location,
          isActive: !service.isActive,
        );
        // Same issue: using insertService to update
        await DataRepository.updateService(updatedService);
        await loadServicesData();
      }
    } catch (e) {
      print("Error toggling service status: $e");
    }
  }

  Future<void> deleteService(int serviceId) async {
    try {
      await DataRepository.deleteService(serviceId);
      await loadServicesData();
    } catch (e) {
      print("Error deleting service: $e");
    }
  }

  double get totalDebt {
    return carDebts.values.fold(0.0, (sum, item) => sum + item);
  }

  Future<void> exportDebtsToPdf() async {
    try {
      // Load a font that supports Arabic
      pw.Font? arabicFont;
      final ttf = await fontFromAssetBundle('assets/digital/janna.ttf');

      try {
        arabicFont = ttf;

        // final fontFile = File('assets/digital/janna.ttf');
        // if (await fontFile.exists()) {
        //   final fontData = await fontFile.readAsBytes();
        //   arabicFont = pw.Font.ttf(fontData.buffer.asByteData());
        // }
      } catch (e) {
        print("Error loading system font: $e");
      }

      final pdf = pw.Document();
      final debts = carDebts;
      final carIds = debts.keys.toList();
      final image = await imageFromAssetBundle('assets/images/bg.png');

      pdf.addPage(
        pw.MultiPage(
          textDirection: pw.TextDirection.rtl,
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(20),
          // pageFormat: PdfPageFormat.a4,
          theme: ttf != null ? pw.ThemeData.withFont(base: ttf) : null,
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'debts'.tr,
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        font: ttf,
                      ),
                    ),
                    pw.Image(image, width: 70, height: 70),

                    pw.Text(
                      '${'totalDebt'.tr}: ${totalDebt.toStringAsFixed(2)} JD',
                      style: pw.TextStyle(font: ttf),
                    ),
                  ],
                ),
              ),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  font: ttf,
                ),
                cellStyle: pw.TextStyle(font: ttf),
                headers: ['carDetails'.tr, 'owner'.tr, 'debtAmount'.tr],
                data: carIds.map((id) {
                  final car = cars.firstWhereOrNull((c) => c.id == id);
                  final amount = debts[id]!;
                  return [
                    '${car?.make ?? ""} ${car?.model ?? ""} (${car?.licensePlateNumber ?? ""})',
                    car?.ownerName ?? "---",
                    '${amount.toStringAsFixed(2)} JD',
                  ];
                }).toList(),
              ),
            ];
          },
        ),
      );

      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Debts PDF',
        fileName: 'debts_summary.pdf',
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (outputPath != null) {
        if (!outputPath.toLowerCase().endsWith('.pdf')) outputPath += '.pdf';
        final file = File(outputPath);
        // await file.writeAsBytes(await pdf.save());
        await Printing.sharePdf(
          bytes: await pdf.save(),
          filename: 'diwan_print_${DateTime.now().millisecondsSinceEpoch}.pdf',
        );
        Get.snackbar(
          'Success',
          'PDF saved to: $outputPath',
          duration: const Duration(seconds: 5),
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to generate PDF: $e');
    }
  }

  Future<void> exportDebtsToExcel() async {
    try {
      final excel = Excel.createExcel();
      final Sheet sheet = excel['Sheet1'];
      final debts = carDebts;
      final carIds = debts.keys.toList();

      // Row 1: Headers
      sheet.appendRow([
        TextCellValue('carDetails'.tr),
        TextCellValue('owner'.tr),
        TextCellValue('debtAmount'.tr),
      ]);

      // Data
      for (var id in carIds) {
        final car = cars.firstWhereOrNull((c) => c.id == id);
        final amount = debts[id]!;
        sheet.appendRow([
          TextCellValue(
            '${car?.make ?? ""} ${car?.model ?? ""} (${car?.licensePlateNumber ?? ""})',
          ),
          TextCellValue(car?.ownerName ?? "---"),
          TextCellValue('${amount.toStringAsFixed(2)} JD'),
        ]);
      }

      // Add Summary Row
      sheet.appendRow([
        TextCellValue(''),
        TextCellValue('Total Debt'),
        TextCellValue('${totalDebt.toStringAsFixed(2)} JD'),
      ]);

      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Debts Excel',
        fileName: 'debts_summary.xlsx',
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );

      if (outputPath != null) {
        if (!outputPath.toLowerCase().endsWith('.xlsx')) outputPath += '.xlsx';
        final fileBytes = excel.save();
        if (fileBytes != null) {
          final file = File(outputPath);
          await file.writeAsBytes(fileBytes);
          Get.snackbar(
            'Success',
            'Excel saved to: $outputPath',
            duration: const Duration(seconds: 5),
          );
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to export Excel: $e');
    }
  }

  Future<void> syncSqliteToExcel() async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    try {
      // 1. Fetch all data from SQLite
      final vehicles = await SqliteHelper.getVehicles();
      final services = await SqliteHelper.getServices();
      final records = await SqliteHelper.getServiceRecords();
      final invoices = await SqliteHelper.getInvoices();

      // 2. Clear Excel
      await ExcelHelper.deleteExcelFile();

      // 3. Write all to Excel
      for (var v in vehicles) await ExcelHelper.insertVehicle(v);
      for (var s in services) await ExcelHelper.insertService(s);
      for (var r in records) await ExcelHelper.insertServiceRecord(r);
      for (var i in invoices) await ExcelHelper.insertInvoice(i);

      Get.back(); // Close dialog
      Get.snackbar('Success', 'Data synced from SQLite to Excel successfully.');
    } catch (e) {
      Get.back();
      Get.snackbar('Error', 'Sync failed: $e');
    }
  }

  Future<void> syncExcelToSqlite() async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    try {
      // 1. Fetch all data from Excel
      final vehicles = await ExcelHelper.getVehicles();
      final services = await ExcelHelper.getServices();
      final records = await ExcelHelper.getServiceRecords();
      final invoices = await ExcelHelper.getInvoices();

      // 2. Clear Sqlite
      await SqliteHelper.deleteDatabaseFile();
      await SqliteHelper.reInitialize();

      // 3. Insert all
      for (var v in vehicles) await SqliteHelper.insertVehicle(v);
      for (var s in services) await SqliteHelper.insertService(s);
      for (var r in records) await SqliteHelper.insertServiceRecord(r);
      for (var i in invoices) await SqliteHelper.insertInvoice(i);

      // Reload dashboard data
      await loadCarsFromSqlite();
      await loadAllServiceRecords();

      Get.back();
      Get.snackbar('Success', 'Data synced from Excel to SQLite successfully.');
    } catch (e) {
      Get.back();
      Get.snackbar('Error', 'Sync failed: $e');
    }
  }

  void logout() {
    Get.offAll(() => LoginView(), binding: LoginBinding());
  }
}
