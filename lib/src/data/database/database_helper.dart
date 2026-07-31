import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../../common/common.dart';
import '../data.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  static const productTable = "products";
  static const databaseName = "inventory.db";
  static const databaseVersion = 1;

  static const seatBookTable = "seat_booking";

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB(databaseName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: databaseVersion,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $productTable(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 0,
        price REAL NOT NULL DEFAULT 0.0
      )
    ''');

    await db.execute('''
      CREATE TABLE $seatBookTable(
        seat_no TEXT PRIMARY KEY,
        status INTEGER NOT NULL DEFAULT 1
     )
  ''');
  }

  /*=================================== product =========================================================*/
  Future<int> addProduct(ProductModel product) async {
    final db = await instance.database;

    return db.insert(
      productTable,
      product.toJson(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<ProductModel>> getProducts() async {
    final db = await instance.database;

    final result = await db.query(productTable, orderBy: "name ASC");

    return result.map((e) => ProductModel.fromJson(e)).toList();
  }

  Future<bool> isProductExists(String name) async {
    final db = await instance.database;

    final result = await db.query(
      productTable,
      where: "LOWER(name)=?",
      whereArgs: [name.toLowerCase().trim()],
    );

    return result.isNotEmpty;
  }

  Future<int> updateProduct(ProductModel product) async {
    final db = await instance.database;

    return db.update(
      productTable,
      product.toJson(),
      where: "id=?",
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await instance.database;

    return db.delete(productTable, where: "id=?", whereArgs: [id]);
  }

  /*=================================== product =========================================================*/

  /*=================================== seat =========================================================*/
  Future<void> bookSeats(List<String> seatsNo) async {
    final db = await instance.database;

    final batch = db.batch();

    for (final seat in seatsNo) {
      batch.insert(seatBookTable, {
        "seat_no": seat,
        "status": SeatStatus.booked.value,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  Future<List<String>> getBookedSeats() async {
    final db = await instance.database;

    final result = await db.query(seatBookTable);

    return result
        .map((e) => e["seat_no"] as String)
        .toList();
  }

  /*=================================== seat =========================================================*/
}
