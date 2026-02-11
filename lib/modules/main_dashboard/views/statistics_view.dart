import 'package:car_services_i/modules/main_dashboard/controllers/dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:d_chart/d_chart.dart';

class StatisticsView extends GetView<DashboardController> {
  const StatisticsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildQuickStats(),
            const SizedBox(height: 32),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 1000) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: _buildFinancialChart()),
                      const SizedBox(width: 24),
                      Expanded(flex: 2, child: _buildServicePopularity()),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      _buildFinancialChart(),
                      const SizedBox(height: 24),
                      _buildServicePopularity(),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 32),
            _buildVehicleInsights(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'statistics'.tr,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
            letterSpacing: -0.5,
          ),
        ),
        Text(
          'workshopPerformance'.tr,
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildQuickStats() {
    return Obx(() {
      final totalPaid = controller.totalIncome;
      final totalDebt = controller.totalDebt;
      final totalCars = controller.cars.length;
      final totalTurnover = totalPaid + totalDebt;

      return GridView.count(
        crossAxisCount: Get.width > 1200 ? 4 : (Get.width > 600 ? 2 : 1),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: 2.5,
        children: [
          _buildStatCard(
            title: 'totalIncome'.tr,
            value: '${totalPaid.toStringAsFixed(2)} JD',
            icon: Icons.account_balance_wallet_rounded,
            color: const Color(0xFF10B981),
            subtitle: 'successfullyCollected'.tr,
          ),
          _buildStatCard(
            title: 'totalDebt'.tr,
            value: '${totalDebt.toStringAsFixed(2)} JD',
            icon: Icons.money_off_rounded,
            color: Colors.orange,
            subtitle: 'pendingPayments'.tr,
          ),
          _buildStatCard(
            title: 'totalRevenue'.tr,
            value: '${totalTurnover.toStringAsFixed(2)} JD',
            icon: Icons.insights_rounded,
            color: Colors.indigo,
            subtitle: 'overall'.tr,
          ),
          _buildStatCard(
            title: 'totalVehicles'.tr,
            value: totalCars.toString(),
            icon: Icons.directions_car_rounded,
            color: Colors.blue,
            subtitle: 'registeredInSystem'.tr,
          ),
        ],
      );
    });
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialChart() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'incomeVsDebt'.tr,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'overall'.tr,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          SizedBox(
            height: 300,
            child: Obx(() {
              if (controller.allServiceRecords.isEmpty) {
                return const Center(child: Text('No data available'));
              }

              final paid = controller.totalIncome;
              final debt = controller.totalDebt;

              return DChartBarCustom(
                showDomainLine: true,
                showMeasureLine: true,
                showDomainLabel: true,
                showMeasureLabel: true,
                spaceBetweenItem: 40,
                radiusBar: const BorderRadius.vertical(top: Radius.circular(8)),
                listData: [
                  DChartBarDataCustom(
                    value: paid,
                    label: 'Paid',
                    color: const Color(0xFF10B981),
                  ),
                  DChartBarDataCustom(
                    value: debt,
                    label: 'Debt',
                    color: Colors.orange.shade400,
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildServicePopularity() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'popularServices'.tr,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 24),
          Obx(() {
            final popularity = controller.servicePopularity;
            if (popularity.isEmpty) {
              return const Center(child: Text('No service history'));
            }

            final sortedEntries = popularity.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value));

            return Column(
              children: sortedEntries.take(6).map((entry) {
                final service = controller.services.firstWhereOrNull(
                  (s) => s.id == entry.key,
                );
                final name = Get.locale?.languageCode == 'ar'
                    ? (service?.nameAr ?? 'خدمة مجهولة')
                    : (service?.nameEn ?? 'Unknown Service');

                final maxCount = sortedEntries.isNotEmpty
                    ? sortedEntries.first.value
                    : 1;
                final percentage = maxCount > 0 ? entry.value / maxCount : 0.0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF334155),
                            ),
                          ),
                          Text(
                            '${entry.value} ${'times'.tr}',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Stack(
                        children: [
                          Container(
                            height: 8,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: percentage,
                            child: Container(
                              height: 8,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.blue.shade400,
                                    Colors.blue.shade600,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildVehicleInsights() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'vehicleStatusDistribution'.tr,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 24),
          Obx(() {
            final counts = controller.carStatusCounts;
            if (counts.isEmpty) {
              return const Center(child: Text('No vehicle data available'));
            }

            return Wrap(
              spacing: 20,
              runSpacing: 20,
              children: counts.entries.map((entry) {
                return Container(
                  constraints: const BoxConstraints(minWidth: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Column(
                    children: [
                      Text(
                        entry.key.toUpperCase(),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.value.toString(),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }
}
