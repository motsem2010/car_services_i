import 'package:car_services_i/modules/main_dashboard/controllers/dashboard_controller.dart';
import 'package:car_services_i/modules/main_dashboard/views/appointments_view.dart';
import 'package:car_services_i/modules/main_dashboard/views/cars_view.dart';
import 'package:car_services_i/modules/main_dashboard/views/debts_view.dart';
import 'package:car_services_i/modules/main_dashboard/views/invoicing_view.dart';
import 'package:car_services_i/modules/main_dashboard/views/services_view.dart';
import 'package:car_services_i/modules/main_dashboard/views/sidebar.dart';
import 'package:car_services_i/modules/main_dashboard/views/statistics_view.dart';
import 'package:car_services_i/modules/main_dashboard/views/vehicles_view.dart';
import 'package:car_services_i/modules/main_dashboard/views/sqlite_vehicles_view.dart';
import 'package:car_services_i/modules/main_dashboard/views/settings_view.dart';
import 'package:car_services_i/modules/exams/hw_view.dart';
import 'package:car_services_i/services_utils/translation_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TranslationService().isLocaleArabic()
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Scaffold(
        body: Row(
          children: [
            Sidebar(),
            Expanded(
              child: Obx(() {
                switch (controller.selectedTab.value) {
                  case 0:
                    return CarsView();
                  case 1:
                    return ServicesView();
                  case 2:
                    return DebtsView();
                  case 3:
                    return StatisticsView();
                  case 4:
                    return InvoicingView();
                  case 5:
                    return VehiclesView();
                  case 6:
                    return SqliteVehiclesView();
                  case 7:
                    return SettingsView();
                  case 8:
                    return AppointmentsView();
                  case 9:
                    return HwView();
                  default:
                    return CarsView();
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}
