import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/models/services_model.dart';
import 'package:car_services_i/services_utils/sqlite_helper.dart';
import 'package:car_services_i/models/services_record.dart';
import 'package:get/get.dart';
// import 'package:car_services_i/services_utils/sqlite_helper.dart'; // Ensure import

class DashboardController extends GetxController {
  var selectedTab = 0.obs;
  var searchQuery = ''.obs;

  var cars = <VehicleModel>[].obs;
  var selectedCar = Rxn<VehicleModel>();

  var services = <Service>[].obs;
  var carServiceHistory = <ServiceRecord>[].obs;
  var selectedCategory = 'allServices'.obs;
  var serviceSearchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadCarsFromSqlite();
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
      final history = await SqliteHelper.getServiceRecordsByVehicleId(carId);
      carServiceHistory.assignAll(history);
    } catch (e) {
      print("Error loading service history: $e");
      carServiceHistory.clear();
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

  void addCar(VehicleModel car) {
    cars.add(car);
    selectedCar.value = car;
  }
}
