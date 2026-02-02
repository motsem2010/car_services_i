class VehicleModel {
  int? id;
  String? make;
  String? model;
  int? year;
  String? color;
  String? licensePlateNumber;
  String? vinNumber;
  String? notes;
  DateTime? purchaseDate;
  double? purchasePrice;
  int? purchaseMileage;
  DateTime? soldDate;
  double? soldPrice;
  int? soldMileage;
  String? ownerEmail;
  String? ownerPhone;
  String? insuranceCompany;
  int? odometerReading;
  String? ownerName;
  String? status;
  String? imagePath;
  String? timeText;
  String? manufacturingYear;
  String? engineType;
  String? lastServiceDate;

  List<ServiceRecord>? serviceHistory;

  VehicleModel({
    this.id,
    this.make,
    this.model,
    this.year,
    this.color,
    this.licensePlateNumber,
    this.vinNumber,
    this.notes,
    this.purchaseDate,
    this.purchasePrice,
    this.purchaseMileage,
    this.soldDate,
    this.soldPrice,
    this.soldMileage,
    this.ownerName,
    this.ownerEmail,
    this.ownerPhone,
    this.insuranceCompany,
    this.odometerReading,
    this.status,
    this.imagePath,
    this.timeText,
    this.manufacturingYear,
    this.engineType,
    this.lastServiceDate,
    this.serviceHistory,
  });

  VehicleModel.fromJson(Map<String, dynamic> json) {
    id = json['ID'];
    make = json['Make'];
    model = json['Model'];
    year = json['Year'];
    color = json['Color'];
    licensePlateNumber = json['License_Plate_Number'];
    vinNumber = json['VIN_Number'];
    notes = json['Notes'];
    purchaseDate = json['Purchase_Date'] != null
        ? DateTime.tryParse(json['Purchase_Date'].toString())
        : null;
    purchasePrice = double.tryParse(json['Purchase_Price']?.toString() ?? '');
    purchaseMileage = int.tryParse(json['Purchase_Mileage']?.toString() ?? '');
    soldDate = json['Sold_Date'] != null
        ? DateTime.tryParse(json['Sold_Date'].toString())
        : null;
    soldPrice = double.tryParse(json['Sold_Price']?.toString() ?? '');
    soldMileage = int.tryParse(json['Sold_Mileage']?.toString() ?? '');
    ownerName = json['Owner_Name'];
    ownerEmail = json['Owner_Email'];
    ownerPhone = json['Owner_Phone'];
    insuranceCompany = json['Insurance_Company'];
    odometerReading = int.tryParse(json['Odometer_Reading']?.toString() ?? '');
    status = json['Status'];
    imagePath = json['Image_Path'];
    timeText = json['Time_Text'];
    manufacturingYear = json['Manufacturing_Year'];
    engineType = json['Engine_Type'];
    lastServiceDate = json['Last_Service_Date'];
    if (json['Service_History'] != null) {
      serviceHistory = <ServiceRecord>[];
      json['Service_History'].forEach((v) {
        serviceHistory!.add(ServiceRecord.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    // data['ID'] = id;
    data['Make'] = make;
    data['Model'] = model;
    data['Year'] = year;
    data['Color'] = color;
    data['License_Plate_Number'] = licensePlateNumber;
    data['VIN_Number'] = vinNumber;
    data['Notes'] = notes;
    data['Purchase_Date'] = purchaseDate?.toIso8601String();
    data['Purchase_Price'] = purchasePrice;
    data['Purchase_Mileage'] = purchaseMileage;
    data['Sold_Date'] = soldDate?.toIso8601String();
    data['Sold_Price'] = soldPrice;
    data['Sold_Mileage'] = soldMileage;
    data['Owner_Name'] = ownerName;
    data['Owner_Email'] = ownerEmail;
    data['Owner_Phone'] = ownerPhone;
    data['Insurance_Company'] = insuranceCompany;
    data['Odometer_Reading'] = odometerReading;
    data['Status'] = status;
    data['Image_Path'] = imagePath;
    data['Time_Text'] = timeText;
    data['Manufacturing_Year'] = manufacturingYear;
    data['Engine_Type'] = engineType;
    data['Last_Service_Date'] = lastServiceDate;
    // if (serviceHistory != null) {
    //   data['Service_History'] = serviceHistory!.map((v) => v.toJson()).toList();
    // }
    return data;
  }
}

class ServiceRecord {
  String? date;
  String? type;
  String? cost;
  String? paid;
  String? debt;
  List<String>? tags;

  ServiceRecord({
    this.date,
    this.type,
    this.cost,
    this.paid,
    this.debt,
    this.tags,
  });

  ServiceRecord.fromJson(Map<String, dynamic> json) {
    date = json['Date'];
    type = json['Type'];
    cost = json['Cost'];
    paid = json['Paid'];
    debt = json['Debt'];
    // tags = json['Tags']; // Handle list string parsing if needed
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Date'] = date;
    data['Type'] = type;
    data['Cost'] = cost;
    data['Paid'] = paid;
    data['Debt'] = debt;
    return data;
  }
}
