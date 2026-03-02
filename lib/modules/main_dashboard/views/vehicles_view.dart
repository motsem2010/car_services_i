import 'package:car_services_i/modules/main_dashboard/controllers/vehicles_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VehiclesView extends StatelessWidget {
  final VehiclesController controller = Get.put(VehiclesController());

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Access Database Vehicles',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              ElevatedButton.icon(
                onPressed: controller.loadVehicles,
                icon: Icon(Icons.refresh),
                label: Text('Refresh'),
              ),
              SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: controller.connectToMYSQLDb,
                icon: Icon(Icons.link),
                label: Text('Connect DB'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(child: CircularProgressIndicator());
              }

              if (controller.vehicles.isEmpty) {
                return Center(
                  child: Text('No vehicles found in Access Database.'),
                );
              }

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Make')),
                      DataColumn(label: Text('Model')),
                      DataColumn(label: Text('Year')),
                      DataColumn(label: Text('Color')),
                      DataColumn(label: Text('License Plate')),
                      DataColumn(label: Text('VIN')),
                      DataColumn(label: Text('Purchase Price')),
                    ],
                    rows: controller.vehicles.map((v) {
                      return DataRow(
                        cells: [
                          DataCell(Text(v.id?.toString() ?? '')),
                          DataCell(Text(v.make ?? '')),
                          DataCell(Text(v.model ?? '')),
                          DataCell(Text(v.year?.toString() ?? '')),
                          DataCell(Text(v.color ?? '')),
                          DataCell(Text(v.licensePlateNumber ?? '')),
                          DataCell(Text(v.vinNumber ?? '')),
                          DataCell(
                            Text(v.purchasePrice?.toStringAsFixed(2) ?? ''),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
