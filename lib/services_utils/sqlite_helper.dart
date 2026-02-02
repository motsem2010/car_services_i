import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider/path_provider.dart';
import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/models/expenses_extended_model.dart';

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

    return await openDatabase(path, version: 1, onCreate: _onCreate);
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

    print('Tables created successfully');

    // Insert some sample data for testing?
    // _insertSampleData(db);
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
}
