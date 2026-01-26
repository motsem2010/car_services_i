import 'package:car_services_i/modules/main_dashboard/controllers/dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InvoicingView extends GetView<DashboardController> {
  const InvoicingView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'invoicing'.tr,
        style: TextStyle(fontSize: 24, color: Colors.grey),
      ),
    );
  }
}
