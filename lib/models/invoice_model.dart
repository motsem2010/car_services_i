import 'package:car_services_i/models/services_record.dart';

class InvoiceModel {
  int? id;
  String? date;
  String? invoiceNumber;
  String? taxNumber;
  double? totalAmount;
  double? discountAmount;
  String? notes;
  int? vehicleId;
  List<ServiceRecord>? serviceRecords;

  InvoiceModel({
    this.id,
    this.date,
    this.invoiceNumber,
    this.taxNumber,
    this.totalAmount,
    this.discountAmount,
    this.notes,
    this.vehicleId,
    this.serviceRecords,
  });

  InvoiceModel.fromJson(Map<String, dynamic> json) {
    id = json['ID'];
    date = json['Date'];
    invoiceNumber = json['Invoice_Number'];
    taxNumber = json['Tax_Number'];
    totalAmount = json['Total_Amount'] != null
        ? double.tryParse(json['Total_Amount'].toString())
        : 0.0;
    discountAmount = json['Discount_Amount'] != null
        ? double.tryParse(json['Discount_Amount'].toString())
        : 0.0;
    notes = json['Notes'];
    vehicleId = json['Vehicle_ID'];
    // serviceRecords are typically fetched separately or joined,
    // but if passed as JSON list (e.g. from API), handle here.
    if (json['Service_Records'] != null) {
      serviceRecords = <ServiceRecord>[];
      json['Service_Records'].forEach((v) {
        serviceRecords!.add(ServiceRecord.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (id != null) data['ID'] = id;
    data['Date'] = date;
    data['Invoice_Number'] = invoiceNumber;
    data['Tax_Number'] = taxNumber;
    data['Total_Amount'] = totalAmount;
    data['Discount_Amount'] = discountAmount;
    data['Notes'] = notes;
    data['Vehicle_ID'] = vehicleId;
    if (serviceRecords != null) {
      data['Service_Records'] = serviceRecords!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
