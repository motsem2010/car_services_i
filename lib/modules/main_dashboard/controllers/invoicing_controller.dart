import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/modules/invoice_detail/views/invoice_detail_view.dart';
import 'package:car_services_i/services_utils/sqlite_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InvoicingController extends GetxController {
  var invoices = <Map<String, dynamic>>[].obs;
  var filteredInvoices = <Map<String, dynamic>>[].obs;
  var vehicles = <VehicleModel>[].obs;
  var isLoading = false.obs;

  // Filter state
  var customerNameFilter = ''.obs;
  var selectedVehicleId = Rxn<int>();
  var minTotal = Rxn<double>();
  var maxTotal = Rxn<double>();
  var showFilters = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadInvoices();
    loadVehicles();
  }

  Future<void> loadInvoices() async {
    isLoading.value = true;
    try {
      final result = await SqliteHelper.getInvoicesWithVehicles();
      invoices.assignAll(result);
      applyFilters();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load invoices: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadVehicles() async {
    try {
      final result = await SqliteHelper.getVehicles();
      vehicles.assignAll(result);
    } catch (e) {
      print('Failed to load vehicles: $e');
    }
  }

  void applyFilters() {
    var filtered = List<Map<String, dynamic>>.from(invoices);

    // Filter by customer name
    if (customerNameFilter.value.isNotEmpty) {
      filtered = filtered.where((invoice) {
        final ownerName = invoice['Owner_Name']?.toString().toLowerCase() ?? '';
        return ownerName.contains(customerNameFilter.value.toLowerCase());
      }).toList();
    }

    // Filter by vehicle
    if (selectedVehicleId.value != null) {
      filtered = filtered.where((invoice) {
        return invoice['Vehicle_ID'] == selectedVehicleId.value;
      }).toList();
    }

    // Filter by total amount range
    if (minTotal.value != null) {
      filtered = filtered.where((invoice) {
        final total = invoice['Total_Amount']?.toDouble() ?? 0.0;
        return total >= minTotal.value!;
      }).toList();
    }

    if (maxTotal.value != null) {
      filtered = filtered.where((invoice) {
        final total = invoice['Total_Amount']?.toDouble() ?? 0.0;
        return total <= maxTotal.value!;
      }).toList();
    }

    filteredInvoices.assignAll(filtered);
  }

  void clearFilters() {
    customerNameFilter.value = '';
    selectedVehicleId.value = null;
    minTotal.value = null;
    maxTotal.value = null;
    applyFilters();
  }

  void toggleFilters() {
    showFilters.value = !showFilters.value;
  }

  void viewInvoiceDetail(Map<String, dynamic> invoice) {
    Get.to(() => InvoiceDetailView(invoice: invoice));
  }

  String formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final dateTime = DateTime.parse(dateStr);
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateStr.split(' ')[0];
    }
  }

  String getCarDetails(Map<String, dynamic> invoice) {
    final make = invoice['Make'] ?? '';
    final model = invoice['Model'] ?? '';
    final plate = invoice['License_Plate_Number'] ?? '';

    if (make.isEmpty && model.isEmpty && plate.isEmpty) {
      return 'N/A';
    }

    return '$make $model${plate.isNotEmpty ? ' ($plate)' : ''}';
  }
}
