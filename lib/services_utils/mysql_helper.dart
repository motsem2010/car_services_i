import 'dart:convert';
import 'package:mysql1/mysql1.dart';
import 'package:car_services_i/models/vehicle_model.dart';
import 'package:car_services_i/models/services_model.dart';
import 'package:car_services_i/models/services_record.dart';
import 'package:car_services_i/models/appointment_model.dart';

/// MySQL Helper — mirrors all operations from SqliteHelper.
/// Configure [host], [port], [user], [password], and [db] to match your server.
class MySqlHelper {
  // ─── Connection Settings ──────────────────────────────────────────────────
  static String host = 'sql12.freesqldatabase.com';
  static int port = 3306;
  static String user = 'sql12818497';
  static String password = 'Ld6exlWjQh';
  static String db = 'sql12818497';
  static int connectionTimeout = 20; // seconds

  // ─── Singleton connection ─────────────────────────────────────────────────
  static MySqlConnection? _connection;

  /// Returns an open connection, creating one if needed.
  static Future<MySqlConnection> get connection async {
    if (_connection != null) {
      try {
        // Ping to verify the connection is still alive
        await _connection!.query('SELECT 1');
        return _connection!;
      } catch (_) {
        // Connection dropped — create a new one
        _connection = null;
      }
    }
    _connection = await _connect();
    return _connection!;
  }

  static Future<MySqlConnection> _connect() async {
    final settings = ConnectionSettings(
      host: host,
      port: port,
      user: user,
      password: password.isEmpty ? null : password,
      db: db,
      timeout: Duration(seconds: connectionTimeout),
    );
    final conn = await MySqlConnection.connect(settings);
    print('MySQL connected to $host:$port/$db');
    return conn;
  }

  /// Close and dispose the current connection.
  static Future<void> closeConnection() async {
    await _connection?.close();
    _connection = null;
    print('MySQL connection closed');
  }

  /// Test whether the current configuration can connect.
  /// Returns null on success, or an error message string on failure.
  static Future<String?> testConnection() async {
    try {
      final conn = await _connect();
      await conn.query('SELECT 1');
      await conn.close();
      return null; // success
    } catch (e) {
      return e.toString();
    }
  }

  // ─── Schema creation ──────────────────────────────────────────────────────

  /// Creates all tables if they don't already exist.
  /// Call this once on first use (e.g. from a settings page).
  static Future<void> createTables() async {
    final conn = await connection;

    await conn.query('''
      CREATE TABLE IF NOT EXISTS Vehicles (
        ID INT AUTO_INCREMENT PRIMARY KEY,
        Make VARCHAR(100),
        Model VARCHAR(100),
        Year INT,
        Color VARCHAR(50),
        License_Plate_Number VARCHAR(50),
        VIN_Number VARCHAR(100),
        Notes VARCHAR(100),
        Purchase_Date VARCHAR(50),
        Purchase_Price DOUBLE,
        Purchase_Mileage INT,
        Sold_Date VARCHAR(50),
        Sold_Price DOUBLE,
        Sold_Mileage INT,
        Owner_Name VARCHAR(200),
        Owner_Email VARCHAR(200),
        Owner_Phone VARCHAR(50),
        Insurance_Company VARCHAR(200),
        Odometer_Reading INT,
        Status VARCHAR(50),
        Image_Path VARCHAR(100),
        Time_Text VARCHAR(100),
        Manufacturing_Year VARCHAR(20),
        Engine_Type VARCHAR(50),
        Last_Service_Date VARCHAR(50)
      )
    ''');

    await conn.query('''
      CREATE TABLE IF NOT EXISTS Services (
        id INT AUTO_INCREMENT PRIMARY KEY,
        nameEn VARCHAR(200),
        nameAr VARCHAR(200),
        imagePath TEXT,
        category VARCHAR(100),
        subServices LONGTEXT,
        price DOUBLE,
        location VARCHAR(200),
        isActive TINYINT(1) DEFAULT 1
      )
    ''');

    await conn.query('''
      CREATE TABLE IF NOT EXISTS ServiceRecords (
        ID INT AUTO_INCREMENT PRIMARY KEY,
        Date VARCHAR(50),
        Type VARCHAR(100),
        Cost VARCHAR(50),
        Paid VARCHAR(50),
        Debt VARCHAR(50),
        Tags TEXT,
        Service_ID INT,
        Vehicle_ID INT,
        User_ID INT,
        Service_Name_En VARCHAR(200),
        Service_Name_Ar VARCHAR(200),
        Owner_Name VARCHAR(200),
        Subservices_ID INT,
        Subservices_Name_En VARCHAR(200),
        Subservices_Name_Ar VARCHAR(200),
        Invoice_ID INT
      )
    ''');

    await conn.query('''
      CREATE TABLE IF NOT EXISTS Invoices (
        ID INT AUTO_INCREMENT PRIMARY KEY,
        Date VARCHAR(50),
        Invoice_Number VARCHAR(100),
        Tax_Number VARCHAR(100),
        Total_Amount DOUBLE,
        Discount_Amount DOUBLE,
        Notes TEXT,
        Vehicle_ID INT
      )
    ''');

    await conn.query('''
      CREATE TABLE IF NOT EXISTS Appointments (
        ID INT AUTO_INCREMENT PRIMARY KEY,
        Vehicle_ID INT,
        Appointment_Date VARCHAR(20),
        Appointment_Time VARCHAR(10),
        Notes TEXT,
        Status VARCHAR(50) DEFAULT 'Pending'
      )
    ''');

    print('MySQL tables created/verified.');
  }

