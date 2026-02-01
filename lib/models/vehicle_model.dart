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
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ID'] = id;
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
    return data;
  }
}
