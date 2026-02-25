import 'dart:io';

import 'package:car_services_i/modules/add_car/controllers/add_car_controller.dart';
import 'package:car_services_i/widgets_cc/custom_dropdown_list_multi.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddCarView extends GetView<AddCarController> {
  const AddCarView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AddCarController>()) {
      Get.put(AddCarController());
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Obx(
          () => Text(
            controller.isEditing.value ? "editVehicle".tr : "addNewVehicle".tr,
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
        // backgroundColor: Colors.white,
        // elevation: 0,
        // leading: IconButton(
        //   icon: Icon(Icons.close, color: Colors.black),
        //   onPressed: () => Get.back(),
        // ),
      ),
      //       body: SingleChildScrollView(
      //         padding: EdgeInsets.all(30),
      //         child: Column(
      //           crossAxisAlignment: CrossAxisAlignment.start,
      //           children: [
      //             _buildSectionHeader("ownerName".tr),
      //             _buildTextField(
      //               controller.ownerNameController,
      //               "enterOwnerFullName".tr,
      //             ),
      // // ... (omitting middle parts for brevity in tool call, targeting specific chunks)
      // // Wait, I need to Split into two chunks or do a larger replace.
      // // Let's do two replace calls for precision.
      // // First Call: Title.
      // // Second Call: Button.

      //       ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("ownerName".tr),
            _buildTextField(
              controller.ownerNameController,
              "enterOwnerFullName".tr,
            ),

            _buildSectionHeader("phone".tr),
            _buildTextField(
              controller.phoneController,
              "enterOwnerPhone".tr,
              keyboardType: TextInputType.phone,
            ),

            _buildSectionHeader("email".tr),
            _buildTextField(
              controller.emailController,
              "enterOwnerEmail".tr,
              keyboardType: TextInputType.emailAddress,
            ),

            SizedBox(height: 30),
            Text(
              "vehicleSpecs".tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),

            // _buildSectionHeader("brandModel".tr.split('&')[0].trim()),
            // _buildDropdown(
            //   controller.selectedBrand,
            //   controller.brandList,
            //   "selectVehicleBrand".tr,
            // ),
            CustomDropDownWithContHeaderList(
              hint: "selectVehicleBrand".tr,
              // flexibleHeight: false,
              textController: TextEditingController(
                text: controller.selectedBrand.value,
              ),
              edgeInsets: const EdgeInsets.only(
                left: 0,
                right: 0,
                bottom: 10,
                top: 10,
              ),

              list: controller.brandList,

              onChange: (val) {
                controller.selectedBrand.value = val;
              },
            ),
            _buildSectionHeader("brandModel".tr.split('&')[0].trim()),
            _buildTextField(controller.modelController, "enterVehicleModel".tr),

            // _buildSectionHeader("manufacturingYear".tr),
            // _buildDropdown(
            //   controller.selectedYear,
            //   controller.yearList,
            //   "selectYear".tr,
            // ),
            CustomDropDownWithContHeaderList(
              hint: "manufacturingYear".tr,
              // flexibleHeight: false,
              textController: TextEditingController(
                text: controller.selectedYear.value,
              ),

              edgeInsets: const EdgeInsets.only(
                left: 0,
                right: 0,
                bottom: 10,
                top: 10,
              ),

              list: controller.yearList,

              onChange: (val) {
                controller.selectedYear.value = val;
              },
            ),

            CustomDropDownWithContHeaderList(
              hint: "engineType".tr,
              // flexibleHeight: false,
              textController: TextEditingController(
                text: controller.selectedEngineType.value,
              ),

              edgeInsets: const EdgeInsets.only(
                left: 0,
                right: 0,
                bottom: 10,
                top: 10,
              ),

              list: controller.engineTypeList,

              onChange: (val) {
                controller.selectedEngineType.value = val;
              },
            ),

            // _buildSectionHeader("engineType".tr),
            // _buildDropdown(
            //   controller.selectedEngineType,
            //   controller.engineTypeList,
            //   "selectEngineType".tr,
            // ),
            _buildSectionHeader("vinNumber".tr),
            _buildTextField(controller.vinController, "enterVin".tr),

            _buildSectionHeader("licensePlate".tr),
            _buildTextField(
              controller.licensePlateController,
              "enterLicensePlate".tr,
            ),

            // _buildSectionHeader("selectVehicleColor".tr),
            // _buildDropdown(
            //   controller.selectedColor,
            //   controller.colorList,
            //   "selectVehicleColor".tr,
            // ),
            CustomDropDownWithContHeaderList(
              hint: "selectVehicleColor".tr,
              // flexibleHeight: false,
              textController: TextEditingController(
                text: controller.selectedColor.value,
              ),
              edgeInsets: const EdgeInsets.only(
                left: 0,
                right: 0,
                bottom: 10,
                top: 10,
              ),

              list: controller.colorList,

              onChange: (val) {
                controller.selectedColor.value = val;
              },
            ),
            SizedBox(height: 30),
            Text(
              "additionalDetails".tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),

            _buildSectionHeader("odometerReading".tr),
            _buildTextField(controller.odometerController, "enterOdometer".tr),

            _buildSectionHeader("insuranceDetails".tr),
            _buildTextField(
              controller.insuranceController,
              "enterInsurance".tr,
            ),

            SizedBox(height: 30),
            _buildImageUploadSection(),

            SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text(
                    "cancel".tr,
                    style: TextStyle(color: Colors.grey),
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                  ),
                ),
                SizedBox(width: 15),
                ElevatedButton(
                  onPressed: () async {
                    await controller.registerVehicle();
                    // Get.back();
                  },
                  child: Obx(
                    () => Text(
                      controller.isEditing.value
                          ? "Save Changes"
                          : "registerVehicle".tr,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    textStyle: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 15.0),
      child: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      ),
    );
  }

  Widget _buildDropdown(
    Rxn<String> selectedValue,
    List<String> items,
    String hint,
  ) {
    return Obx(
      () => Container(
        padding: EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedValue.value,
            hint: Text(hint, style: TextStyle(color: Colors.grey[400])),
            isExpanded: true,
            items: items.map((String value) {
              return DropdownMenuItem<String>(value: value, child: Text(value));
            }).toList(),
            onChanged: (newValue) {
              selectedValue.value = newValue;
            },
          ),
        ),
      ),
    );
  }

  Widget _buildImageUploadSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Obx(() {
            if (controller.selectedImagePath.value != null) {
              return Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(controller.selectedImagePath.value!),
                      height: 150,
                      width: 250,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(height: 15),
                  TextButton.icon(
                    onPressed: controller.pickImage,
                    icon: Icon(Icons.refresh),
                    label: Text("changeImage".tr),
                  ),
                ],
              );
            }
            return Column(
              children: [
                Text(
                  "uploadVehiclePhoto".tr,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(
                  "clickToUpload".tr,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                SizedBox(height: 15),
                ElevatedButton.icon(
                  onPressed: controller.pickImage,
                  icon: Icon(Icons.upload_file, size: 18),
                  label: Text("uploadImage".tr),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[100],
                    foregroundColor: Colors.black,
                    elevation: 0,
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