  // ─── Helper: ResultRow → Map ──────────────────────────────────────────────

  static Map<String, dynamic> _rowToMap(ResultRow row, List<Field> fields) {
    final map = <String, dynamic>{};
    for (int i = 0; i < fields.length; i++) {
      map[fields[i].name!] = row[i];
    }
    return map;
  }

  // ─── VEHICLES ─────────────────────────────────────────────────────────────

  static Future<int> insertVehicle(VehicleModel vehicle) async {
    final conn = await connection;
    final result = await conn.query(
      '''
      INSERT INTO Vehicles (
        Make, Model, Year, Color, License_Plate_Number, VIN_Number, Notes,
        Purchase_Date, Purchase_Price, Purchase_Mileage, Sold_Date, Sold_Price,
        Sold_Mileage, Owner_Name, Owner_Email, Owner_Phone, Insurance_Company,
        Odometer_Reading, Status, Image_Path, Time_Text, Manufacturing_Year,
        Engine_Type, Last_Service_Date
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''',
      [
        vehicle.make,
        vehicle.model,
        vehicle.year,
        vehicle.color,
        vehicle.licensePlateNumber,
        vehicle.vinNumber,
        vehicle.notes,
        vehicle.purchaseDate?.toIso8601String(),
        vehicle.purchasePrice,
        vehicle.purchaseMileage,
        vehicle.soldDate?.toIso8601String(),
        vehicle.soldPrice,
        vehicle.soldMileage,
        vehicle.ownerName,
        vehicle.ownerEmail,
        vehicle.ownerPhone,
        vehicle.insuranceCompany,
        vehicle.odometerReading,
        vehicle.status,
        vehicle.imagePath,
        vehicle.timeText,
        vehicle.manufacturingYear,
        vehicle.engineType,
        vehicle.lastServiceDate,
      ],
    );
    return result.insertId ?? -1;
  }

  static Future<List<VehicleModel>> getVehicles() async {
    final conn = await connection;
    final results = await conn.query('SELECT * FROM Vehicles');
    return results.map((row) {
      final map = _rowToMap(row, results.fields);
      return VehicleModel.fromJson(map);
    }).toList();
  }

  static Future<int> updateVehicle(VehicleModel vehicle) async {
    final conn = await connection;
    final result = await conn.query(
      '''
      UPDATE Vehicles SET
        Make=?, Model=?, Year=?, Color=?, License_Plate_Number=?, VIN_Number=?,
        Notes=?, Purchase_Date=?, Purchase_Price=?, Purchase_Mileage=?,
        Sold_Date=?, Sold_Price=?, Sold_Mileage=?, Owner_Name=?, Owner_Email=?,
        Owner_Phone=?, Insurance_Company=?, Odometer_Reading=?, Status=?,
        Image_Path=?, Time_Text=?, Manufacturing_Year=?, Engine_Type=?,
        Last_Service_Date=?
      WHERE ID=?
    ''',
      [
        vehicle.make,
        vehicle.model,
        vehicle.year,
        vehicle.color,
        vehicle.licensePlateNumber,
        vehicle.vinNumber,
        vehicle.notes,
        vehicle.purchaseDate?.toIso8601String(),
        vehicle.purchasePrice,
        vehicle.purchaseMileage,
        vehicle.soldDate?.toIso8601String(),
        vehicle.soldPrice,
        vehicle.soldMileage,
        vehicle.ownerName,
        vehicle.ownerEmail,
        vehicle.ownerPhone,
        vehicle.insuranceCompany,
        vehicle.odometerReading,
        vehicle.status,
        vehicle.imagePath,
        vehicle.timeText,
        vehicle.manufacturingYear,
        vehicle.engineType,
        vehicle.lastServiceDate,
        vehicle.id,
      ],
    );
    return result.affectedRows ?? 0;
  }

  static Future<int> deleteVehicle(int id) async {
    final conn = await connection;
    final result = await conn.query('DELETE FROM Vehicles WHERE ID = ?', [id]);
    return result.affectedRows ?? 0;
  }

