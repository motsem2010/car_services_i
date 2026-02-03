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
    if (addedRecords.isEmpty) return;

    try {
      for (var record in addedRecords) {
        // Ensure vehicle ID is set
        record.vehicle_id = car.id;
        // Ensure user ID if needed (skipping for now as we don't have auth context passed easily)
        // record.user_id = ...

        await SqliteHelper.insertServiceRecord(record);
      }

      // Refresh global history if dashboard controller is around
      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().loadServiceHistory(car.id!);
      }

      Get.back(); // Close the view
      Get.snackbar('Success', 'Invoice saved successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to save invoice: $e');
      print(e);
    }
  }
}
