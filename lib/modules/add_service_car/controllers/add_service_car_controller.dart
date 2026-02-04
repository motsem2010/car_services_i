import 'package:get/get.dart';
import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/models/services_record.dart';
import 'package:car_services_i/models/services_model.dart';
import 'package:car_services_i/services_utils/sqlite_helper.dart';
import 'package:car_services_i/modules/main_dashboard/controllers/dashboard_controller.dart';

class AddServiceCarController extends GetxController {
  final VehicleModel car;
  AddServiceCarController(this.car);

  var addedRecords = <ServiceRecord>[].obs;
  var availableServices = <Service>[].obs;

  // Dialog input controllers (reused or created fresh each time)
  // For simplicity, we can handle them in the UI or here.

  @override
  void onInit() {
    super.onInit();
    loadAvailableServices();
  }

  Future<void> loadAvailableServices() async {
    // We can fetch from DB or get from DashboardController if already loaded
    // Fetching from DB ensures freshness
    try {
      var services = await SqliteHelper.getServices();
      availableServices.assignAll(services.where((s) => s.isActive).toList());
    } catch (e) {
      print("Error loading services: $e");
    }
  }

  double get totalCost {
    return addedRecords.fold(0.0, (sum, record) {
      return sum + (double.tryParse(record.cost ?? '0') ?? 0.0);
    });
  }

  void addRecord(ServiceRecord record) {
    addedRecords.add(record);
  }

  void removeRecord(int index) {
    addedRecords.removeAt(index);
  }

  Future<void> saveInvoice() async {
    if (addedRecords.isEmpty) {
      Get.snackbar('Error', 'Please add at least one service');
      return;
    }

    try {
      // Calculate totals
      double totalAmount = 0.0;

      for (var record in addedRecords) {
        totalAmount += double.tryParse(record.cost ?? '0') ?? 0.0;
      }

      // Create invoice data
      final now = DateTime.now();
      final invoiceNumber =
          'INV-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch % 10000}';

      final invoiceData = {
        'Date': now.toString(), // Store full datetime including time
        'Invoice_Number': invoiceNumber,
        'Tax_Number': '', // Can be filled later if needed
        'Total_Amount': totalAmount,
        'Discount_Amount': 0.0, // Can be added later
        'Notes': 'Auto-generated invoice for ${car.make} ${car.model}',
        'Vehicle_ID': car.id,
      };

      // Insert invoice and get its ID
      final invoiceId = await SqliteHelper.insertInvoice(invoiceData);

      // Insert all service records with the invoice ID
      for (var record in addedRecords) {
        record.vehicle_id = car.id;
        record.invoiceId = invoiceId; // Link to the invoice
        await SqliteHelper.insertServiceRecord(record);
      }

      // Refresh global history if dashboard controller is around
      if (Get.isRegistered<DashboardController>()) {
        final dash = Get.find<DashboardController>();
        dash.loadServiceHistory(car.id!);
        dash.loadAllServiceRecords();
      }

      Get.back(); // Close the view
      Get.snackbar('Success', 'Invoice $invoiceNumber saved successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to save invoice: $e');
      print(e);
    }
  }
}
