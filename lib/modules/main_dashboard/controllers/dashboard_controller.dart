import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/services_utils/sqlite_helper.dart';
import 'package:get/get.dart';
// import 'package:car_services_i/services_utils/sqlite_helper.dart'; // Ensure import

class SubService {
  final String name;
  final bool included;

  SubService({required this.name, required this.included});
}

class Service {
  final String id;
  final String nameEn;
  final String nameAr;
  final String imagePath;
  final String category;
  final List<SubService> subServices;
  final double price;
  final String location;
  final bool isActive;

  Service({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.imagePath,
    required this.category,
    required this.subServices,
    required this.price,
    required this.location,
    required this.isActive,
  });
}

class DashboardController extends GetxController {
  var selectedTab = 0.obs;
  var searchQuery = ''.obs;

  var cars = <VehicleModel>[].obs;
  var selectedCar = Rxn<VehicleModel>();

  var services = <Service>[].obs;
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
  }

  Future<void> loadCarsFromSqlite() async {
    try {
      final dbCars = await SqliteHelper.getVehicles();
      cars.assignAll(dbCars);
      if (cars.isNotEmpty) {
        selectedCar.value = cars[0];
      } else {
        selectedCar.value = null; // Clear if no cars
      }
    } catch (e) {
      print("Error loading cars from SQLite: $e");
    }
    loadServicesData();
  }

  void loadServicesData() {
    services.value = [
      Service(
        id: '1',
        nameEn: 'Full Engine Tune-up',
        nameAr: 'ضبط محرك كامل',
        imagePath: 'assets/images/engine_tune.jpg',
        category: 'Engine & Transmission',
        subServices: [
          SubService(name: 'Spark Plug Replacement', included: true),
          SubService(name: 'Fuel Filter Check', included: true),
        ],
        price: 150.00,
        location: 'Bay 1',
        isActive: true,
      ),
      Service(
        id: '2',
        nameEn: 'Brake Inspection',
        nameAr: 'فحص الفرامل',
        imagePath: 'assets/images/brake_check.jpg',
        category: 'Tires & Brakes',
        subServices: [
          SubService(name: 'Pad Thickness Check', included: true),
          SubService(name: 'Rotor Surface Scan', included: true),
        ],
        price: 45.00,
        location: 'Bay 2',
        isActive: true,
      ),
      Service(
        id: '3',
        nameEn: 'Oil Change Pro',
        nameAr: 'تغيير الزيت الاحترافي',
        imagePath: 'assets/images/oil_change.jpg',
        category: 'Engine & Transmission',
        subServices: [
          SubService(name: 'Premium Synthetic Oil', included: false),
          SubService(name: 'Filter Replacement', included: false),
        ],
        price: 60.00,
        location: 'Bay 3',
        isActive: false,
      ),
      Service(
        id: '4',
        nameEn: 'Tire Rotation',
        nameAr: 'تدوير الإطارات',
        imagePath: 'assets/images/tire_rotation.jpg',
        category: 'Tires & Brakes',
        subServices: [SubService(name: 'Pressure Balancing', included: true)],
        price: 30.00,
        location: 'Bay 4',
        isActive: true,
      ),
    ];
  }

  void addService(Service service) {
    services.add(service);
  }

  void updateService(Service updatedService) {
    final index = services.indexWhere((s) => s.id == updatedService.id);
    if (index != -1) {
      services[index] = updatedService;
      services.refresh();
    }
  }

  void toggleServiceStatus(String serviceId) {
    final index = services.indexWhere((s) => s.id == serviceId);
    if (index != -1) {
      final service = services[index];
      services[index] = Service(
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
      services.refresh();
    }
  }

  void deleteService(String serviceId) {
    services.removeWhere((s) => s.id == serviceId);
  }

  void addCar(VehicleModel car) {
    cars.add(car);
    selectedCar.value = car;
  }
}
