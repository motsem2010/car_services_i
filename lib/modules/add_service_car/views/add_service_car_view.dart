import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_services_i/modules/add_service_car/controllers/add_service_car_controller.dart';
import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/models/services_record.dart';
import 'package:car_services_i/models/services_model.dart';
import 'package:path/path.dart';

class AddServiceCarView extends StatelessWidget {
  final VehicleModel car;
  const AddServiceCarView({Key? key, required this.car}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Inject controller for this specific car instance
    // Check if registered or put fresh
    final AddServiceCarController controller = Get.put(
      AddServiceCarController(car),
      tag: car.id.toString(),
    );

    return Scaffold(
      appBar: AppBar(title: Text('newServiceInvoice'.tr), centerTitle: false),
      body: Column(
        children: [
          // Header Info
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Row(
              children: [
                Icon(Icons.directions_car, color: Colors.blue),
                SizedBox(width: 10),
                Text(
                  "${car.make} ${car.model} (${car.licensePlateNumber})",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),

          // List of added records
          Expanded(
            child: Obx(() {
              if (controller.addedRecords.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 64,
                        color: Colors.grey[300],
                      ),
                      SizedBox(height: 10),
                      Text(
                        "No services added yet",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                itemCount: controller.addedRecords.length,
                padding: EdgeInsets.all(16),
                itemBuilder: (context, index) {
                  final record = controller.addedRecords[index];
                  return Card(
                    elevation: 2,
                    margin: EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text((index + 1).toString()),
                        backgroundColor: Colors.blue.shade50,
                        foregroundColor: Colors.blue,
                      ),
                      title: Text(record.type ?? 'Service'),
                      subtitle: Text(
                        "Paid: ${record.paid} | Debt: ${record.debt}",
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "${record.cost} \$",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => controller.removeRecord(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),

          // Total and Actions
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  offset: Offset(0, -2),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Total Amount:", style: TextStyle(fontSize: 16)),
                    Obx(
                      () => Text(
                        "${controller.totalCost.toStringAsFixed(2)} \$",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _showAddServiceDialog(context, controller),
                        icon: Icon(Icons.add),
                        label: Text("Add Service"),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      flex: 1,
                      child: ElevatedButton.icon(
                        onPressed: () => controller.saveInvoice(),
                        icon: Icon(Icons.save),
                        label: Text("Save Invoice"),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    Spacer(flex: 2),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddServiceDialog(
    BuildContext context,
    AddServiceCarController controller,
  ) {
    Service? selectedService;
    final costController = TextEditingController();
    final paidController = TextEditingController();
    final debtController = TextEditingController();

    // Helper to update debt
    void updateDebt() {
      double cost = double.tryParse(costController.text) ?? 0;
      double paid = double.tryParse(paidController.text) ?? 0;
      debtController.text = (cost - paid).toStringAsFixed(2);
    }

    costController.addListener(updateDebt);
    paidController.addListener(updateDebt);

    Get.dialog(
      AlertDialog(
        title: Text("Add Service Item"),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Service Dropdown
                Obx(
                  () => DropdownButtonFormField<Service>(
                    decoration: InputDecoration(
                      labelText: "Select Service",
                      border: OutlineInputBorder(),
                    ),
                    items: controller.availableServices.map((s) {
                      return DropdownMenuItem(value: s, child: Text(s.nameEn));
                    }).toList(),
                    onChanged: (val) {
                      selectedService = val;
                      if (val != null) {
                        costController.text = val.price.toString();
                      }
                    },
                  ),
                ),
                SizedBox(height: 16),

                // Cost
                TextField(
                  controller: costController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Cost",
                    border: OutlineInputBorder(),
                    suffixText: "JD",
                  ),
                ),
                SizedBox(height: 16),

                // Paid
                TextField(
                  controller: paidController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Paid".tr,
                    border: OutlineInputBorder(),
                    suffixText: "JD",
                  ),
                ),
                SizedBox(height: 16),

                // Debt
                TextField(
                  controller: debtController,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: "Debt".tr,
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100],
                    suffixText: "JD",
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (selectedService == null) {
                Get.snackbar("Error", "Please select a service");
                return;
              }

              final record = ServiceRecord(
                date: DateTime.now().toString().split(' ')[0],
                type: selectedService!.nameEn,
                cost: costController.text,
                paid: paidController.text,
                debt: debtController.text,
                service_id: selectedService!.id, // Assuming ID is int
                service_name_en: selectedService!.nameEn,
                service_name_ar: selectedService!.nameAr,
                vehicle_id: car.id,
                // Add other fields as needed
              );
              debugPrint(record.toJson().toString());
              controller.addRecord(record);
              Get.back();
            },
            child: Text("Add"),
          ),
        ],
      ),
    );
  }
}
