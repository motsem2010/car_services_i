import 'package:car_services_i/services_utils/translation_service.dart';
import 'package:flutter/widgets.dart';

class SubService {
  String name;
  bool included;
  // TextEditingController textEditingController = TextEditingController();

  SubService({required this.name, required this.included});

  factory SubService.fromJson(Map<String, dynamic> json) {
    return SubService(
      name: json['name'] ?? '',
      included: json['included'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'included': included};
  }
}

class Service {
  final int id;
  final String nameEn;
  final String nameAr;
  final String imagePath;
  final String category;
  final List<SubService> subServices;
  final double price;
  final String location;
  final bool isActive;

  Service({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.imagePath,
    required this.category,
    required this.subServices,
    required this.price,
    required this.location,
    required this.isActive,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] ?? -1,
      nameEn: json['nameEn'] ?? '',
      nameAr: json['nameAr'] ?? '',
      imagePath: json['imagePath'] ?? '',
      category: json['category'] ?? '',
      subServices: json['subServices'] != null
          ? (json['subServices'] as List<dynamic>)
                .map((e) => SubService.fromJson(e))
                .toList()
          : [],
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      location: json['location'] ?? '',
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      // 'id': id,
      'nameEn': nameEn,
      'nameAr': nameAr,
      'imagePath': imagePath,
      'category': category,
      'subServices': subServices.map((e) => e.toJson()).toList(),
      'price': price,
      'location': location,
      'isActive': isActive,
    };
  }

  @override
  String toString() {
    return TranslationService().isLocaleArabic() ? nameAr : nameEn;
  }
}
