import 'dart:io';

import 'package:car_services_i/modules/main_dashboard/controllers/dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ServicesView extends GetView<DashboardController> {
  const ServicesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Section
        Padding(
          padding: EdgeInsets.all(30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Service Inventory',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Obx(
                        () => Text(
                          'Manage and track all vehicle services provided by your station. You currently have ${controller.services.where((s) => s.isActive).length} active service types.',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showAddServiceDialog(context),
                    icon: Icon(Icons.add),
                    label: Text('Add New Service'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),
              // Search and Filters Row
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (val) =>
                          controller.serviceSearchQuery.value = val,
                      decoration: InputDecoration(
                        hintText:
                            'Search by service name, category or sub-service...',
                        prefixIcon: Icon(Icons.search, color: Colors.grey),
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(vertical: 0),
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Status:',
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                        SizedBox(width: 8),
                        Obx(
                          () => DropdownButton<String>(
                            value: 'All',
                            underline: SizedBox(),
                            items: ['All', 'Active', 'Inactive']
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {},
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 16),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: Icon(Icons.filter_list),
                    label: Text('More Filters'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Category Filters
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 30),
          child: Obx(() {
            final categories = [
              'All Services',
              'Engine & Transmission',
              'Tires & Brakes',
              'HVAC Systems',
              'Body & Detailing',
            ];
            return Wrap(
              spacing: 8,
              children: categories.map((category) {
                final isSelected =
                    controller.selectedCategory.value == category;
                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (selected) {
                    controller.selectedCategory.value = category;
                  },
                  backgroundColor: Colors.grey[200],
                  selectedColor: Colors.blue,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                );
              }).toList(),
            );
          }),
        ),

        SizedBox(height: 24),

        // Services Grid
        Expanded(
          child: Obx(() {
            var filteredServices = controller.services.where((service) {
              final matchesCategory =
                  controller.selectedCategory.value == 'All Services' ||
                  service.category == controller.selectedCategory.value;
              final matchesSearch =
                  controller.serviceSearchQuery.value.isEmpty ||
                  service.nameEn.toLowerCase().contains(
                    controller.serviceSearchQuery.value.toLowerCase(),
                  ) ||
                  service.nameAr.contains(controller.serviceSearchQuery.value);
              return matchesCategory && matchesSearch;
            }).toList();

            return GridView.builder(
              padding: EdgeInsets.all(30),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 0.85,
              ),
              itemCount: filteredServices.length,
              itemBuilder: (context, index) {
                return _buildServiceCard(filteredServices[index]);
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildServiceCard(Service service) {
    final bool isActive = service.isActive;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Service Image
          Stack(
            children: [
              Container(
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                  image: DecorationImage(
                    image: AssetImage(service.imagePath),
                    fit: BoxFit.cover,
                    onError: (_, __) {},
                  ),
                ),
                child: Center(
                  child: Icon(Icons.build, size: 50, color: Colors.grey[600]),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isActive ? Colors.green : Colors.grey[400],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isActive ? 'ACTIVE' : 'INACTIVE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: Colors.white),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditServiceDialog(Get.context!, service);
                    } else if (value == 'delete') {
                      controller.deleteService(service.id);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ),
            ],
          ),

          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.nameEn,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  '${service.subServices.length} sub-service${service.subServices.length != 1 ? 's' : ''} included',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                SizedBox(height: 12),

                // Sub-services list
                ...service.subServices
                    .take(2)
                    .map(
                      (sub) => Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Icon(
                              sub.included
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              size: 16,
                              color: sub.included ? Colors.blue : Colors.grey,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                sub.name,
                                style: TextStyle(fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                SizedBox(height: 16),

                // Price and Toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${service.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    Row(
                      children: [
                        Obx(() {
                          final currentService = controller.services.firstWhere(
                            (s) => s.id == service.id,
                          );
                          return Switch(
                            value: currentService.isActive,
                            onChanged: (val) {
                              controller.toggleServiceStatus(service.id);
                            },
                            activeColor: Colors.blue,
                          );
                        }),
                        IconButton(
                          icon: Icon(Icons.edit, size: 18),
                          onPressed: () =>
                              _showEditServiceDialog(Get.context!, service),
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints(),
                        ),
                      ],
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

  void _showAddServiceDialog(BuildContext context) {
    final nameEnController = TextEditingController();
    final nameArController = TextEditingController();
    final priceController = TextEditingController();
    final locationController = TextEditingController();
    final selectedCategory = 'Engine & Transmission'.obs;
    final isActive = true.obs;
    final selectedImagePath = Rxn<String>();
    final ImagePicker picker = ImagePicker();

    Get.dialog(
      Dialog(
        child: Container(
          width: 600,
          padding: EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Add New Service',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                Text(
                  'Service Name (English)',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: nameEnController,
                  decoration: InputDecoration(
                    hintText: 'Enter service name in English',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                SizedBox(height: 16),

                Text(
                  'Service Name (Arabic)',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: nameArController,
                  decoration: InputDecoration(
                    hintText: 'أدخل اسم الخدمة بالعربية',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                SizedBox(height: 16),

                Text('Category', style: TextStyle(fontWeight: FontWeight.w500)),
                SizedBox(height: 8),
                Obx(
                  () => DropdownButtonFormField<String>(
                    value: selectedCategory.value,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    items:
                        [
                              'Engine & Transmission',
                              'Tires & Brakes',
                              'HVAC Systems',
                              'Body & Detailing',
                            ]
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                    onChanged: (val) => selectedCategory.value = val!,
                  ),
                ),
                SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Price (\$)',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: priceController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: '0.00',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Location',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: locationController,
                            decoration: InputDecoration(
                              hintText: 'Bay 1',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),

                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Active Status',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Switch(
                        value: isActive.value,
                        onChanged: (val) => isActive.value = val,
                        activeColor: Colors.blue,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),

                Text(
                  'Service Image',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                Obx(() {
                  if (selectedImagePath.value != null) {
                    return Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(selectedImagePath.value!),
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () async {
                            final image = await picker.pickImage(
                              source: ImageSource.gallery,
                            );
                            if (image != null)
                              selectedImagePath.value = image.path;
                          },
                          icon: Icon(Icons.refresh),
                          label: Text('Change Image'),
                        ),
                      ],
                    );
                  }
                  return OutlinedButton.icon(
                    onPressed: () async {
                      final image = await picker.pickImage(
                        source: ImageSource.gallery,
                      );
                      if (image != null) selectedImagePath.value = image.path;
                    },
                    icon: Icon(Icons.upload_file),
                    label: Text('Upload Image'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      minimumSize: Size(double.infinity, 0),
                    ),
                  );
                }),

                SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text('Cancel'),
                    ),
                    SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        if (nameEnController.text.isNotEmpty &&
                            priceController.text.isNotEmpty) {
                          final newService = Service(
                            id: DateTime.now().millisecondsSinceEpoch
                                .toString(),
                            nameEn: nameEnController.text,
                            nameAr: nameArController.text,
                            imagePath:
                                selectedImagePath.value ??
                                'assets/images/placeholder.jpg',
                            category: selectedCategory.value,
                            subServices: [],
                            price: double.tryParse(priceController.text) ?? 0.0,
                            location: locationController.text,
                            isActive: isActive.value,
                          );
                          controller.addService(newService);
                          Get.back();
                          Get.snackbar(
                            'Success',
                            'Service added successfully',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.green.withValues(
                              alpha: 0.1,
                            ),
                            colorText: Colors.green,
                          );
                        }
                      },
                      child: Text('Add Service'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditServiceDialog(BuildContext context, Service service) {
    final nameEnController = TextEditingController(text: service.nameEn);
    final nameArController = TextEditingController(text: service.nameAr);
    final priceController = TextEditingController(
      text: service.price.toString(),
    );
    final locationController = TextEditingController(text: service.location);
    final selectedCategory = service.category.obs;
    final isActive = service.isActive.obs;
    final selectedImagePath = Rxn<String>(service.imagePath);
    final ImagePicker picker = ImagePicker();

    Get.dialog(
      Dialog(
        child: Container(
          width: 600,
          padding: EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Edit Service',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                Text(
                  'Service Name (English)',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: nameEnController,
                  decoration: InputDecoration(
                    hintText: 'Enter service name in English',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                SizedBox(height: 16),

                Text(
                  'Service Name (Arabic)',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: nameArController,
                  decoration: InputDecoration(
                    hintText: 'أدخل اسم الخدمة بالعربية',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                SizedBox(height: 16),

                Text('Category', style: TextStyle(fontWeight: FontWeight.w500)),
                SizedBox(height: 8),
                Obx(
                  () => DropdownButtonFormField<String>(
                    value: selectedCategory.value,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    items:
                        [
                              'Engine & Transmission',
                              'Tires & Brakes',
                              'HVAC Systems',
                              'Body & Detailing',
                            ]
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                    onChanged: (val) => selectedCategory.value = val!,
                  ),
                ),
                SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Price (\$)',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: priceController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: '0.00',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Location',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: locationController,
                            decoration: InputDecoration(
                              hintText: 'Bay 1',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),

                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Active Status',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Switch(
                        value: isActive.value,
                        onChanged: (val) => isActive.value = val,
                        activeColor: Colors.blue,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text('Cancel'),
                    ),
                    SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        if (nameEnController.text.isNotEmpty &&
                            priceController.text.isNotEmpty) {
                          final updatedService = Service(
                            id: service.id,
                            nameEn: nameEnController.text,
                            nameAr: nameArController.text,
                            imagePath:
                                selectedImagePath.value ?? service.imagePath,
                            category: selectedCategory.value,
                            subServices: service.subServices,
                            price: double.tryParse(priceController.text) ?? 0.0,
                            location: locationController.text,
                            isActive: isActive.value,
                          );
                          controller.updateService(updatedService);
                          Get.back();
                          Get.snackbar(
                            'Success',
                            'Service updated successfully',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.green.withValues(
                              alpha: 0.1,
                            ),
                            colorText: Colors.green,
                          );
                        }
                      },
                      child: Text('Update Service'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
