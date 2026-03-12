import 'package:get/get.dart';
import 'package:car_services_i/modules/main_dashboard/controllers/dashboard_controller.dart';
import 'package:car_services_i/modules/main_dashboard/controllers/appointments_controller.dart';
import 'package:car_services_i/modules/exams/hw_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());
    Get.lazyPut<AppointmentsController>(() => AppointmentsController());
    Get.lazyPut<HwController>(() => HwController());
  }
}
