import 'package:car_services_i/modules/main_dashboard/controllers/dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Sidebar extends GetView<DashboardController> {
  const Sidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: Colors.white,
      child: Column(
        children: [
          // Logo Area
          Container(
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(Icons.directions_car, color: Colors.blue, size: 30),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'dashboardTitle'.tr,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'dashboardSubtitle'.tr,
                      style: TextStyle(color: Colors.grey, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 20),

          _buildMenuItem(0, Icons.directions_car_filled, 'cars'.tr),
          _buildMenuItem(1, Icons.handyman, 'services'.tr),
          _buildMenuItem(2, Icons.wallet, 'debts'.tr),
          _buildMenuItem(3, Icons.bar_chart, 'statistics'.tr),
          _buildMenuItem(4, Icons.receipt_long, 'invoicing'.tr),
          _buildMenuItem(5, Icons.table_chart, 'Access Vehicles'),
          _buildMenuItem(6, Icons.storage, 'Portable DB'),

          Spacer(),

          // Settings & Profile
          Divider(),
          ListTile(
            leading: Icon(Icons.settings, color: Colors.grey),
            title: Text('Settings', style: TextStyle(color: Colors.blueGrey)),
            onTap: () {},
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.grey.shade300,
                  child: Icon(Icons.person),
                ),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Alex Rivera',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Manager',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(int index, IconData icon, String title) {
    return Obx(() {
      final isSelected = controller.selectedTab.value == index;
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade50 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListTile(
          leading: Icon(
            icon,
            color: isSelected ? Colors.blue : Colors.blueGrey,
          ),
          title: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.blue : Colors.blueGrey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          onTap: () => controller.changeTab(index),
        ),
      );
    });
  }
}
