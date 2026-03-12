import 'package:car_services_i/modules/main_dashboard/controllers/dashboard_controller.dart';
import 'package:car_services_i/services_utils/translation_service.dart';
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
          _buildMenuItem(8, Icons.calendar_month, 'Appointments'),
          _buildMenuItem(9, Icons.assignment, 'Exams'),

          Spacer(),

          // Language Switch
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    'language'.tr,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              TranslationService().changeLocale('ar_SA'),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: TranslationService().isLocaleArabic()
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: TranslationService().isLocaleArabic()
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Center(
                              child: Text(
                                'العربية',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight:
                                      TranslationService().isLocaleArabic()
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: TranslationService().isLocaleArabic()
                                      ? Colors.blue.shade700
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              TranslationService().changeLocale('en_US'),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: !TranslationService().isLocaleArabic()
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: !TranslationService().isLocaleArabic()
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Center(
                              child: Text(
                                'English',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight:
                                      !TranslationService().isLocaleArabic()
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: !TranslationService().isLocaleArabic()
                                      ? Colors.blue.shade700
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Settings & Profile
          Divider(),
          ListTile(
            leading: Icon(Icons.settings, color: Colors.grey),
            title: Text(
              'settings'.tr,
              style: TextStyle(color: Colors.blueGrey),
            ),
            onTap: () => controller.changeTab(7),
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
                Spacer(),
                IconButton(
                  icon: Icon(Icons.logout, color: Colors.red.shade400),
                  onPressed: () => controller.logout(),
                  tooltip: 'logout'.tr,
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
