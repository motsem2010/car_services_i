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
    licensePlateNumber = json['License Plate Number'];
    vinNumber = json['VIN Number'];
    notes = json['Notes'];
    purchaseDate = json['Purchase Date'] != null
        ? DateTime.tryParse(json['Purchase Date'].toString())
        : null;
    purchasePrice = double.tryParse(json['Purchase Price']?.toString() ?? '');
    purchaseMileage = int.tryParse(json['Purchase Mileage']?.toString() ?? '');
    soldDate = json['Sold Date'] != null
        ? DateTime.tryParse(json['Sold Date'].toString())
        : null;
    soldPrice = double.tryParse(json['Sold Price']?.toString() ?? '');
    soldMileage = int.tryParse(json['Sold Mileage']?.toString() ?? '');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ID'] = id;
    data['Make'] = make;
    data['Model'] = model;
    data['Year'] = year;
    data['Color'] = color;
    data['License Plate Number'] = licensePlateNumber;
    data['VIN Number'] = vinNumber;
    data['Notes'] = notes;
    data['Purchase Date'] = purchaseDate?.toIso8601String();
    data['Purchase Price'] = purchasePrice;
    data['Purchase Mileage'] = purchaseMileage;
    data['Sold Date'] = soldDate?.toIso8601String();
    data['Sold Price'] = soldPrice;
    data['Sold Mileage'] = soldMileage;
    return data;
  }
}
