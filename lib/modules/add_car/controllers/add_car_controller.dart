import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/modules/main_dashboard/controllers/dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class AddCarController extends GetxController {
  final DashboardController dashboardController =
      Get.find<DashboardController>();

  // Text Controllers
  final ownerNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final modelController = TextEditingController();
  final vinController = TextEditingController();
  final licensePlateController = TextEditingController();
  final odometerController = TextEditingController();
  final insuranceController = TextEditingController();

  // Dropdown Selections
  final selectedBrand = Rxn<String>();
  final selectedYear = Rxn<String>();
  final selectedEngineType = Rxn<String>();
  final selectedColor = Rxn<String>();

  // Dropdown Data
  final brandList = [
    'Audi',
    'Bentley',
    'BMW',
    'Chevrolet',
    'Ferrari',
    'Ford',
    'Honda',
    'Hyundai',
    'Jaguar',
    'Kia',
    'Lamborghini',
    'Land Rover',
    'Lexus',
    'Maserati',
    'Mazda',
    'Mercedes',
    'Nissan',
    'Porsche',
    'Rolls-Royce',
    'Subaru',
    'Tesla',
    'Toyota',
    'Volkswagen',
  ];

  final yearList = List.generate(
    50,
    (index) => (DateTime.now().year - index).toString(),
  );

  final engineTypeList = [
    'Gasoline',
    'Diesel',
    'Hybrid',
    'Electric',
    'Plug-in Hybrid',
  ];

  final colorList = [
    'White',
    'Black',
    'Silver',
    'Gray',
    'Red',
    'Blue',
    'Brown',
    'Green',
    'Beige',
    'Gold',
  ];

  // Image Selection
  final selectedImagePath = Rxn<String>();
  final ImagePicker _picker = ImagePicker();

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      selectedImagePath.value = image.path;
    }
  }

  void registerVehicle() {
    if (ownerNameController.text.isEmpty ||
        selectedBrand.value == null ||
        modelController.text.isEmpty ||
        licensePlateController.text.isEmpty) {
      Get.snackbar(
        'error'.tr,
        'fillRequiredFields'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return;
    }

    final newCar = VehicleModel(
      id: DateTime.now().millisecondsSinceEpoch, // Mock ID
      make: selectedBrand.value!,
      model: modelController.text,
      licensePlateNumber: licensePlateController.text,
      ownerName: ownerNameController.text,
      status: 'ACTIVE', // Default status
      imagePath: selectedImagePath.value ?? 'assets/images/placeholder_car.png',
      timeText: 'Just now',
      manufacturingYear: selectedYear.value ?? '',
      engineType: selectedEngineType.value ?? '',
      lastServiceDate: 'Never',
      vinNumber: vinController.text,
      serviceHistory: [],
    );

    dashboardController.addCar(newCar);
    Get.back();
    Get.snackbar(
      'success'.tr,
      'vehicleRegisteredSuccess'.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withOpacity(0.1),
      colorText: Colors.green,
    );
  }

  @override
  void onClose() {
    ownerNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    modelController.dispose();
    vinController.dispose();
    licensePlateController.dispose();
    odometerController.dispose();
    insuranceController.dispose();
    super.onClose();
  }
}
