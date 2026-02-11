import 'dart:io';
import 'dart:convert';
import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/models/expenses_extended_model.dart';
import 'package:car_services_i/models/services_model.dart';
import 'package:car_services_i/models/services_record.dart';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class ExcelHelper {
  static const String _fileName = 'cars_data.xlsx';

  // Sheet Names
  static const String _sheetVehicles = 'Vehicles';
  static const String _sheetExpenses = 'Expenses Extended';
  static const String _sheetServices = 'Services';
  static const String _sheetServiceRecords = 'ServiceRecords';
  static const String _sheetInvoices = 'Invoices';

  static Future<String> _getFilePath() async {
    final directory = await getApplicationDocumentsDirectory();
    return join(directory.path, _fileName);
  }

  static Future<Excel> _getExcelFile() async {
    final path = await _getFilePath();
    final file = File(path);
    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      return Excel.decodeBytes(bytes);
    } else {
      final excel = Excel.createExcel();
      // Rename default "Sheet1" and create others
      excel.rename('Sheet1', _sheetVehicles);
      excel.updateCell(
        _sheetVehicles,
        CellIndex.indexByString("A1"),
        TextCellValue("ID"),
      );

      return excel;
    }
  }

  static Future<void> _saveExcel(Excel excel) async {
    final path = await _getFilePath();
    final file = File(path);
    final fileBytes = excel.save();
    if (fileBytes != null) {
      await file.writeAsBytes(fileBytes);
    }
  }

  static Future<void> deleteExcelFile() async {
    final path = await _getFilePath();
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  // --- Helper to get headers/row mapping ---
  // Since Excel doesn't enforce schema, we'll map columns by index for simplicity
  // or use the first row as headers and map by name. Mapper by name is safer.

  static int _getColumnIndex(Sheet sheet, String headerName) {
    if (sheet.maxRows == 0) return -1;
    final headerRow = sheet.rows.first;
    for (int i = 0; i < headerRow.length; i++) {
      if (headerRow[i]?.value.toString() == headerName) {
        return i;
      }
    }
    return -1;
  }

  // Helper: Find next ID
  static int _getNextId(Sheet sheet) {
    if (sheet.maxRows <= 1) return 1; // Header only or empty
    int maxId = 0;
    // Assuming ID is always in column 0 (A)
    // Adjust if we use dynamic column finding
    int idCol = _getColumnIndex(sheet, 'ID');
    if (idCol == -1) return 1;

    for (int i = 1; i < sheet.maxRows; i++) {
      // row check
      if (i >= sheet.rows.length) break;
      final cell = sheet.rows[i][idCol];
      if (cell != null) {
        final val = cell.value;
        int? id;
        if (val is IntCellValue)
          id = val.value;
        else if (val is TextCellValue)
          id = int.tryParse(val.value.toString());
        else if (val is DoubleCellValue)
          id = val.value.toInt();

        if (id != null && id > maxId) maxId = id;
      }
    }
    return maxId + 1;
  }

  // --- CRUD Vehicles ---

  static Future<int> insertVehicle(VehicleModel vehicle) async {
    final excel = await _getExcelFile();
    final sheet = excel[_sheetVehicles];

    // Ensure Headers
    List<String> headers = [
      'ID',
      'Make',
      'Model',
      'Year',
      'Color',
      'License_Plate_Number',
      'VIN_Number',
      'Notes',
      'Purchase_Date',
      'Purchase_Price',
      'Purchase_Mileage',
      'Sold_Date',
      'Sold_Price',
      'Sold_Mileage',
      'Owner_Name',
      'Owner_Email',
      'Owner_Phone',
      'Insurance_Company',
      'Odometer_Reading',
      'Status',
      'Image_Path',
      'Time_Text',
      'Manufacturing_Year',
      'Engine_Type',
      'Last_Service_Date',
    ];

    _ensureHeaders(sheet, headers);

    int newId = vehicle.id ?? _getNextId(sheet);
    final vJson = vehicle.toJson();
    vJson['ID'] = newId;

    List<CellValue> row = headers.map((h) {
      final val = vJson[h];
      if (val == null) return TextCellValue("");
      if (val is int) return IntCellValue(val);
      if (val is double) return DoubleCellValue(val);
      return TextCellValue(val.toString());
    }).toList();

    sheet.appendRow(row);
    await _saveExcel(excel);
    return newId;
  }

  static Future<List<VehicleModel>> getVehicles() async {
    final excel = await _getExcelFile();
    // check if sheet exists
    if (!excel.tables.containsKey(_sheetVehicles)) return [];

    final sheet = excel[_sheetVehicles];
    if (sheet.maxRows <= 1) return [];

    List<String> headers = sheet.rows.first
        .map((e) => e?.value.toString() ?? "")
        .toList();
    List<VehicleModel> vehicles = [];

    for (int i = 1; i < sheet.maxRows; i++) {
      if (i >= sheet.rows.length) break;
      final row = sheet.rows[i];
      if (row.every((c) => c == null || c.value == null)) continue;

      Map<String, dynamic> map = {};
      for (int k = 0; k < headers.length; k++) {
        if (k < row.length && row[k] != null) {
          final cellVal = row[k]!.value;
          if (cellVal is IntCellValue)
            map[headers[k]] = cellVal.value;
          else if (cellVal is DoubleCellValue)
            map[headers[k]] = cellVal.value;
          else if (cellVal is TextCellValue)
            map[headers[k]] = cellVal.value;
          else
            map[headers[k]] = cellVal.toString();
        }
      }
      try {
        vehicles.add(VehicleModel.fromJson(map));
      } catch (e) {
        print("Error parsing vehicle row $i: $e");
      }
    }
    return vehicles;
  }

  static Future<int> updateVehicle(VehicleModel vehicle) async {
    final excel = await _getExcelFile();
    if (!excel.tables.containsKey(_sheetVehicles)) return 0;
    final sheet = excel[_sheetVehicles];

    int idCol = _getColumnIndex(sheet, 'ID');
    if (idCol == -1) return 0;

    int rowIndex = -1;
    for (int i = 1; i < sheet.maxRows; i++) {
      final cell = sheet.rows[i][idCol];
      int? id;
      if (cell?.value is IntCellValue) id = (cell!.value as IntCellValue).value;
      if (id == vehicle.id) {
        rowIndex = i;
        break;
      }
    }

    if (rowIndex != -1) {
      // Update row
      List<String> headers = sheet.rows.first
          .map((e) => e?.value.toString() ?? "")
          .toList();
      final vJson = vehicle.toJson();

      for (int k = 0; k < headers.length; k++) {
        String key = headers[k];
        var val = vJson[key];
        // cell update
        var cellIndex = CellIndex.indexByColumnRow(
          columnIndex: k,
          rowIndex: rowIndex,
        );
        if (val == null)
          sheet.updateCell(cellIndex, TextCellValue(""));
        else if (val is int)
          sheet.updateCell(cellIndex, IntCellValue(val));
        else if (val is double)
          sheet.updateCell(cellIndex, DoubleCellValue(val));
        else
          sheet.updateCell(cellIndex, TextCellValue(val.toString()));
      }
      await _saveExcel(excel);
      return 1;
    }
    return 0;
  }

  static Future<int> deleteVehicle(int id) async {
    // Excel doesn't easily support deleting a row (shifting up).
    // We might have to rewrite the sheet or mark as deleted.
    // For simplicity: Load all, remove one, rewrite sheet.
    final excel = await _getExcelFile();
    final sheet = excel[_sheetVehicles];
    int idCol = _getColumnIndex(sheet, 'ID');
    if (idCol == -1) return 0;

    int rowIndex = -1;
    for (int i = 1; i < sheet.maxRows; i++) {
      final cell = sheet.rows[i][idCol];
      int? val;
      if (cell?.value is IntCellValue)
        val = (cell!.value as IntCellValue).value;
      if (val == id) {
        rowIndex = i;
        break;
      }
    }

    if (rowIndex != -1) {
      sheet.removeRow(rowIndex);
      await _saveExcel(excel);
      return 1;
    }
    return 0;
  }

  // --- CRUD Expenses --- (Read Only used in app?)
  static Future<List<ExpensesExtendedModel>> getExpenses() async {
    final excel = await _getExcelFile();
    // check if sheet exists, if not create
    if (!excel.tables.containsKey(_sheetExpenses)) return [];

    final sheet = excel[_sheetExpenses];
    if (sheet.maxRows <= 1) return [];

    List<String> headers = sheet.rows.first
        .map((e) => e?.value.toString() ?? "")
        .toList();
    List<ExpensesExtendedModel> list = [];

    for (int i = 1; i < sheet.maxRows; i++) {
      if (i >= sheet.rows.length) break;
      final row = sheet.rows[i];
      if (row.every((c) => c == null || c.value == null)) continue;

      Map<String, dynamic> map = {};
      for (int k = 0; k < headers.length; k++) {
        if (headers[k].isEmpty) continue;
        if (k < row.length && row[k] != null) {
          final cellVal = row[k]!.value;
          if (cellVal is IntCellValue)
            map[headers[k]] = cellVal.value;
          else if (cellVal is DoubleCellValue)
            map[headers[k]] = cellVal.value;
          else if (cellVal is TextCellValue)
            map[headers[k]] = cellVal.value;
          else
            map[headers[k]] = cellVal.toString();
        }
      }
      try {
        list.add(ExpensesExtendedModel.fromJson(map));
      } catch (e) {}
    }
    return list;
  }

  // --- CRUD Services ---
  static Future<int> insertService(Service service) async {
    final excel = await _getExcelFile();
    final sheet = excel[_sheetServices];

    List<String> headers = [
      'id',
      'nameEn',
      'nameAr',
      'imagePath',
      'category',
      'subServices',
      'price',
      'location',
      'isActive',
    ];
    _ensureHeaders(sheet, headers);

    int newId = (service.id > 0) ? service.id : _getNextId(sheet);
    final data = service.toJson();
    data['id'] = newId;
    data['subServices'] = jsonEncode(
      data['subServices'],
    ); // Store as json string
    data['isActive'] = (service.isActive) ? 1 : 0;

    List<CellValue> row = headers.map((h) {
      final val = data[h];
      if (val == null) return TextCellValue("");
      if (val is int) return IntCellValue(val);
      if (val is double) return DoubleCellValue(val);
      return TextCellValue(val.toString());
    }).toList();

    sheet.appendRow(row);
    await _saveExcel(excel);
    return newId;
  }

  static Future<List<Service>> getServices() async {
    final excel = await _getExcelFile();
    if (!excel.tables.containsKey(_sheetServices)) return [];

    final sheet = excel[_sheetServices];
    if (sheet.maxRows <= 1) return [];

    List<String> headers = sheet.rows.first
        .map((e) => e?.value.toString() ?? "")
        .toList();
    List<Service> list = [];

    for (int i = 1; i < sheet.maxRows; i++) {
      if (i >= sheet.rows.length) break;
      final row = sheet.rows[i];
      if (row.every((c) => c == null || c.value == null)) continue;

      Map<String, dynamic> map = {};
      for (int k = 0; k < headers.length; k++) {
        if (k < row.length && row[k] != null) {
          final cellVal = row[k]!.value;
          if (cellVal is IntCellValue)
            map[headers[k]] = cellVal.value;
          else if (cellVal is DoubleCellValue)
            map[headers[k]] = cellVal.value;
          else if (cellVal is TextCellValue)
            map[headers[k]] = cellVal.value;
          else
            map[headers[k]] = cellVal.toString();
        }
      }

      // Transform specifics
      if (map['subServices'] != null && map['subServices'] is String) {
        try {
          map['subServices'] = jsonDecode(map['subServices']);
        } catch (e) {
          map['subServices'] = [];
        }
      }
      if (map['isActive'] is int) {
        map['isActive'] = (map['isActive'] == 1);
      }
      try {
        list.add(Service.fromJson(map));
      } catch (e) {}
    }
    return list;
  }

  static Future<int> deleteService(int id) async {
    return await _deleteRowById(_sheetServices, 'id', id);
  }

  // --- CRUD ServiceRecords ---

  static Future<int> insertServiceRecord(ServiceRecord record) async {
    final excel = await _getExcelFile();
    final sheet = excel[_sheetServiceRecords];
    List<String> headers = [
      'ID',
      'Date',
      'Type',
      'Cost',
      'Paid',
      'Debt',
      'Tags',
      'Service_ID',
      'Vehicle_ID',
      'User_ID',
      'Service_Name_En',
      'Service_Name_Ar',
      'Owner_Name',
      'Subservices_ID',
      'Subservices_Name_En',
      'Subservices_Name_Ar',
      'Invoice_ID',
    ];
    _ensureHeaders(sheet, headers);

    int newId = record.id ?? _getNextId(sheet);
    final data = record.toJson();
    data['ID'] = newId;

    List<CellValue> row = headers.map((h) {
      final val = data[h];
      if (val == null) return TextCellValue("");
      if (val is int) return IntCellValue(val);
      if (val is double) return DoubleCellValue(val);
      return TextCellValue(val.toString());
    }).toList();

    sheet.appendRow(row);
    await _saveExcel(excel);
    return newId;
  }

  static Future<List<ServiceRecord>> getServiceRecords() async {
    return await _getAllRecords(
      _sheetServiceRecords,
      (m) => ServiceRecord.fromJson(m),
    );
  }

  static Future<List<ServiceRecord>> getServiceRecordsByVehicleId(
    int vehicleId,
  ) async {
    // Filter logic
    final all = await getServiceRecords();
    return all.where((r) => r.vehicle_id == vehicleId).toList();
  }

  static Future<int> deleteServiceRecord(int id) async {
    return await _deleteRowById(_sheetServiceRecords, 'ID', id);
  }

  // --- CRUD Invoices ---

  static Future<int> insertInvoice(Map<String, dynamic> invoiceData) async {
    final excel = await _getExcelFile();
    final sheet = excel[_sheetInvoices];
    List<String> headers = [
      'ID',
      'Date',
      'Invoice_Number',
      'Tax_Number',
      'Total_Amount',
      'Discount_Amount',
      'Notes',
      'Vehicle_ID',
    ];
    _ensureHeaders(sheet, headers);

    int newId = (invoiceData['ID'] as int?) ?? _getNextId(sheet);
    invoiceData['ID'] = newId;

    List<CellValue> row = headers.map((h) {
      final val = invoiceData[h];
      if (val == null) return TextCellValue("");
      if (val is int) return IntCellValue(val);
      if (val is double) return DoubleCellValue(val);
      return TextCellValue(val.toString());
    }).toList();

    sheet.appendRow(row);
    await _saveExcel(excel);
    return newId;
  }

  static Future<List<Map<String, dynamic>>> getInvoices() async {
    // Return raw maps for invoices as per SqliteHelper signature
    final excel = await _getExcelFile();
    if (!excel.tables.containsKey(_sheetInvoices)) return [];
    final sheet = excel[_sheetInvoices];
    if (sheet.maxRows <= 1) return [];

    List<String> headers = sheet.rows.first
        .map((e) => e?.value.toString() ?? "")
        .toList();
    List<Map<String, dynamic>> list = [];

    for (int i = 1; i < sheet.maxRows; i++) {
      if (i >= sheet.rows.length) break;
      final row = sheet.rows[i];
      if (row.every((c) => c == null || c.value == null)) continue;

      Map<String, dynamic> map = {};
      for (int k = 0; k < headers.length; k++) {
        if (k < row.length && row[k] != null) {
          final cellVal = row[k]!.value;
          if (cellVal is IntCellValue)
            map[headers[k]] = cellVal.value;
          else if (cellVal is DoubleCellValue)
            map[headers[k]] = cellVal.value;
          else if (cellVal is TextCellValue)
            map[headers[k]] = cellVal.value;
          else
            map[headers[k]] = cellVal.toString();
        }
      }
      list.add(map);
    }
    // Sort by date DESC logic if needed? Sqlite does it.
    // We can just simple sort:
    try {
      list.sort((a, b) => (b['Date'] as String).compareTo(a['Date'] as String));
    } catch (e) {}

    return list;
  }

  static Future<List<Map<String, dynamic>>> getInvoicesByVehicleId(
    int vehicleId,
  ) async {
    final all = await getInvoices();
    return all.where((i) => i['Vehicle_ID'] == vehicleId).toList();
  }

  static Future<Map<String, dynamic>?> getInvoiceById(int id) async {
    final all = await getInvoices();
    final matches = all.where((i) => i['ID'] == id).toList();
    if (matches.isNotEmpty) return matches.first;
    return null;
  }

  static Future<List<ServiceRecord>> getServiceRecordsByInvoiceId(
    int invoiceId,
  ) async {
    final all = await getServiceRecords();
    return all.where((r) => r.invoiceId == invoiceId).toList();
  }

  static Future<int> deleteInvoice(int id) async {
    // Delete Invoice
    await _deleteRowById(_sheetInvoices, 'ID', id);
    // Delete related ServiceRecords
    // This is a bit inefficient in Excel (iterating multiple times), but consistent with SqliteHelper logic
    final records = await getServiceRecordsByInvoiceId(id);
    for (var r in records) {
      if (r.id != null) await deleteServiceRecord(r.id!);
    }
    return 1;
  }

  // --- Helpers ---

  static void _ensureHeaders(Sheet sheet, List<String> headers) {
    if (sheet.maxRows == 0) {
      sheet.appendRow(headers.map((h) => TextCellValue(h)).toList());
    } else {
      // Basic check: if first row is different, maybe overwrite or ignore?
      // Assuming headers exist if rows > 0
    }
  }

  static Future<int> _deleteRowById(
    String sheetName,
    String idColName,
    int id,
  ) async {
    final excel = await _getExcelFile();
    if (!excel.tables.containsKey(sheetName)) return 0;
    final sheet = excel[sheetName];

    int idCol = _getColumnIndex(sheet, idColName);
    if (idCol == -1) return 0;

    int rowIndex = -1;
    for (int i = 1; i < sheet.maxRows; i++) {
      final cell = sheet.rows[i][idCol];
      if (cell != null) {
        int? val;
        if (cell.value is IntCellValue)
          val = (cell.value as IntCellValue).value;
        if (val == id) {
          rowIndex = i;
          break;
        }
      }
    }

    if (rowIndex != -1) {
      sheet.removeRow(rowIndex);
      await _saveExcel(excel);
      return 1;
    }
    return 0;
  }

  static Future<List<T>> _getAllRecords<T>(
    String sheetName,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final excel = await _getExcelFile();
    if (!excel.tables.containsKey(sheetName)) return [];
    final sheet = excel[sheetName];
    if (sheet.maxRows <= 1) return [];

    List<String> headers = sheet.rows.first
        .map((e) => e?.value.toString() ?? "")
        .toList();
    List<T> list = [];

    for (int i = 1; i < sheet.maxRows; i++) {
      if (i >= sheet.rows.length) break;
      final row = sheet.rows[i];
      if (row.every((c) => c == null || c.value == null)) continue;

      Map<String, dynamic> map = {};
      for (int k = 0; k < headers.length; k++) {
        if (k < row.length && row[k] != null) {
          final cellVal = row[k]!.value;
          if (cellVal is IntCellValue)
            map[headers[k]] = cellVal.value;
          else if (cellVal is DoubleCellValue)
            map[headers[k]] = cellVal.value;
          else if (cellVal is TextCellValue)
            map[headers[k]] = cellVal.value;
          else
            map[headers[k]] = cellVal.toString();
        }
      }
      try {
        list.add(fromJson(map));
      } catch (e) {}
    }
    return list;
  }
}
