import 'dart:io';
import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/models/services_model.dart';
import 'package:car_services_i/models/services_record.dart';
import 'package:car_services_i/services_utils/sqlite_helper.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';

class DashboardController extends GetxController {
  var selectedTab = 0.obs;
  var searchQuery = ''.obs;

  var cars = <VehicleModel>[].obs;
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
      final records = await SqliteHelper.getServiceRecords();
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
      final invoices = await SqliteHelper.getInvoicesByVehicleId(carId);
      carInvoices.assignAll(invoices);
    } catch (e) {
      print("Error loading invoices: $e");
      carInvoices.clear();
    }
  }

  Future<void> loadCarsFromSqlite() async {
    try {
      final dbCars = await SqliteHelper.getVehicles();
      cars.assignAll(dbCars);
      if (cars.isNotEmpty) {
        selectedCar.value = cars[0];
        if (cars[0].id != null) {
          loadServiceHistory(cars[0].id!);
        }
      } else {
        selectedCar.value = null; // Clear if no cars
      }
    } catch (e) {
      print("Error loading cars from SQLite: $e");
    }
    await loadServicesData();
  }

  Future<void> loadServicesData() async {
    try {
      final dbServices = await SqliteHelper.getServices();
      services.assignAll(dbServices);
    } catch (e) {
      print("Error loading services from SQLite: $e");
    }
  }

  Future<int> addService(Service service) async {
    try {
      int _res = await SqliteHelper.insertService(service);
      await loadServicesData();
      return _res;
    } catch (e) {
      print("Error adding service: $e");
      return -1;
    }
  }

  Future<void> updateService(Service updatedService) async {
    try {
      await SqliteHelper.insertService(
        updatedService,
      ); // insertService handles conflict replace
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
        await SqliteHelper.insertService(updatedService);
        await loadServicesData();
      }
    } catch (e) {
      print("Error toggling service status: $e");
    }
  }

  Future<void> deleteService(int serviceId) async {
    try {
      await SqliteHelper.deleteService(serviceId);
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
      try {
        final fontFile = File('/Library/Fonts/Arial Unicode.ttf');
        if (await fontFile.exists()) {
          final fontData = await fontFile.readAsBytes();
          arabicFont = pw.Font.ttf(fontData.buffer.asByteData());
        }
      } catch (e) {
        print("Error loading system font: $e");
      }

      final pdf = pw.Document();
      final debts = carDebts;
      final carIds = debts.keys.toList();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: arabicFont != null
              ? pw.ThemeData.withFont(base: arabicFont)
              : null,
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
                        font: arabicFont,
                      ),
                    ),
                    pw.Text(
                      '${'totalDebt'.tr}: ${totalDebt.toStringAsFixed(2)} JD',
                      style: pw.TextStyle(font: arabicFont),
                    ),
                  ],
                ),
              ),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  font: arabicFont,
                ),
                cellStyle: pw.TextStyle(font: arabicFont),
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
        await file.writeAsBytes(await pdf.save());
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
}
