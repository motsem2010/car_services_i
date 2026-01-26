import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:car_services_i/services_utils/constants.dart';
import 'package:car_services_i/services_utils/custom_apis_methods.dart';
import 'package:car_services_i/services_utils/ui_helpers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:uuid/uuid.dart';

class SupaApi {
  static final SupabaseClient supaInstCLient = Supabase.instance.client;
  static User? supaUser;
  static Future<User?> login(String email, String password) async {
    try {
      final response = await supaInstCLient.auth.signInWithPassword(
        email: email,
        password: password,
      );
      // Login successful, return the user
      supaUser = response.user;

      return supaUser;
    } catch (error) {
      print('Error during login: $error');
      return null;
    }
  }

  static Future<User?> resetPassword(String email, String password) async {
    try {
      final response = await supaInstCLient.auth.updateUser(
        UserAttributes(email: email, password: password),
        // email: email,
        // password: password,
      );
      // Login successful, return the user
      debugPrint(response.toString());
      supaUser = response.user;

      return supaUser;
    } catch (error) {
      print('Error during login: $error');
      return null;
    }
  }

  static Future<String?> upload_files_supa(
    String bucket_id,
    String file_path,
    String file_name,
    // , String upload_file_path
  ) async {
    String? upload_url;
    String upload_file_path = file_name;
    // file_path.split('''/''').last;
    try {
      final avatarFile = File(file_path);
      String uuidx = Uuid().v1();
      upload_url = await supaInstCLient.storage
          .from(bucket_id) //'mts-store-media'
          // .from('media')
          .upload(
            uuidx + upload_file_path,
            // 'product-media/avatar1.png',
            avatarFile,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );
    } catch (e) {
      upload_url = 'error';
      Get.log(e.toString());
    } finally {
      return upload_url;
    }
  }

  static Future<List<T>?> get_Table_List<T>({
    required BuildContext context,
    required int pageNumber,
    required int pageSize,
    required String table_name,
    required List<dynamic> coloumList,
    String idColuomn = 'id',
    String? order_by_fields,
    required T Function(Map<String, dynamic>)
    fromJson, // Pass a fromJson function
  }) async {
    List<T> returnData = [];
    try {
      // SupabaseQueryBuilder queryBuilder=  supaInstCLient.from('diwan').select().match(query);
      List<Map<String, dynamic>> x = await supaInstCLient
          .from(table_name)
          .select()
          .inFilter(idColuomn, coloumList)
          .range((pageNumber - 1) * pageSize, (pageNumber * pageSize) - 1)
          .order(order_by_fields ?? 'id', ascending: false);
      //.limit(500);

      Get.log(x.toString());
      if (x.isNotEmpty) {
        returnData = x.map((e) => fromJson(e)).toList();
      } else {
        Get.log('Empty');
      }
      // try {
    } catch (e) {
      Get.log(e.toString());
      show_snackBar(
        context,
        ConstantsData.absentClr,
        'Error to retrieve ${table_name.toString()}'.tr,
      );
    } finally {
      return returnData;
    }
  }

  static Future<List<T>?> get_search_table<T>({
    required BuildContext context,
    required Map<String, Object> query,
    required int pageNumber,
    required String table_name,
    required T Function(Map<String, dynamic>) fromJson,
    String? orderBy,
    // required Map<String, dynamic> toJson,
    required int pageSize,
  }) async {
    List<T> returnData = [];
    try {
      // SupabaseQueryBuilder queryBuilder=  supaInstCLient.from('diwan').select().match(query);
      List<Map<String, dynamic>> x = await supaInstCLient
          .from(table_name)
          .select()
          .match(query)
          .range((pageNumber - 1) * pageSize, (pageNumber * pageSize) - 1)
          .order(orderBy ?? 'creation_date', ascending: false);
      //.limit(500);

      Get.log(x.toString());
      if (x.isNotEmpty) {
        returnData = x.map((e) => fromJson(e)).toList();
      } else {
        Get.log('Empty');
      }
      // try {
    } catch (e) {
      Get.log(e.toString());
      show_snackBar(
        context,
        ConstantsData.absentClr,
        'Error to retrieve $table_name'.tr,
      );
    } finally {
      return returnData;
    }
  }

  static Future<(List<T>?, bool)> insert_table_multi_records<T>({
    required BuildContext context,
    required String table_name,
    required T Function(Map<String, dynamic>) fromJson,
    required List<Map<String, dynamic>> toJson,
  }) async {
    bool isAdded = false;
    List<T>? returnResp;
    try {
      List<Map<String, dynamic>> x = await supaInstCLient
          .from(table_name)
          .insert(toJson)
          .select();
      Get.log(x.toString());
      if (x.isNotEmpty) returnResp = x.map((e) => fromJson(e)).toList();
      // returnResp = fromJson(x[0]);
      isAdded = true;

      // try {
    } catch (e) {
      Get.log(e.toString());
      isAdded = false;
      show_snackBar(
        context,
        ConstantsData.absentClr,
        'Error to add ${table_name}'.tr,
      );
    } finally {
      return (returnResp, isAdded);
    }
  }