  // ─── SERVICES ─────────────────────────────────────────────────────────────

  static Future<int> insertService(Service service) async {
    final conn = await connection;
    final subServicesJson = jsonEncode(
      service.subServices.map((s) => s.toJson()).toList(),
    );
    final result = await conn.query(
      '''
      INSERT INTO Services (nameEn, nameAr, imagePath, category, subServices, price, location, isActive)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    ''',
      [
        service.nameEn,
        service.nameAr,
        service.imagePath,
        service.category,
        subServicesJson,
        service.price,
        service.location,
        service.isActive ? 1 : 0,
      ],
    );
    return result.insertId ?? -1;
  }

  static Future<List<Service>> getServices() async {
    final conn = await connection;
    final results = await conn.query('SELECT * FROM Services');
    return results.map((row) {
      final map = _rowToMap(row, results.fields);
      // Decode subServices JSON string
      if (map['subServices'] != null && map['subServices'] is String) {
        try {
          map['subServices'] = jsonDecode(map['subServices'] as String);
        } catch (_) {
          map['subServices'] = [];
        }
      } else {
        map['subServices'] = [];
      }
      // Convert tinyint → bool
      if (map['isActive'] is int) {
        map['isActive'] = (map['isActive'] as int) == 1;
      }
      return Service.fromJson(map);
    }).toList();
  }

  static Future<int> updateService(Service service) async {
    final conn = await connection;
    final subServicesJson = jsonEncode(
      service.subServices.map((s) => s.toJson()).toList(),
    );
    final result = await conn.query(
      '''
      UPDATE Services SET
        nameEn=?, nameAr=?, imagePath=?, category=?, subServices=?,
        price=?, location=?, isActive=?
      WHERE id=?
    ''',
      [
        service.nameEn,
        service.nameAr,
        service.imagePath,
        service.category,
        subServicesJson,
        service.price,
        service.location,
        service.isActive ? 1 : 0,
        service.id,
      ],
    );
    return result.affectedRows ?? 0;
  }

  static Future<int> deleteService(int id) async {
    final conn = await connection;
    final result = await conn.query('DELETE FROM Services WHERE id = ?', [id]);
    return result.affectedRows ?? 0;
  }

  // ─── SERVICE RECORDS ──────────────────────────────────────────────────────

  static Future<int> insertServiceRecord(ServiceRecord record) async {
    final conn = await connection;
    final result = await conn.query(
      '''
      INSERT INTO ServiceRecords (
        Date, Type, Cost, Paid, Debt, Tags, Service_ID, Vehicle_ID, User_ID,
        Service_Name_En, Service_Name_Ar, Owner_Name,
        Subservices_ID, Subservices_Name_En, Subservices_Name_Ar, Invoice_ID
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''',
      [
        record.date,
        record.type,
        record.cost,
        record.paid,
        record.debt,
        null, // tags — not serialised yet
        record.service_id,
        record.vehicle_id,
        record.user_id,
        record.service_name_en,
        record.service_name_ar,
        record.owner_name,
        record.subservices_id,
        record.subservices_name_en,
        record.subservices_name_ar,
        record.invoiceId,
      ],
    );
    return result.insertId ?? -1;
  }

  static Future<List<ServiceRecord>> getServiceRecords() async {
    final conn = await connection;
    final results = await conn.query('SELECT * FROM ServiceRecords');
    return results
        .map((row) => ServiceRecord.fromJson(_rowToMap(row, results.fields)))
        .toList();
  }

  static Future<List<ServiceRecord>> getServiceRecordsByVehicleId(
    int vehicleId,
  ) async {
    final conn = await connection;
    final results = await conn.query(
      'SELECT * FROM ServiceRecords WHERE Vehicle_ID = ?',
      [vehicleId],
    );
    return results
        .map((row) => ServiceRecord.fromJson(_rowToMap(row, results.fields)))
        .toList();
  }

  static Future<List<ServiceRecord>> getServiceRecordsByInvoiceId(
    int invoiceId,
  ) async {
    final conn = await connection;
    final results = await conn.query(
      'SELECT * FROM ServiceRecords WHERE Invoice_ID = ?',
      [invoiceId],
    );
    return results
        .map((row) => ServiceRecord.fromJson(_rowToMap(row, results.fields)))
        .toList();
  }

  static Future<int> deleteServiceRecord(int id) async {
    final conn = await connection;
    final result = await conn.query('DELETE FROM ServiceRecords WHERE ID = ?', [
      id,
    ]);
    return result.affectedRows ?? 0;
  }

  // ─── INVOICES ─────────────────────────────────────────────────────────────

