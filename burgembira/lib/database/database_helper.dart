import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance =
      DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('burgembira.db');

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

  Future<void> _createDB(
      Database db, int version) async {
    await db.execute('''
CREATE TABLE users(
id INTEGER PRIMARY KEY AUTOINCREMENT,
name TEXT NOT NULL,
email TEXT UNIQUE NOT NULL,
password TEXT NOT NULL,
role TEXT NOT NULL
)
''');

    await db.execute('''
CREATE TABLE menu(
id INTEGER PRIMARY KEY AUTOINCREMENT,
name TEXT NOT NULL,
price REAL NOT NULL,
category TEXT NOT NULL
)
''');

    await db.execute('''
CREATE TABLE orders(
id INTEGER PRIMARY KEY AUTOINCREMENT,
userId INTEGER NOT NULL,
total REAL NOT NULL,
status TEXT DEFAULT 'Preparing',
estimatedTime INTEGER DEFAULT 15,
orderDate TEXT NOT NULL
)
''');

    await db.execute('''
CREATE TABLE order_items(
id INTEGER PRIMARY KEY AUTOINCREMENT,
orderId INTEGER NOT NULL,
menuId INTEGER NOT NULL,
quantity INTEGER NOT NULL,
subtotal REAL NOT NULL
)
''');

    await _seedData(db);
  }

  Future<int> registerUser(
  String name,
  String email,
  String password,
) async {
  final db = await database;

  return await db.insert(
    'users',
    {
      'name': name,
      'email': email,
      'password': password,
      'role': 'customer',
    },
  );
}

  Future<Map<String, dynamic>?> login(
  String email,
  String password,
) async {
  final db = await database;

  final result = await db.query(
    'users',
    where: 'email=? AND password=?',
    whereArgs: [email, password],
  );

  if (result.isNotEmpty) {
    return result.first;
  }

  return null;
}

Future<List<Map<String, dynamic>>>
    getMenuItems() async {
  final db = await database;

  return await db.query('menu');
}

Future<List<Map<String, dynamic>>>
    getCustomers() async {
  final db = await database;

  return await db.query(
    'users',
    where: 'role=?',
    whereArgs: ['customer'],
  );
}

Future<List<Map<String, dynamic>>>
getActiveOrders() async {
  final db = await database;

  return await db.query(
    'orders',
    where: 'status != ?',
    whereArgs: ['Completed'],
    orderBy: 'id DESC',
  );
}

Future<List<Map<String, dynamic>>>
getOrderHistory() async {
  final db = await database;

  return await db.query(
    'orders',
    where: 'status = ?',
    whereArgs: ['Completed'],
    orderBy: 'id DESC',
  );
}

Future<int> updateOrderStatus(
  int orderId,
  String status,
) async {
  final db = await database;

  return await db.update(
    'orders',
    {
      'status': status,
    },
    where: 'id=?',
    whereArgs: [orderId],
  );
}

Future<int> createOrder({
  required int userId,
  required double total,
}) async {
  final db = await database;

  return await db.insert(
    'orders',
    {
      'userId': userId,
      'total': total,
      'status': 'Preparing',
      'estimatedTime': 15,
      'orderDate': DateTime.now().toString(),
    },
  );
}

Future<int> addOrderItem({
  required int orderId,
  required int menuId,
  required int quantity,
  required double subtotal,
}) async {
  final db = await database;

  return await db.insert(
    'order_items',
    {
      'orderId': orderId,
      'menuId': menuId,
      'quantity': quantity,
      'subtotal': subtotal,
    },
  );
}

Future<List<Map<String, dynamic>>> getActiveOrdersByUser(
  int userId,
) async {
  final db = await database;

  return await db.query(
    'orders',
    where: 'userId = ? AND status != ?',
    whereArgs: [userId, 'Completed'],
    orderBy: 'id DESC',
  );
}

Future<List<Map<String, dynamic>>> getOrderItems(
  int orderId,
) async {
  final db = await database;

  return await db.rawQuery('''
SELECT
order_items.*,
menu.name
FROM order_items
INNER JOIN menu
ON menu.id = order_items.menuId
WHERE order_items.orderId = ?
''', [orderId]);
}

Future<List<Map<String, dynamic>>> getCompletedOrdersByUser(
  int userId,
) async {
  final db = await database;

  return await db.query(
    'orders',
    where: 'userId = ? AND status = ?',
    whereArgs: [userId, 'Completed'],
    orderBy: 'id DESC',
  );
}

Future<void> close() async {
  final db = await database;
  await db.close();
}

  Future<void> _seedData(Database db) async {
    // Default Admin

    await db.insert('users', {
      'name': 'Admin',
      'email': 'admin@burgembira.com',
      'password': '123456',
      'role': 'admin',
    });

    // Foods

    await db.insert('menu', {
      'name': 'Burger Ayam Special',
      'price': 12.00,
      'category': 'Food',
    });

    await db.insert('menu', {
      'name': 'Burger Daging Cheese',
      'price': 15.00,
      'category': 'Food',
    });

    // Drinks

    await db.insert('menu', {
      'name': 'Iced Lemon Tea',
      'price': 4.00,
      'category': 'Drink',
    });

    await db.insert('menu', {
      'name': 'Chocolate Milkshake',
      'price': 7.00,
      'category': 'Drink',
    });
  }
}