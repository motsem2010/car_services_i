import 'dart:io';

import 'package:car_services_i/modules/main_dashboard/controllers/dashboard_controller.dart';
import 'package:car_services_i/services_utils/translation_service.dart';
import 'package:car_services_i/widgets_cc/custom_dropdown_list_multi.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:car_services_i/models/services_model.dart';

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
                        'serviceInventory'.tr,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '${'manageTrackServices'.tr} ${controller.services.where((s) => s.isActive).length} ${'activeServiceTypes'.tr}.',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showAddServiceDialog(context),
                    icon: Icon(Icons.add),
                    label: Text('addNewService'.tr),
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
                        hintText: 'searchServicePlaceholder'.tr,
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
                          '${'status'.tr}:',
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                        SizedBox(width: 8),
                        DropdownButton<String>(
                          value: 'All',
                          underline: SizedBox(),
                          items: [
                            DropdownMenuItem(
                              value: 'All',
                              child: Text('all'.tr),
                            ),
                            DropdownMenuItem(
                              value: 'Active',
                              child: Text('activeTag'.tr),
                            ),
                            DropdownMenuItem(
                              value: 'Inactive',
                              child: Text('inactive'.tr),
                            ),
                          ],
                          onChanged: (val) {},
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 16),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: Icon(Icons.filter_list),
                    label: Text('moreFilters'.tr),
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
              'allServices',
              'engineTransmission',
              'tiresBrakes',
              'hvacSystems',
              'bodyDetailing',
            ];
            return Wrap(
              spacing: 8,
              children: categories.map((category) {
                final isSelected =
                    controller.selectedCategory.value == category.tr;
                return ChoiceChip(
                  label: Text(category.tr),
                  selected: isSelected,
                  onSelected: (selected) {
                    controller.selectedCategory.value = category.tr;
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
              // Match category - convert translated value back to English for comparison
              String currentCategory = controller.selectedCategory.value;
              bool matchesCategory = currentCategory == 'allServices'.tr;

              if (!matchesCategory) {
                // Map translated category back to service category
                if (currentCategory == 'engineTransmission'.tr) {
                  matchesCategory = service.category == 'Engine & Transmission';
                } else if (currentCategory == 'tiresBrakes'.tr) {
                  matchesCategory = service.category == 'Tires & Brakes';
                } else if (currentCategory == 'hvacSystems'.tr) {
                  matchesCategory = service.category == 'HVAC Systems';
                } else if (currentCategory == 'bodyDetailing'.tr) {
                  matchesCategory = service.category == 'Body & Detailing';
                }
              }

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
                childAspectRatio: 1.0,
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
                    image: FileImage(File(service.imagePath)),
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
                left: 12,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isActive ? Colors.green : Colors.grey[400],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isActive ? 'activeTag'.tr : 'inactive'.tr,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: Colors.white),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditServiceDialog(Get.context!, service);
                    } else if (value == 'delete') {
                      _showDeleteConfirmation(Get.context!, service);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'edit', child: Text('edit'.tr)),
                    PopupMenuItem(value: 'delete', child: Text('delete'.tr)),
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
                  TranslationService().isLocaleArabic()
                      ? service.nameAr
                      : service.nameEn,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  service.category,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${service.subServices.length} ${service.subServices.length != 1 ? 'subServicesIncluded'.tr : 'subServiceIncluded'.tr}',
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
                      'JD ${service.price.toStringAsFixed(2)}',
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
    final selectedCategory = ('Engine & Transmission').obs;
    final subServicesList = <Map<String, dynamic>>[].obs;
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
                      'addNewService'.tr,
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
                  'serviceNameEnglish'.tr,
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: nameEnController,
                  decoration: InputDecoration(
                    hintText: 'enterServiceNameEnglish'.tr,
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
                  'serviceNameArabic'.tr,
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: nameArController,
                  decoration: InputDecoration(
                    hintText: 'enterServiceNameArabic'.tr,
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

                // Text(
                //   'category'.tr,
                //   style: TextStyle(fontWeight: FontWeight.w500),
                // ),
                // SizedBox(height: 8),
                CustomDropDownWithContHeaderList(
                  hint: 'category'.tr,
                  // flexibleHeight: false,
                  edgeInsets: const EdgeInsets.only(
                    left: 0,
                    right: 0,
                    bottom: 15,
                  ),

                  list: [
                    'Engine & Transmission'.tr,
                    'Tires & Brakes'.tr,
                    'HVAC Systems'.tr,
                    'Body & Detailing'.tr,
                  ],
                  onChange: (val) {
                    selectedCategory.value = val;
                  },
                ),

                // Obx(
                //   () => DropdownButtonFormField<String>(
                //     value: selectedCategory.value,
                //     decoration: InputDecoration(
                //       border: OutlineInputBorder(
                //         borderRadius: BorderRadius.circular(8),
                //       ),
                //       contentPadding: EdgeInsets.symmetric(
                //         horizontal: 16,
                //         vertical: 12,
                //       ),
                //     ),
                //     items:
                //         [
                //               'Engine & Transmission'.tr,
                //               'Tires & Brakes'.tr,
                //               'HVAC Systems'.tr,
                //               'Body & Detailing'.tr,
                //             ]
                //             .map(
                //               (e) => DropdownMenuItem(value: e, child: Text(e)),
                //             )
                //             .toList(),
                //     onChanged: (val) => selectedCategory.value = val!,
                //   ),
                // ),
                SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'price'.tr,
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: priceController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'priceHint'.tr,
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
                            'location'.tr,
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: locationController,
                            decoration: InputDecoration(
                              hintText: 'locationHint'.tr,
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
                        'activeStatus'.tr,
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

                // Sub-Services Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'subServicesIncluded'.tr,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add_circle, color: Colors.blue),
                      onPressed: () {
                        subServicesList.add({
                          'name': '',
                          'included': true,
                          'controller': TextEditingController(),
                        });
                      },
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Obx(
                  () => Column(
                    children: subServicesList.asMap().entries.map((entry) {
                      final index = entry.key;
                      final subService = entry.value;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: subService['controller'],
                                decoration: InputDecoration(
                                  hintText: 'Sub-service name',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                ),
                                onChanged: (val) {
                                  subService['name'] = val;
                                },
                              ),
                            ),
                            SizedBox(width: 8),
                            Text('included'.tr),
                            Switch(
                              value: subService['included'] ?? true,
                              onChanged: (val) {
                                subServicesList[index]['included'] = val;
                                subServicesList.refresh();
                              },
                              activeColor: Colors.blue,
                            ),

                            IconButton(
                              icon: Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 20,
                              ),
                              onPressed: () {
                                subServicesList.removeAt(index);
                              },
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                SizedBox(height: 16),

                Text(
                  'serviceImage'.tr,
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
                          label: Text('changeImage'.tr),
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
                    label: Text('uploadImage'.tr),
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
                      onPressed: () async {
                        if (nameEnController.text.isNotEmpty &&
                            priceController.text.isNotEmpty) {
                          List<SubService> _subServices = [];
                          subServicesList.asMap().entries.forEach((e) {
                            //  final index = e.key;
                            final subService = e.value;
                            if (subService['name'] != null &&
                                subService['name']
                                    .toString()
                                    .trim()
                                    .isNotEmpty) {
                              _subServices.add(
                                SubService(
                                  name: subService['name'],
                                  included: subService['included'],
                                ),
                              );
                            }
                          });
                          final newService = Service(
                            id: DateTime.now().millisecondsSinceEpoch,
                            nameEn: nameEnController.text,
                            nameAr: nameArController.text,
                            imagePath:
                                selectedImagePath.value ??
                                'assets/images/placeholder.jpg',
                            category: selectedCategory.value,
                            subServices: _subServices,
                            price: double.tryParse(priceController.text) ?? 0.0,
                            location: locationController.text,
                            isActive: isActive.value,
                          );
                          int res = await controller.addService(newService);
                          debugPrint('res $res');
                          if (res > 0) {
                            Get.back();
                            Get.snackbar(
                              'success'.tr,
                              'serviceAdded'.tr,
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.green.withValues(
                                alpha: 0.1,
                              ),
                              colorText: Colors.green,
                            );
                          } else {
                            Get.back();
                            Get.snackbar(
                              'error'.tr,
                              'serviceAdded'.tr,
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.red.withValues(
                                alpha: 0.1,
                              ),
                              colorText: Colors.red,
                            );
                          }
                        }
                      },
                      child: Text('addService'.tr),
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
                      'editService'.tr,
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

                // Text('Category', style: TextStyle(fontWeight: FontWeight.w500)),
                // SizedBox(height: 8),
                CustomDropDownWithContHeaderList(
                  hint: 'category'.tr,
                  // flexibleHeight: false,
                  edgeInsets: const EdgeInsets.only(
                    left: 0,
                    right: 0,
                    bottom: 15,
                  ),

                  list: [
                    'Engine & Transmission'.tr,
                    'Tires & Brakes'.tr,
                    'HVAC Systems'.tr,
                    'Body & Detailing'.tr,
                  ],
                  onChange: (val) {
                    selectedCategory.value = val;
                  },
                ),

                // Obx(
                //   () => DropdownButtonFormField<String>(
                //     value: selectedCategory.value,
                //     decoration: InputDecoration(
                //       border: OutlineInputBorder(
                //         borderRadius: BorderRadius.circular(8),
                //       ),
                //       contentPadding: EdgeInsets.symmetric(
                //         horizontal: 16,
                //         vertical: 12,
                //       ),
                //     ),
                //     items:
                //         [
                //               'Engine & Transmission'.tr,
                //               'Tires & Brakes'.tr,
                //               'HVAC Systems'.tr,
                //               'Body & Detailing'.tr,
                //             ]
                //             .map(
                //               (e) => DropdownMenuItem(value: e, child: Text(e)),
                //             )
                //             .toList(),
                //     onChanged: (val) => selectedCategory.value = val!,
                //   ),
                // ),
                SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Price (JD)',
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
                              hintText: 'irbid',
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
                            'success'.tr,
                            'serviceUpdated'.tr,
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.green.withValues(
                              alpha: 0.1,
                            ),
                            colorText: Colors.green,
                          );
                        }
                      },
                      child: Text('updateService'.tr),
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

  void _showDeleteConfirmation(BuildContext context, Service service) {
    Get.dialog(
      AlertDialog(
        title: Text('delete'.tr),
        content: Text('${'deleteConfirmation'.tr} "${service.nameEn}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr, style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              controller.deleteService(service.id);
              Get.back(); // Close dialog
              Get.snackbar(
                'success'.tr,
                'serviceDeleted'
                    .tr, // Ensure this key exists or use custom text
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red.withValues(alpha: 0.1),
                colorText: Colors.red,
              );
            },
            child: Text('delete'.tr, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
