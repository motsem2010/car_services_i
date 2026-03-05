import 'package:car_services_i/modules/main_dashboard/controllers/sqlite_vehicles_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SqliteVehiclesView extends StatelessWidget {
  final SqliteVehiclesController controller = Get.put(
    SqliteVehiclesController(),
  );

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
                'SQLite Vehicles (Portable)',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: controller.addMockData,
                    icon: Icon(Icons.add),
                    label: Text('Add 3 Mock Cars'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: controller.addMockServices,
                    icon: Icon(Icons.build),
                    label: Text('Add 3 Mock Services'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: controller.addMockDataLive,
                    icon: Icon(Icons.cloud_upload),
                    label: Text('Live: Add 2 Cars'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: controller.addMockServicesLive,
                    icon: Icon(Icons.cloud_upload),
                    label: Text('Live: Add 2 Services'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple.shade600,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: controller.loadVehicles,
                    icon: Icon(Icons.refresh),
                    label: Text('Refresh'),
                  ),
                ],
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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('No vehicles found in SQLite Database.'),
                      SizedBox(height: 10),
                      Text('Click "Add 3 Mock Cars" to test.'),
                    ],
                  ),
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
