import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('chalo_dukaan.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT';
    const integerType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';
    const boolType = 'INTEGER NOT NULL DEFAULT 0';

    await db.execute('''
      CREATE TABLE bills (
        id $idType,
        total_amount $realType,
        created_at $textType,
        customer_name $textType,
        customer_phone $textType,
        is_shared $boolType,
        is_printed $boolType
      )
    ''');

    await db.execute('''
      CREATE TABLE bill_items (
        id $idType,
        bill_id $textType,
        item_name $textType,
        quantity $integerType,
        rate $realType,
        amount $realType,
        created_at $textType,
        FOREIGN KEY (bill_id) REFERENCES bills (id)
          ON DELETE CASCADE
      )
    ''');

    // Create indexes for better performance
    await db.execute('''
      CREATE INDEX idx_bill_items_bill_id ON bill_items (bill_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_bills_created_at ON bills (created_at)
    ''');
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }

  Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'chalo_dukaan.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}