  static Future<int> insertInvoice(Map<String, dynamic> invoiceData) async {
    final conn = await connection;
    final result = await conn.query(
      '''
      INSERT INTO Invoices (Date, Invoice_Number, Tax_Number, Total_Amount, Discount_Amount, Notes, Vehicle_ID)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    ''',
      [
        invoiceData['Date'],
        invoiceData['Invoice_Number'],
        invoiceData['Tax_Number'],
        invoiceData['Total_Amount'],
        invoiceData['Discount_Amount'],
        invoiceData['Notes'],
        invoiceData['Vehicle_ID'],
      ],
    );
    return result.insertId ?? -1;
  }

  static Future<List<Map<String, dynamic>>> getInvoices() async {
    final conn = await connection;
    final results = await conn.query(
      'SELECT * FROM Invoices ORDER BY Date DESC',
    );
    return results.map((row) => _rowToMap(row, results.fields)).toList();
  }

  static Future<List<Map<String, dynamic>>> getInvoicesWithVehicles() async {
    final conn = await connection;
    final results = await conn.query('''
      SELECT
        i.ID, i.Date, i.Invoice_Number, i.Tax_Number,
        i.Total_Amount, i.Discount_Amount, i.Notes, i.Vehicle_ID,
        v.Owner_Name, v.Make, v.Model, v.License_Plate_Number, v.Year, v.Color
      FROM Invoices i
      LEFT JOIN Vehicles v ON i.Vehicle_ID = v.ID
      ORDER BY i.Date DESC
    ''');
    return results.map((row) => _rowToMap(row, results.fields)).toList();
  }

  static Future<List<Map<String, dynamic>>> getInvoicesByVehicleId(
    int vehicleId,
  ) async {
    final conn = await connection;
    final results = await conn.query(
      'SELECT * FROM Invoices WHERE Vehicle_ID = ? ORDER BY Date DESC',
      [vehicleId],
    );
    return results.map((row) => _rowToMap(row, results.fields)).toList();
  }

  static Future<Map<String, dynamic>?> getInvoiceById(int id) async {
    final conn = await connection;
    final results = await conn.query('SELECT * FROM Invoices WHERE ID = ?', [
      id,
    ]);
    if (results.isEmpty) return null;
    return _rowToMap(results.first, results.fields);
  }

  static Future<int> deleteInvoice(int id) async {
    final conn = await connection;
    // Also delete related service records (same behaviour as SqliteHelper)
    await conn.query('DELETE FROM ServiceRecords WHERE Invoice_ID = ?', [id]);
    final result = await conn.query('DELETE FROM Invoices WHERE ID = ?', [id]);
    return result.affectedRows ?? 0;
  }

  // ─── APPOINTMENTS ─────────────────────────────────────────────────────────

  static Future<int> insertAppointment(AppointmentModel appointment) async {
    final conn = await connection;
    final result = await conn.query(
      '''
      INSERT INTO Appointments (Vehicle_ID, Appointment_Date, Appointment_Time, Notes, Status)
      VALUES (?, ?, ?, ?, ?)
    ''',
      [
        appointment.vehicleId,
        appointment.appointmentDate,
        appointment.appointmentTime,
        appointment.notes,
        appointment.status ?? 'Pending',
      ],
    );
    return result.insertId ?? -1;
  }

  static Future<List<AppointmentModel>> getAppointments() async {
    final conn = await connection;
    final results = await conn.query(
      'SELECT * FROM Appointments ORDER BY Appointment_Date ASC, Appointment_Time ASC',
    );
    return results
        .map((row) => AppointmentModel.fromJson(_rowToMap(row, results.fields)))
        .toList();
  }

  static Future<List<AppointmentModel>> getAppointmentsByVehicleId(
    int vehicleId,
  ) async {
    final conn = await connection;
    final results = await conn.query(
      'SELECT * FROM Appointments WHERE Vehicle_ID = ? ORDER BY Appointment_Date ASC, Appointment_Time ASC',
      [vehicleId],
    );
    return results
        .map((row) => AppointmentModel.fromJson(_rowToMap(row, results.fields)))
        .toList();
  }

  static Future<int> updateAppointment(AppointmentModel appointment) async {
    final conn = await connection;
    final result = await conn.query(
      '''
      UPDATE Appointments SET
        Vehicle_ID=?, Appointment_Date=?, Appointment_Time=?, Notes=?, Status=?
      WHERE ID=?
    ''',
      [
        appointment.vehicleId,
        appointment.appointmentDate,
        appointment.appointmentTime,
        appointment.notes,
        appointment.status,
        appointment.id,
      ],
    );
    return result.affectedRows ?? 0;
  }

  static Future<int> deleteAppointment(int id) async {
    final conn = await connection;
    final result = await conn.query('DELETE FROM Appointments WHERE ID = ?', [
      id,
    ]);
    return result.affectedRows ?? 0;
  }
}
