import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider/path_provider.dart';
import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/models/expenses_extended_model.dart';
import 'package:car_services_i/models/services_model.dart';
import 'package:car_services_i/models/services_record.dart';
import 'package:car_services_i/models/appointment_model.dart';
import 'dart:convert'; // For JSON encoding/decoding

class SqliteHelper {
  static Database? _database;
  static const String _dbName = 'cars_local.db';

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    // Initialize FFI for Windows/Linux
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    // specific location for portability?
    // For now, let's use the documents directory so it's easily accessible/copyable
    final Directory documentsDirectory =
        await getApplicationDocumentsDirectory();
    final String path = join(documentsDirectory.path, _dbName);

    // You can also use a fixed path if you want purely portable 'C:\cars_local.db'
    // final String path = 'C:\\cars_local.db';
    print('Database path: $path');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Create Vehicles Table
    // Matching fields from VehicleModel
    await db.execute('''
      CREATE TABLE Vehicles (
        ID INTEGER PRIMARY KEY AUTOINCREMENT,
        Make TEXT,
        Model TEXT,
        Year INTEGER,
        Color TEXT,
        License_Plate_Number TEXT,
        VIN_Number TEXT,
        Notes TEXT,
        Purchase_Date TEXT,
        Purchase_Price REAL,
        Purchase_Mileage INTEGER,
        Sold_Date TEXT,
        Sold_Price REAL,
        Sold_Mileage INTEGER,
        Owner_Name TEXT,
        Owner_Email TEXT,
        Owner_Phone TEXT,
        Insurance_Company TEXT,
        Odometer_Reading INTEGER,
        Status TEXT,
        Image_Path TEXT,
        Time_Text TEXT,
        Manufacturing_Year TEXT,
        Engine_Type TEXT,
        Last_Service_Date TEXT
      )
    ''');

    // Create Expenses Extended Table
    // Matching generic fields for now
    await db.execute('''
      CREATE TABLE "Expenses Extended" (
        ID INTEGER PRIMARY KEY AUTOINCREMENT,
        Expense_Type TEXT,
        Amount REAL,
        Date TEXT,
        Notes TEXT,
        raw_data TEXT 
      )
    ''');

    // Create Services Table
    await db.execute('''
      CREATE TABLE Services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nameEn TEXT,
        nameAr TEXT,
        imagePath TEXT,
        category TEXT,
        subServices TEXT,
        price REAL,
        location TEXT,
        isActive INTEGER
      )
    ''');

    // Create ServiceRecords Table
    await db.execute('''
      CREATE TABLE ServiceRecords (
        ID INTEGER PRIMARY KEY AUTOINCREMENT,
        Date TEXT,
        Type TEXT,
        Cost TEXT,
        Paid TEXT,
        Debt TEXT,
        Tags TEXT,
        Service_ID INTEGER,
        Vehicle_ID INTEGER,
        User_ID INTEGER,
        Service_Name_En TEXT,
        Service_Name_Ar TEXT,
        Owner_Name TEXT,
        Subservices_ID INTEGER,
        Subservices_Name_En TEXT,
        Subservices_Name_Ar TEXT,
        Invoice_ID INTEGER
      )
    ''');

    // Create Invoices Table
    await db.execute('''
      CREATE TABLE Invoices (
        ID INTEGER PRIMARY KEY AUTOINCREMENT,
        Date TEXT,
        Invoice_Number TEXT,
        Tax_Number TEXT,
        Total_Amount REAL,
        Discount_Amount REAL,
        Notes TEXT,
        Vehicle_ID INTEGER
      )
    ''');

    // Create Appointments Table
    await db.execute('''
      CREATE TABLE Appointments (
        ID INTEGER PRIMARY KEY AUTOINCREMENT,
        Vehicle_ID INTEGER,
        Appointment_Date TEXT,
        Appointment_Time TEXT,
        Notes TEXT,
        Status TEXT
      )
    ''');

    print('Tables created successfully');

