import 'package:car_services_i/models/appointment_model.dart';
import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/services_utils/data_repository.dart';
import 'package:get/get.dart';

class AppointmentsController extends GetxController {
  var appointments = <AppointmentModel>[].obs;
  var cars = <VehicleModel>[].obs;
  var isLoading = false.obs;

  // Filter
  var filterCarId = Rxn<int>();

  @override
  void onInit() {
    super.onInit();
    loadCars();
    loadAppointments();
  }

  Future<void> loadCars() async {
    try {
      final dbCars = await DataRepository.getVehicles();
      cars.assignAll(dbCars);
    } catch (e) {
      print('Error loading cars for appointments: $e');
    }
  }

  Future<void> loadAppointments() async {
    try {
      isLoading.value = true;
      List<AppointmentModel> result;
      if (filterCarId.value != null) {
        result = await DataRepository.getAppointmentsByVehicleId(
          filterCarId.value!,
        );
      } else {
        result = await DataRepository.getAppointments();
      }
      appointments.assignAll(result);
    } catch (e) {
      print('Error loading appointments: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addAppointment({
    required int vehicleId,
    required String date,
    required String time,
    String? notes,
  }) async {
    try {
      final appointment = AppointmentModel(
        vehicleId: vehicleId,
        appointmentDate: date,
        appointmentTime: time,
        notes: notes,
        status: 'Pending',
      );
      final id = await DataRepository.insertAppointment(appointment);
      if (id > 0) {
        await loadAppointments();
        return true;
      }
      return false;
    } catch (e) {
      print('Error adding appointment: $e');
      return false;
    }
  }

  Future<void> deleteAppointment(int id) async {
    try {
      await DataRepository.deleteAppointment(id);
      await loadAppointments();
    } catch (e) {
      print('Error deleting appointment: $e');
    }
  }

  Future<void> updateStatus(AppointmentModel appointment, String status) async {
    try {
      final updated = appointment.copyWith(status: status);
      await DataRepository.updateAppointment(updated);
      await loadAppointments();
    } catch (e) {
      print('Error updating appointment status: $e');
    }
  }

  List<AppointmentModel> get filteredAppointments => appointments;

  VehicleModel? getCarById(int? id) {
    if (id == null) return null;
    return cars.firstWhereOrNull((c) => c.id == id);
  }
}
