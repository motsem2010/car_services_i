import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/services_utils/sqlite_helper.dart';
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
    'BAIC',
    'Bentley',
    'BMW',
    'BYD',
    'Changan',
    'Chery',
    'Chevrolet',
    'Dongfeng',
    'FAW',
    'Ferrari',
    'Ford',
    'GAC',
    'Geely',
    'Great Wall',
    'Haval',
    'Honda',
    'Hongqi',
    'Hyundai',
    'JAC',
    'Jaguar',
    'Jetour',
    'Kia',
    'Lamborghini',
    'Land Rover',
    'Lexus',
    'Lynk & Co',
    'Maserati',
    'Mazda',
    'Mercedes',
    'MG',
    'NIO',
    'Nissan',
    'Porsche',
    'Rolls-Royce',
    'Subaru',
    'Tesla',
    'Toyota',
    'Volkswagen',
    'XPeng',
    'Zeekr',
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

  var isEditing = false.obs;
  int? editingCarId;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is VehicleModel) {
      isEditing.value = true;
      final VehicleModel car = Get.arguments;
      editingCarId = car.id;
      ownerNameController.text = car.ownerName ?? '';
      emailController.text = car.ownerEmail ?? '';
      phoneController.text = car.ownerPhone ?? '';
      insuranceController.text = car.insuranceCompany ?? '';
      modelController.text = car.model ?? '';
      licensePlateController.text = car.licensePlateNumber ?? '';
      vinController.text = car.vinNumber ?? '';
      odometerController.text =
          car.odometerReading?.toString() ??
          car.purchaseMileage?.toString() ??
          '';

      // Handle dropdowns (ensure value exists in list or add handling)
      if (brandList.contains(car.make)) selectedBrand.value = car.make;
      if (yearList.contains(car.manufacturingYear))
        selectedYear.value = car.manufacturingYear;
      if (engineTypeList.contains(car.engineType))
        selectedEngineType.value = car.engineType;
      if (colorList.contains(car.color)) selectedColor.value = car.color;

      selectedImagePath.value = car.imagePath;
    }
  }

  Future<void> registerVehicle() async {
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

    final car = VehicleModel(
      id: isEditing.value ? editingCarId : null,

      //  DateTime.now().millisecondsSinceEpoch,
      make: selectedBrand.value!,
      model: modelController.text,
      licensePlateNumber: licensePlateController.text,
      ownerName: ownerNameController.text,
      ownerEmail: emailController.text,
      ownerPhone: phoneController.text,
      insuranceCompany: insuranceController.text,
      status: 'ACTIVE', // Default status
      imagePath: selectedImagePath.value ?? 'assets/images/placeholder_car.png',
      timeText: 'Just now',
      manufacturingYear: selectedYear.value ?? '',
      engineType: selectedEngineType.value ?? '',
      lastServiceDate: 'Never',
      vinNumber: vinController.text,
      purchaseMileage: int.tryParse(odometerController.text),
      odometerReading: int.tryParse(odometerController.text),
      color: selectedColor.value ?? '',
      // serviceHistory: [],
      // Preserve other fields if needed or load full object
    );

    if (isEditing.value) {
      await SqliteHelper.updateVehicle(car);
    } else {
      await SqliteHelper.insertVehicle(car);
    }

    await dashboardController.loadCarsFromSqlite(); // Refresh the list
    Get.back(); // Close the page

    Get.snackbar(
      isEditing.value ? 'Success' : 'success'.tr,
      isEditing.value
          ? 'Vehicle updated successfully'
          : 'vehicleRegisteredSuccess'.tr,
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