    // Insert some sample data for testing?
    // _insertSampleData(db);
  }

  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS Appointments (
          ID INTEGER PRIMARY KEY AUTOINCREMENT,
          Vehicle_ID INTEGER,
          Appointment_Date TEXT,
          Appointment_Time TEXT,
          Notes TEXT,
          Status TEXT
        )
      ''');
      print('Appointments table created during upgrade');
    }
  }

  // Method to manually re-init or create if missing (helper for the user)
  static Future<void> reInitialize() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = null;
    await _initDatabase();
  }

  // --- CRUD Operations for Vehicles ---

  static Future<int> insertVehicle(VehicleModel vehicle) async {
    final db = await database;
    return await db.insert('Vehicles', vehicle.toJson());
  }

  static Future<List<VehicleModel>> getVehicles() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('Vehicles');
    return maps.map((e) => VehicleModel.fromJson(e)).toList();
  }

  static Future<int> updateVehicle(VehicleModel vehicle) async {
    final db = await database;
    return await db.update(
      'Vehicles',
      vehicle.toJson(),
      where: 'ID = ?',
      whereArgs: [vehicle.id],
    );
  }

  static Future<int> deleteVehicle(int id) async {
    final db = await database;
    return await db.delete('Vehicles', where: 'ID = ?', whereArgs: [id]);
  }

  // --- CRUD Operations for Expenses ---

  static Future<List<ExpensesExtendedModel>> getExpenses() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('Expenses Extended');
    return maps.map((e) => ExpensesExtendedModel.fromJson(e)).toList();
  }

  static Future<void> deleteDatabaseFile() async {
    final Directory documentsDirectory =
        await getApplicationDocumentsDirectory();
    final String path = join(documentsDirectory.path, _dbName);
    final file = File(path);
    if (await file.exists()) {
      if (_database != null && _database!.isOpen) {
        await _database!.close();
      }
      _database = null;
      await file.delete();
      print('Database deleted: $path');
    }
  }

  // --- CRUD Operations for Services ---

  static Future<int> insertService(Service service) async {
    final db = await database;
    final Map<String, dynamic> data = service.toJson();
    data['subServices'] = jsonEncode(data['subServices']);
    // isActive is boolean in model, convert to int for SQLite if needed (sqflite handles 1/0 usually)
    data['isActive'] = (service.isActive) ? 1 : 0;

    return await db.insert(
      'Services',
      data,
      conflictAlgorithm: ConflictAlgorithm.fail,
    );
  }

  static Future<int> updateService(Service service) async {
    final db = await database;
    final Map<String, dynamic> data = service.toJson();
    data['subServices'] = jsonEncode(data['subServices']);
    // isActive is boolean in model, convert to int for SQLite if needed (sqflite handles 1/0 usually)
    data['isActive'] = (service.isActive) ? 1 : 0;

    return await db.update(
      'Services',
      data,
      where: 'ID = ?',
      whereArgs: [service.id],
    );
  }

  static Future<List<Service>> getServices() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('Services');
    return maps.map((e) {
      final map = Map<String, dynamic>.from(e);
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
      return Service.fromJson(map);
    }).toList();
  }

  static Future<int> deleteService(int id) async {
    final db = await database;
    return await db.delete('Services', where: 'id = ?', whereArgs: [id]);
  }

  // --- CRUD Operations for ServiceRecords ---

  static Future<int> insertServiceRecord(ServiceRecord record) async {
    final db = await database;
    return await db.insert('ServiceRecords', record.toJson());
  }

  static Future<List<ServiceRecord>> getServiceRecords() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('ServiceRecords');
    return maps.map((e) => ServiceRecord.fromJson(e)).toList();
  }

  static Future<List<ServiceRecord>> getServiceRecordsByVehicleId(
    int vehicleId,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'ServiceRecords',
      where: 'Vehicle_ID = ?',
      whereArgs: [vehicleId],
    );
    return maps.map((e) => ServiceRecord.fromJson(e)).toList();
  }

  static Future<int> deleteServiceRecord(int id) async {
    final db = await database;
    return await db.delete('ServiceRecords', where: 'ID = ?', whereArgs: [id]);
  }

  // --- CRUD Operations for Invoices ---

  static Future<int> insertInvoice(Map<String, dynamic> invoiceData) async {
    final db = await database;
    return await db.insert('Invoices', invoiceData);
  }

  static Future<List<Map<String, dynamic>>> getInvoices() async {
    final db = await database;
    return await db.query('Invoices', orderBy: 'Date DESC');
  }

  // Get invoices with vehicle information joined
  static Future<List<Map<String, dynamic>>> getInvoicesWithVehicles() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        i.ID,
        i.Date,
        i.Invoice_Number,
        i.Tax_Number,
        i.Total_Amount,
        i.Discount_Amount,
        i.Notes,
        i.Vehicle_ID,
        v.Owner_Name,
        v.Make,
        v.Model,
        v.License_Plate_Number,
        v.Year,
        v.Color
      FROM Invoices i
      LEFT JOIN Vehicles v ON i.Vehicle_ID = v.ID
      ORDER BY i.Date DESC
    ''');
  }

  static Future<List<Map<String, dynamic>>> getInvoicesByVehicleId(
    int vehicleId,
  ) async {
    final db = await database;
    return await db.query(
      'Invoices',
      where: 'Vehicle_ID = ?',
      whereArgs: [vehicleId],
      orderBy: 'Date DESC',
    );
  }

  static Future<Map<String, dynamic>?> getInvoiceById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'Invoices',
      where: 'ID = ?',
      whereArgs: [id],
    );
    return maps.isNotEmpty ? maps.first : null;
  }

  static Future<List<ServiceRecord>> getServiceRecordsByInvoiceId(
    int invoiceId,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'ServiceRecords',
      where: 'Invoice_ID = ?',
      whereArgs: [invoiceId],
    );
    return maps.map((e) => ServiceRecord.fromJson(e)).toList();
  }

  static Future<int> deleteInvoice(int id) async {
    final db = await database;
    // Also delete related service records
    await db.delete('ServiceRecords', where: 'Invoice_ID = ?', whereArgs: [id]);
    return await db.delete('Invoices', where: 'ID = ?', whereArgs: [id]);
  }

  // --- CRUD Operations for Appointments ---

  static Future<int> insertAppointment(AppointmentModel appointment) async {
    final db = await database;
    final data = appointment.toJson();
    data.remove('ID'); // let autoincrement handle it
    return await db.insert('Appointments', data);
  }

  static Future<List<AppointmentModel>> getAppointments() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'Appointments',
      orderBy: 'Appointment_Date ASC, Appointment_Time ASC',
    );
    return maps.map((e) => AppointmentModel.fromJson(e)).toList();
  }

  static Future<List<AppointmentModel>> getAppointmentsByVehicleId(
    int vehicleId,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'Appointments',
      where: 'Vehicle_ID = ?',
      whereArgs: [vehicleId],
      orderBy: 'Appointment_Date ASC, Appointment_Time ASC',
    );
    return maps.map((e) => AppointmentModel.fromJson(e)).toList();
  }

  static Future<int> updateAppointment(AppointmentModel appointment) async {
    final db = await database;
    return await db.update(
      'Appointments',
      appointment.toJson(),
      where: 'ID = ?',
      whereArgs: [appointment.id],
    );
  }

  static Future<int> deleteAppointment(int id) async {
    final db = await database;
    return await db.delete('Appointments', where: 'ID = ?', whereArgs: [id]);
  }
}