  static Future<(T?, bool)> insert_table<T>({
    required BuildContext context,
    required String table_name,
    required T Function(Map<String, dynamic>) fromJson,
    required Map<String, dynamic> toJson,
  }) async {
    bool isAdded = false;
    T? returnResp;
    try {
      List<Map<String, dynamic>> x = await supaInstCLient
          .from(table_name)
          .insert(toJson)
          .select();
      Get.log(x.toString());
      returnResp = fromJson(x[0]);
      isAdded = true;

      // try {
    } catch (e) {
      Get.log(e.toString());
      isAdded = false;
      show_snackBar(
        context,
        ConstantsData.absentClr,
        'Error to add ${table_name}'.tr,
      );
    } finally {
      return (returnResp, isAdded);
    }
  }

  static Future<(T?, bool)> insertUpdateTable<T>({
    required BuildContext context,
    // required CaseProcedure caseProcedureObj,
    bool isInsert = true,
    int? objId,
    required Map<String, dynamic> query,
    required String table_name,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    bool isAdded = false;
    T? returnResp;
    // try {
    List<Map<String, dynamic>> x = isInsert
        ? await supaInstCLient.from(table_name).insert(query).select()
        : await supaInstCLient
              .from(table_name)
              .update(query)
              .eq('id', objId!)
              .select();
    Get.log(x.toString());
    returnResp = fromJson(x[0]);
    isAdded = true;

    try {} catch (e) {
      Get.log(e.toString());
      isAdded = false;
      show_snackBar(
        context,
        ConstantsData.absentClr,
        'Error to add or update '.tr + table_name,
      );
    } finally {
      return (returnResp, isAdded);
    }
  }

  static Future<List<T>?> get_PRC<T>({
    required BuildContext context,
    required String function_name,
    required T Function(Map<String, dynamic>)
    fromJson, // Pass a fromJson function
  }) async {
    List<T> _data = [];
    try {
      List<Map<String, dynamic>> x = await supaInstCLient.rpc(function_name);

      Get.log(x.toString());
      List<dynamic> y = x[0]['user_data'];
      if (y.isNotEmpty) {
        _data = y.map((e) => fromJson(e)).toList(); // Use the fromJson function
      } else {
        Get.log('Empty');
      }
    } catch (e) {
      Get.log(e.toString());
      show_snackBar(
        context,
        ConstantsData.absentClr,
        'Error to retrieve PRC ${function_name}'.tr,
      );
    } finally {
      return _data;
    }
  }

  //
  static Future<List<T>?> get_Table<T>({
    required BuildContext context,
    required Map<String, Object> query,
    required int pageNumber,
    required int pageSize,
    required String table_name,
    String? order_by_fields,
    bool ascending = false,
    required T Function(Map<String, dynamic>)
    fromJson, // Pass a fromJson function
  }) async {
    List<T> returnData = [];
    // try {
    // SupabaseQueryBuilder queryBuilder=  supaInstCLient.from('diwan').select().match(query);
    List<Map<String, dynamic>> x = await supaInstCLient
        .from(table_name)
        .select()
        .match(query)
        .range((pageNumber - 1) * pageSize, (pageNumber * pageSize) - 1)
        .order(order_by_fields ?? 'id', ascending: ascending);
    //.limit(500);

    Get.log(x.toString());
    if (x.isNotEmpty) {
      returnData = x.map((e) => fromJson(e)).toList();
    } else {
      Get.log('Empty');
    }
    try {} catch (e) {
      Get.log(e.toString());
      show_snackBar(
        context,
        ConstantsData.absentClr,
        'Error to retrieve ${table_name.toString()}'.tr,
      );
    } finally {
      return returnData;
    }
  }

  static Future<List<T>?> get_search_table_with_filter<T>({
    required BuildContext context,
    required String table_name,
    String? order_by_fields,
    required T Function(Map<String, dynamic>) fromJson,
    required String filterCol,
    String? filterValue,
    required int pageNumber,
    required int pageSize,
  }) async {
    List<T> returnObj = [];
    try {
      // SupabaseQueryBuilder queryBuilder=  supaInstCLient.from('diwan').select().match(query);
      List<Map<String, dynamic>> x = await supaInstCLient
          .from(table_name)
          .select()
          .textSearch(filterCol, filterValue ?? '')
          .range((pageNumber - 1) * pageSize, (pageNumber * pageSize) - 1)
          .order(order_by_fields ?? 'id', ascending: false);
      //.limit(500);

      Get.log(x.toString());
      if (x.isNotEmpty) {
        returnObj = x.map((e) => fromJson(e)).toList();
      } else {
        Get.log('Empty');
      }
      // try {
    } catch (e) {
      Get.log(e.toString());
      show_snackBar(
        context,
        ConstantsData.absentClr,
        'Error to retrieve $table_name'.tr,
      );
    } finally {
      return returnObj;
    }
  }

  // static Future<void> insertBuildLicence() async {
  //   try {
  //     BuildLicenseModel y = BuildLicenseModel(
  //         licenceOwnerName: 'Motasem adnan',
  //         licenceBuildDetailsArea: 'fdfd',
  //         insertUserName: 'msn',
  //         licenceCity: 'HAM',
  //         fileNumber: '12155');
  //     List<Map<String, dynamic>> x = await supaInstCLient
  //         .from('build_license_table')
  //         .insert(y.toJson())
  //         .select();
  //     Get.log(x.toString());
  //     BuildLicenseModel y1 = BuildLicenseModel.fromJson(x[0]);
  //     int licence_id = y1.id ?? -1;
  //     if (licence_id != -1) {
  //       Get.log(licence_id.toString());
  //       FloorModel floor1 = FloorModel(
  //           area: 2.3,
  //           fees: 888,
  //           buildLicenceId: licence_id,
  //           floor: 'الاول',
  //           reciptDate: '1/12/2021',
  //           reciptNumber: 123);
  //       FloorModel floor2 = FloorModel(
  //           area: 7.13,
  //           fees: 777,
  //           buildLicenceId: licence_id,
  //           floor: 'الثاني',
  //           reciptDate: '1/12/2021',
  //           reciptNumber: 124);
  //       List<Map<String, dynamic>> f = await supaInstCLient
  //           .from('floors')
  //           .insert([floor1.toJson(), floor2.toJson()]).select();
  //       Get.log(f.toString());
  //     }
  //   } catch (e) {}
  // }

  static Future<String?> getPublicUrl(String fileSupaUrl) async {
    // west-irbid/land_sketch/338455d0-f49b-1da8-8ab1-49f23bd81452build.png
    String bucket_id = fileSupaUrl.substring(0, fileSupaUrl.lastIndexOf('/'));
    String file_name = fileSupaUrl.lastIndexOf('/') > 0
        ? (fileSupaUrl.substring(fileSupaUrl.lastIndexOf('/') + 1))
        : fileSupaUrl;
    Get.log('bucket_id ${bucket_id},file_name $file_name');
    final String signedUrl = await supaInstCLient.storage
        .from(bucket_id)
        .createSignedUrl(
          file_name,
          60,
          // transform: TransformOptions(
          //   width: 100,
          //   height: 100,
          // ),
        );
    Get.log(signedUrl);
    return signedUrl;
  }

  static Future<int?> get_diwan_count({
    required BuildContext context,
    required Map<String, Object> query,
  }) async {
    int? dataCount;
    try {
      // SupabaseQueryBuilder queryBuilder=  supaInstCLient.from('diwan').select().match(query);
      PostgrestResponse<List<Map<String, dynamic>>> x = await supaInstCLient
          .from('diwan')
          .select()
          .count();
      //.limit(500);

      Get.log(x.toString());
      Get.log(x.toString());
      Get.log(x.data.toString());

      Get.log(x.count.toString());

      if (x.data != null) {
        dataCount =
            x.count; // returnDiwan = x.map((e) => Diwan.fromJson(e)).toList();
      } else {
        Get.log('Empty');
      }
      // try {
    } catch (e) {
      Get.log(e.toString());
      show_snackBar(
        context,
        ConstantsData.absentClr,
        'Error to retrieve diwan'.tr,
      );
    } finally {
      return dataCount;
    }
  }

  // static Future<List<Diwan>?> get_search_diwan_with_filter(
  //     {required BuildContext context,
  //     // required Map<String, Object> query,
  //     required String filterCol,
  //     String filterOperator = 'contains',
  //     String? filterValue,
  //     required int pageNumber,
  //     required int pageSize}) async {
  //   List<Diwan> returnDiwan = [];
  //   try {
  //     // SupabaseQueryBuilder queryBuilder=  supaInstCLient.from('diwan').select().match(query);
  //     List<Map<String, dynamic>> x = await supaInstCLient
  //         .from('diwan')
  //         .select()
  //         // .contains(filterCol, filterValue ?? 'NULL')
  //         .textSearch(filterCol, filterValue ?? '')
  //         // .filter(filterCol, filterOperator, filterValue)
  //         .range((pageNumber - 1) * pageSize, (pageNumber * pageSize) - 1)
  //         .order('id', ascending: false);
  //     //.limit(500);

  //     Get.log(x.toString());
  //     if (x.isNotEmpty) {
  //       returnDiwan = x.map((e) => Diwan.fromJson(e)).toList();
  //     } else {
  //       Get.log('Empty');
  //     }
  //     // try {
  //   } catch (e) {
  //     Get.log(e.toString());
  //     show_snackBar(
  //         context, ConstantsData.absentClr, 'Error to retrieve diwan'.tr);
  //   } finally {
  //     return returnDiwan;
  //   }
  // }

  // static Future<List<WorkPerDay>?> get_diwan_static_work_by_day(
  //     {required BuildContext context, required String function_name
  //     // required Map<String, Object> query,
  //     }) async {
  //   List<WorkPerDay> diwanData = [];
  //   try {
  //     // SupabaseQueryBuilder queryBuilder=  supaInstCLient.from('diwan').select().match(query);
  //     // List<Map<String, dynamic>>
  //     List<Map<String, dynamic>> x = await supaInstCLient.rpc(function_name);
  //     //.limit(500);

  //     Get.log(x.toString());
  //     if (x.isNotEmpty) {
  //       diwanData = x.map((e) => WorkPerDay.fromJson(e)).toList();
  //       // x.forEach((element) {
  //       //   debugPrint(element.toString());
  //       // });
  //     } else {
  //       Get.log('Empty');
  //     }

  //     // try {
  //   } catch (e) {
  //     Get.log(e.toString());
  //     show_snackBar(context, ConstantsData.absentClr,
  //         'Error to retrieve PRC ${function_name}'.tr);
  //   } finally {
  //     return diwanData;
  //   }
  // }

  // static Future<List<StatisticData>?> get_diwan_static_data(
  //     {required BuildContext context, required String function_name
  //     // required Map<String, Object> query,
  //     }) async {
  //   List<StatisticData> diwanData = [];
  //   try {
  //     // SupabaseQueryBuilder queryBuilder=  supaInstCLient.from('diwan').select().match(query);
  //     // List<Map<String, dynamic>>
  //     List<Map<String, dynamic>> x = await supaInstCLient.rpc(function_name);
  //     //.limit(500);

  //     Get.log(x.toString());
  //     if (x.isNotEmpty) {
  //       diwanData = x.map((e) => StatisticData.fromJson(e)).toList();
  //       // x.forEach((element) {
  //       //   debugPrint(element.toString());
  //       // });
  //     } else {
  //       Get.log('Empty');
  //     }
  //     // try {
  //   } catch (e) {
  //     Get.log(e.toString());
  //     show_snackBar(context, ConstantsData.absentClr,
  //         'Error to retrieve PRC ${function_name}'.tr);
  //   } finally {
  //     return diwanData;
  //   }
  // }

  // static Future<List<T>?> get_generic_list<T extends DataGenericModel<T>>({
  //   required BuildContext context,
  // }) async {
  //   List<T> genericList = [];
  //   try {
  //     List<Map<String, dynamic>> x = await supaInstCLient
  //         .from('department')
  //         .select();

  //     Get.log(x.toString());
  //     if (x.isNotEmpty) {
  //       genericList = x.map((e) => T.fromJson(e)).toList();
  //       // if (genericList.isNotEmpty)
  //       // ConstantsData.departments = departmentsList;
  //     } else {
  //       Get.log('Empty');
  //     }
  //   } catch (e) {
  //     Get.log(e.toString());
  //     show_snackBar(
  //         context, ConstantsData.absentClr, 'Error to retrieve departments'.tr);
  //   } finally {
  //     return genericList;
  //   }
  // }

  // static Future get_users_list() async {
  //   ConstantsData.listUsers = await get_Table<UserModel>(
  //           context: Get.context!,
  //           query: {
  //             // 'department_id': 4
  //           },
  //           pageNumber: 1,
  //           pageSize: 400,
  //           table_name: 'user_pc_auth',
  //           fromJson: UserModel.fromJson) ??
  //       [];
  // }

  static Future<String?> sendSMS({
    required String mobile_number,
    required String msg,
  }) async {
    Map<String, String> map = {
      'login_name': 'westirbid',
      'login_password': 'Muni@irbid27',
      'msg': msg,
      'mobile_number': mobile_number, //'962795358369,962785733110',
      'from': 'W.IrbidMuni',
      'charset': 'UTF-8',
    };
    String? apiRes = await (CustomApi.SpeedApi(
      path: '/http/send_sms_http.php',
      customBaseUrl: 'https://sendsms.ngt.jo',
      urlParameters: map,
    ));
    return apiRes;
    // calenderYears = CustomParser.listParser(res: apiRes, object: CalenderYear())
    //     .cast<CalenderYear>();
  }
}

abstract class DataGenericModel<T> {
  T? fromJson(Map<String, dynamic> e);
}
