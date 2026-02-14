import 'package:car_services_i/modules/main_dashboard/controllers/invoicing_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InvoicingView extends StatelessWidget {
  InvoicingView({Key? key}) : super(key: key);

  final InvoicingController controller = Get.put(InvoicingController());

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and filter toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'invoicing'.tr,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Row(
                children: [
                  Obx(
                    () => IconButton(
                      icon: Icon(
                        controller.showFilters.value
                            ? Icons.filter_list_off
                            : Icons.filter_list,
                      ),
                      onPressed: controller.toggleFilters,
                      tooltip: controller.showFilters.value
                          ? 'Hide Filters'
                          : 'Show Filters',
                    ),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: controller.loadInvoices,
                    icon: Icon(Icons.refresh),
                    label: Text('Refresh'),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16),

          // Filter Panel
          Obx(() {
            if (!controller.showFilters.value) return SizedBox.shrink();
            return _buildFilterPanel(context);
          }),

          SizedBox(height: 16),

          // Invoice List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(child: CircularProgressIndicator());
              }

              if (controller.filteredInvoices.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 64,
                        color: Colors.grey.shade300,
                      ),
                      SizedBox(height: 16),
                      Text(
                        controller.invoices.isEmpty
                            ? 'No invoices found in database.'
                            : 'No invoices match the current filters.',
                        style: TextStyle(color: Colors.grey),
                      ),
                      if (controller.invoices.isNotEmpty) ...[
                        SizedBox(height: 10),
                        TextButton(
                          onPressed: controller.clearFilters,
                          child: Text('Clear Filters'),
                        ),
                      ],
                    ],
                  ),
                );
              }

              return _buildInvoiceTable();
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPanel(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filters',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                // Customer Name Filter
                Expanded(
                  flex: 2,
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Customer Name',
                      hintText: 'Search by customer name',
                      prefixIcon: Icon(Icons.person_search),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      controller.customerNameFilter.value = value;
                      controller.applyFilters();
                    },
                  ),
                ),
                SizedBox(width: 16),

                // Vehicle Filter
                Expanded(
                  flex: 2,
                  child: Obx(
                    () => DropdownButtonFormField<int>(
                      decoration: InputDecoration(
                        labelText: 'Vehicle',
                        prefixIcon: Icon(Icons.directions_car),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      value: controller.selectedVehicleId.value,
                      items: [
                        DropdownMenuItem<int>(
                          value: null,
                          child: Text('All Vehicles'),
                        ),
                        ...controller.vehicles.map((vehicle) {
                          return DropdownMenuItem<int>(
                            value: vehicle.id,
                            child: Text(
                              '${vehicle.make ?? ''} ${vehicle.model ?? ''} (${vehicle.licensePlateNumber ?? ''})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                      ],
                      onChanged: (value) {
                        controller.selectedVehicleId.value = value;
                        controller.applyFilters();
                      },
                    ),
                  ),
                ),
                SizedBox(width: 16),

                // Min Total Filter
                Expanded(
                  flex: 1,
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Min Total',
                      hintText: '0.00',
                      prefixIcon: Icon(Icons.attach_money),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      controller.minTotal.value = value.isEmpty
                          ? null
                          : double.tryParse(value);
                      controller.applyFilters();
                    },
                  ),
                ),
                SizedBox(width: 16),

                // Max Total Filter
                Expanded(
                  flex: 1,
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Max Total',
                      hintText: '9999.99',
                      prefixIcon: Icon(Icons.attach_money),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      controller.maxTotal.value = value.isEmpty
                          ? null
                          : double.tryParse(value);
                      controller.applyFilters();
                    },
                  ),
                ),
                SizedBox(width: 16),

                // Clear Filters Button
                ElevatedButton.icon(
                  onPressed: () {
                    controller.clearFilters();
                    // Clear text fields
                    // Note: This is a simple approach. For better UX, use TextEditingControllers
                  },
                  icon: Icon(Icons.clear),
                  label: Text('Clear'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade200,
                    foregroundColor: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceTable() {
    return Card(
      elevation: 2,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: Obx(
            () => DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.blue.shade50),
              columns: const [
                DataColumn(
                  label: Text(
                    'Invoice #',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Date',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Customer',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Vehicle',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Total Amount',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  numeric: true,
                ),
                DataColumn(
                  label: Text(
                    'Actions',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              rows: controller.filteredInvoices.map((invoice) {
                return DataRow(
                  cells: [
                    DataCell(Text(invoice['Invoice_Number'] ?? 'N/A')),
                    DataCell(Text(controller.formatDate(invoice['Date']))),
                    DataCell(Text(invoice['Owner_Name'] ?? 'N/A')),
                    DataCell(
                      Text(
                        controller.getCarDetails(invoice),
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${invoice['Total_Amount']?.toStringAsFixed(2) ?? '0.00'} JD',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ),
                    DataCell(
                      ElevatedButton.icon(
                        onPressed: () => controller.viewInvoiceDetail(invoice),
                        icon: Icon(Icons.visibility, size: 16),
                        label: Text('View'),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
