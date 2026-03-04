class AppointmentModel {
  final int? id;
  final int? vehicleId;
  final String? appointmentDate;
  final String? appointmentTime;
  final String? notes;
  final String? status;

  AppointmentModel({
    this.id,
    this.vehicleId,
    this.appointmentDate,
    this.appointmentTime,
    this.notes,
    this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Vehicle_ID': vehicleId,
      'Appointment_Date': appointmentDate,
      'Appointment_Time': appointmentTime,
      'Notes': notes,
      'Status': status ?? 'Pending',
    };
  }

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['ID'] as int?,
      vehicleId: json['Vehicle_ID'] as int?,
      appointmentDate: json['Appointment_Date'] as String?,
      appointmentTime: json['Appointment_Time'] as String?,
      notes: json['Notes'] as String?,
      status: json['Status'] as String?,
    );
  }

  AppointmentModel copyWith({
    int? id,
    int? vehicleId,
    String? appointmentDate,
    String? appointmentTime,
    String? notes,
    String? status,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      notes: notes ?? this.notes,
      status: status ?? this.status,
    );
  }
}
