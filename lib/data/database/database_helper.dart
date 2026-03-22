import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/order_model.dart';

class DatabaseHelper {
  // Using Singleton Pattern just one instance of database
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => instance;

  // if it exist just get or create.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialize database
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'laundry.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTable,
    );
  }

  // Create database table
  Future<void> _createTable(Database db, int version) async {
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_name TEXT NOT NULL,
        phone_number TEXT NOT NULL,
        service_type TEXT NOT NULL,
        number_of_items INTEGER NOT NULL,
        price_per_item REAL NOT NULL,
        total_price REAL NOT NULL,
        status TEXT NOT NULL DEFAULT 'Received',
        created_at TEXT NOT NULL
      )
    ''');
  }

  // Add order
  Future<int> insertOrder(OrderModel order) async {
    final db = await database;
    return await db.insert('orders', order.toMap());
  }

  // Get all orders
  Future<List<OrderModel>> getAllOrders() async {
    final db = await database;
    final maps = await db.query(
      'orders',
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => OrderModel.fromMap(map)).toList();
  }

  // Search by Name or ID
  Future<List<OrderModel>> searchOrders(String query) async {
    final db = await database;
    List<Map<String, dynamic>> maps;

    if (int.tryParse(query) != null) {
      // Search by ID
      maps = await db.query(
        'orders',
        where: 'id = ?',
        whereArgs: [int.parse(query)],
      );
    } else {
      // Search by name
      maps = await db.query(
        'orders',
        where: 'customer_name LIKE ?',
        whereArgs: ['%$query%'],
      );
    }

    return maps.map((map) => OrderModel.fromMap(map)).toList();
  }

  //Update order status
  Future<int> updateOrderStatus(int id, String newStatus) async {
    final db = await database;
    return await db.update(
      'orders',
      {'status': newStatus},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  //Filter by status
    Future<List<OrderModel>> filterByStatus(String status) async {
    final db = await database;
    final maps = await db.query(
      'orders',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => OrderModel.fromMap(map)).toList();
  }

  // Get Dashboard Stats
  Future<Map<String, dynamic>> getDashboardStats() async {
    final db = await database;

    final countResult = await db.rawQuery('SELECT COUNT(*) as count FROM orders');
    final revenueResult = await db.rawQuery('SELECT SUM(total_price) as revenue FROM orders');

    return {
      'totalOrders': Sqflite.firstIntValue(countResult) ?? 0,
      'totalRevenue': revenueResult.first['revenue'] ?? 0.0,
    };
  }

  // Get Status Counts each
  Future<Map<String, int>> getStatusCounts() async {
    final db = await database;
    final result = await db.rawQuery('''
    SELECT status, COUNT(*) as count FROM orders GROUP BY status
  ''');

    final Map<String, int> counts = {
      'All': 0,
      'Received': 0,
      'Washing': 0,
      'Ready': 0,
      'Delivered': 0,
    };

    for (var row in result) {
      counts[row['status'] as String] = row['count'] as int;
    }

    counts['All'] = counts.values.fold(0, (a, b) => a + b);

    return counts;
  }


}
