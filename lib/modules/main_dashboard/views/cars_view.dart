import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/modules/add_car/bindings/add_car_binding.dart';
import 'package:car_services_i/modules/add_car/views/add_car_view.dart';
import 'package:car_services_i/modules/add_service_car/views/add_service_car_view.dart';
import 'package:car_services_i/modules/invoice_detail/views/invoice_detail_view.dart';
import 'package:car_services_i/modules/main_dashboard/controllers/dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CarsView extends GetView<DashboardController> {
  const CarsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Middle Panel: Car List
        Container(
          width: 350,
          color: Colors.grey[50], // Slightly off-white
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              _buildSearchBar(),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'recentCars'.tr,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${controller.cars.length} Active',
                      style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              // if (controller.cars.length > 0)
              Expanded(
                child: Obx(
                  () => ListView.builder(
                    itemCount: controller.cars.length,
                    itemBuilder: (context, index) {
                      return _buildCarCard(controller.cars[index]);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        // Right Panel: Details
        Expanded(
          child: Container(
            color: Colors.white,
            child: Obx(() {
              if (controller.selectedCar.value == null) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          Get.to(() => AddCarView());
                        },
                        icon: Icon(Icons.add),
                        label: Text('newIntake'.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      Text("Select a car to view details"),
                    ],
                  ),
                );
              }
              return _buildCarDetails(controller.selectedCar.value!);
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Column(
      children: [
        TextField(
          onChanged: (val) {
            controller.searchQuery.value = val;
            if (val.trim().isEmpty) {
              controller.cars.value = controller.MainCars;
              return;
            }
            controller.cars.value = controller.MainCars.where(
              (e) =>
                  ((e.ownerName ?? ' ').toLowerCase().contains(
                    val.toLowerCase(),
                  ) ||
                  (e.model ?? ' ').toLowerCase().contains(val.toLowerCase()) ||
                  (e.vinNumber ?? ' ').toLowerCase().contains(
                    val.toLowerCase(),
                  ) ||
                  (e.licensePlateNumber ?? ' ').contains(val)),
            ).toList().obs;
            // controller.update();
          },
          decoration: InputDecoration(
            hintText: 'searchPlaceholder'.tr,
            prefixIcon: Icon(Icons.search, color: Colors.grey),
            filled: true,
            fillColor: Colors.grey[200],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.symmetric(vertical: 0),
          ),
        ),
        SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Get.to(() => const AddCarView(), binding: AddCarBinding());
            },
            icon: Icon(Icons.add),
            label: Text('newIntake'.tr),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCarCard(VehicleModel car) {
    return Obx(() {
      final isSelected = controller.selectedCar.value?.id == car.id;
      return GestureDetector(
        onTap: () => controller.selectCar(car),
        child: Container(
          margin: EdgeInsets.only(bottom: 15),
          padding: EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.transparent,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.asset(
                      car.imagePath ?? '',
                      errorBuilder: (_, __, ___) => Icon(Icons.directions_car),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${car.make} ${car.model}",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          car.licensePlateNumber ?? '',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusTag(car.status ?? ''),
                ],
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Owner: ${car.ownerName ?? 'Unknown'}",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    car.timeText ?? '',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildStatusTag(String status) {
    Color color = Colors.grey;
    Color textColor = Colors.white;
    String textKey = 'activeTag';
    if (status.toLowerCase() == 'active') {
      color = Colors.green;
      textColor = Colors.white;
      textKey = 'Active';
    }
    if (status == 'IN SERVICE') {
      color = Colors.orange.shade100;
      textColor = Colors.orange;
      textKey = 'inServiceTag';
    } else if (status == 'READY') {
      color = Colors.green.shade100;
      textColor = Colors.green;
      textKey = 'readyTag';
    } else if (status == 'DEBT PENDING') {
      color = Colors.red.shade100;
      textColor = Colors.red;
      textKey = 'debtPendingTag';
    } else if (status == 'COMPLETED') {
      color = Colors.grey.shade300;
      textColor = Colors.black54;
      textKey = 'completedTag';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        textKey.tr,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCarDetails(VehicleModel car) {
    return Column(
      children: [
        // Tabs Header
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Row(
            children: [
              _buildDetailTab('vehicleInfo'.tr, true, Icons.info_outline),
              _buildDetailTab('serviceHistory'.tr, false, Icons.history),
              _buildDetailTab('appointments'.tr, false, Icons.calendar_today),
              Spacer(),
              ElevatedButton.icon(
                onPressed: () {
                  Get.to(() => const AddCarView(), binding: AddCarBinding());
                },
                icon: Icon(Icons.add),
                label: Text('newIntake'.tr),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'generalInfo'.tr,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Get.to(
                          () => const AddCarView(),
                          binding: AddCarBinding(),
                          arguments: car,
                        );
                      },
                      icon: Icon(Icons.edit, size: 16),
                      label: Text('editDetails'.tr),
                    ),
                  ],
                ),
                SizedBox(height: 20),

                // Info Grid
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 4,
                  childAspectRatio: 2.5,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  physics: NeverScrollableScrollPhysics(),
                  children: [
                    _buildInfoItem(
                      'brandModel'.tr,
                      "${car.make} ${car.model} ${car.id}",
                    ),
                    _buildInfoItem(
                      'licensePlate'.tr,
                      car.licensePlateNumber ?? '',
                    ),
                    _buildInfoItem(
                      'wpOwnerName'.tr,
                      car.ownerName ?? 'Unknown',
                    ), // Using existing 'wpOwnerName' key for Owner Name
                    _buildInfoItem(
                      'manufacturingYear'.tr,
                      car.manufacturingYear ?? '',
                    ),
                    _buildInfoItem('engineType'.tr, car.engineType ?? ''),
                    _buildInfoItem(
                      'lastServiceDate'.tr,
                      car.lastServiceDate ?? '',
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Text(
                  'vinNumber'.tr,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  car.vinNumber ?? '',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),

                SizedBox(height: 40),
                Text(
                  'upcomingMaintenance'.tr,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildMaintenanceCard(
                        Icons.oil_barrel,
                        'oilChange'.tr,
                        'recommendedMiles'.tr,
                        Colors.orange.shade50,
                        Colors.orange,
                      ),
                    ),
                    SizedBox(width: 20),
                    Expanded(
                      child: _buildMaintenanceCard(
                        Icons.car_repair,
                        'brakeInspection'.tr,
                        'scheduledVisit'.tr,
                        Colors.blue.shade50,
                        Colors.blue,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'serviceHistory'.tr,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {},
                          icon: Icon(Icons.filter_list),
                          label: Text('Filter History'),
                        ),
                        SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () {
                            Get.to(() => AddServiceCarView(car: car));
                          },
                          icon: Icon(Icons.add),
                          label: Text('New Service'),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 20),
                // History Table Header
                _buildInvoiceHistoryHeader(),
                Divider(),
                // Display invoices from database
                Obx(() {
                  if (controller.carInvoices.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: Text("No invoices recorded")),
                    );
                  }
                  return Column(
                    children: controller.carInvoices
                        .map((invoice) => _buildInvoiceRow(invoice))
                        .toList(),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailTab(String title, bool isActive, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 15),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isActive ? Colors.blue : Colors.transparent,
            width: 2,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: isActive ? Colors.blue : Colors.grey),
          SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              color: isActive ? Colors.blue : Colors.grey,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.grey,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildMaintenanceCard(
    IconData icon,
    String title,
    String sub,
    Color bgColor,
    Color iconColor,
  ) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iconColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 30),
          SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: iconColor, fontWeight: FontWeight.bold),
              ),
              Text(
                sub,
                style: TextStyle(
                  color: iconColor.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceHistoryHeader() {
    TextStyle style = TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 10,
      color: Colors.grey,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text('DATE', style: style)),
          Expanded(flex: 2, child: Text('INVOICE #', style: style)),
          Expanded(flex: 2, child: Text('TOTAL', style: style)),
          Expanded(flex: 2, child: Text('DISCOUNT', style: style)),
          Expanded(flex: 2, child: Text('FINAL AMOUNT', style: style)),
          Expanded(flex: 1, child: Text('ACTION', style: style)),
        ],
      ),
    );
  }

  Widget _buildInvoiceRow(Map<String, dynamic> invoice) {
    double totalAmount = invoice['Total_Amount']?.toDouble() ?? 0.0;
    double discountAmount = invoice['Discount_Amount']?.toDouble() ?? 0.0;
    double finalAmount = totalAmount - discountAmount;

    return InkWell(
      onTap: () {
        Get.to(() => InvoiceDetailView(invoice: invoice));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                invoice['Date'] ?? '',
                style: TextStyle(fontSize: 14),
              ),
            ),
            Expanded(
              flex: 2,
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      invoice['Invoice_Number'] ?? '',
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                '${totalAmount.toStringAsFixed(2)} JD',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                '${discountAmount.toStringAsFixed(2)} JD',
                style: TextStyle(
                  fontSize: 14,
                  color: discountAmount > 0 ? Colors.orange : Colors.grey,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                '${finalAmount.toStringAsFixed(2)} JD',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: IconButton(
                icon: Icon(Icons.visibility, size: 18, color: Colors.blue),
                onPressed: () {
                  Get.to(() => InvoiceDetailView(invoice: invoice));
                },
                tooltip: 'View Invoice',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
