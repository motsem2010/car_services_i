import 'package:car_services_i/modules/main_dashboard/controllers/dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DebtsView extends GetView<DashboardController> {
  const DebtsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'debts'.tr,
        style: TextStyle(fontSize: 24, color: Colors.grey),
      ),
    );
  }
}
