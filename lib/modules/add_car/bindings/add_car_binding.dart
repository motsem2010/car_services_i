import 'package:car_services_i/modules/add_car/controllers/add_car_controller.dart';
import 'package:get/get.dart';

class AddCarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddCarController>(() => AddCarController());
  }
}
