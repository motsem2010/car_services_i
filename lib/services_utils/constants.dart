import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ConstantsData {
  static Color primaryClr = Color(0xff5B4E9B);
  // Color.fromARGB(255, 147, 46, 255);
  static Color secondaryClr = const Color(0xff813B8F);
  static Color buttonClr = const Color(0xffF59B2B);
  static Color activeClr = Colors.green;
  static Color inActiveClr = Colors.grey;
  static Color absentClr = Colors.red;
  static WindowsDeviceInfo? deviceInfo;

  // static int selectedLabId = -1;
  // static Lab? selectedLab;
  // static StudentsWithStatus? studentData;
  // static List<Lectures> allLectures = [];

  // static List<String> relation_news_jaredah = [
  //   'الغد',
  //   'الدرستور',
  //   'الرأي',
  //   'الجردية الرسمية',
  //   'غيرذلك'
  // ];

  static var decimalInputFormatter = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(RegExp(r"[0-9.]")),
  ];
  static var numberInputFormatter = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(RegExp(r"[0-9]")),
  ];
  static var shadowVal = [
    BoxShadow(
      color: Colors.black12.withOpacity(0.3),
      spreadRadius: 5,
      blurRadius: 3,
      blurStyle: BlurStyle.outer,
    ),
  ];
  static double radiusVal = 10;
  static var headerShadowVal = [
    BoxShadow(
      color: Colors.black12.withOpacity(0.1),
      spreadRadius: 2,
      blurStyle: BlurStyle.outer,
      offset: const Offset(1, 2),
    ),
  ];
  static BoxDecoration todyLecturesDecoration = BoxDecoration(
    color: Colors.blueGrey.withOpacity(0.4),
    borderRadius: BorderRadius.circular(8),
  );
}
