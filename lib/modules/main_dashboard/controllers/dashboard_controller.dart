import 'package:get/get.dart';

class Car {
  final String id;
  final String brand;
  final String model;
  final String licensePlate;
  final String ownerName;
  final String
  status; // 'Active', 'In Service', 'Ready', 'Debt Pending', 'Completed'
  final String imagePath;
  final String timeText; // e.g., "2h ago"
  final String manufacturingYear;
  final String engineType;
  final String lastServiceDate;
  final String vinNumber;
  final List<ServiceRecord> serviceHistory;

  Car({
    required this.id,
    required this.brand,
    required this.model,
    required this.licensePlate,
    required this.ownerName,
    required this.status,
    required this.imagePath,
    required this.timeText,
    required this.manufacturingYear,
    required this.engineType,
    required this.lastServiceDate,
    required this.vinNumber,
    required this.serviceHistory,
  });
}

class ServiceRecord {
  final String date;
  final String type;
  final String cost;
  final String paid;
  final String debt;
  final List<String> tags;

  ServiceRecord({
    required this.date,
    required this.type,
    required this.cost,
    required this.paid,
    required this.debt,
    required this.tags,
  });
}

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

  var cars = <Car>[].obs;
  var selectedCar = Rxn<Car>();

  var services = <Service>[].obs;
  var selectedCategory = 'All Services'.obs;
  var serviceSearchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadMockData();
  }

  void changeTab(int index) {
    selectedTab.value = index;
  }

  void selectCar(Car car) {
    selectedCar.value = car;
  }

  void loadMockData() {
    cars.value = [
      Car(
        id: '1',
        brand: 'Toyota',
        model: 'Camry',
        licensePlate: 'ABC-1234',
        ownerName: 'John Doe',
        status: 'IN SERVICE',
        imagePath: 'assets/images/camry.png',
        timeText: '2h ago',
        manufacturingYear: '2021',
        engineType: '2.0L Turbo Hybrid',
        lastServiceDate: 'Oct 12, 2023',
        vinNumber: '1HTMM2640AL123456',
        serviceHistory: [
          ServiceRecord(
            date: "Oct 12, 2023",
            type: "Oil Change",
            cost: "\$120.00",
            paid: "\$120.00",
            debt: "\$0.00",
            tags: ['Oil', 'Filter'],
          ),
        ],
      ),
      Car(
        id: '2',
        brand: 'Honda',
        model: 'Civic',
        licensePlate: 'XYZ-5678',
        ownerName: 'Jane Smith',
        status: 'READY',
        imagePath: 'assets/images/civic.png',
        timeText: '5h ago',
        manufacturingYear: '2020',
        engineType: '1.5L Turbo',
        lastServiceDate: 'Sep 20, 2023',
        vinNumber: '1HGFC74382L09876',
        serviceHistory: [],
      ),
      Car(
        id: '3',
        brand: 'Ford',
        model: 'F-150',
        licensePlate: 'TRK-9012',
        ownerName: 'Mike Ross',
        status: 'DEBT PENDING',
        imagePath: 'assets/images/f150.png',
        timeText: 'Yesterday',
        manufacturingYear: '2019',
        engineType: '5.0L V8',
        lastServiceDate: 'Aug 15, 2023',
        vinNumber: '1FTFW1E52KFA45678',
        serviceHistory: [],
      ),
      Car(
        id: '4',
        brand: 'Tesla',
        model: 'Model 3',
        licensePlate: 'EV-4422',
        ownerName: 'Sarah Connor',
        status: 'COMPLETED',
        imagePath: 'assets/images/tesla.png',
        timeText: '2 days ago',
        manufacturingYear: '2022',
        engineType: 'Electric',
        lastServiceDate: 'Nov 01, 2023',
        vinNumber: '5YJ3E1EA1JF123456',
        serviceHistory: [],
      ),
    ];
    if (cars.isNotEmpty) {
      selectedCar.value = cars[0];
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

  void addCar(Car car) {
    cars.add(car);
    selectedCar.value = car;
  }
}
