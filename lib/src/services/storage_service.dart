import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/pos_models.dart';
import '../core/exceptions.dart';

abstract class IStorageService {
  Future<void> init();
  Future<List<Product>> getProducts();
  Future<void> saveProduct(Product product);
  Future<void> deleteProduct(String id);
  Future<void> saveOrder(Order order);
  Future<List<Order>> getOrders();
}

class SqlLocalJoinStorageService implements IStorageService {
  Database? _db;

  @override
  Future<void> init() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'pos_local_db.db');

      _db = await openDatabase(
        path,
        version: 1,
        onCreate: (Database db, int version) async {
          await db.execute('''
            CREATE TABLE products (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              price REAL NOT NULL,
              barcode TEXT NOT NULL,
              categoryId TEXT,
              imageUrl TEXT,
              isTaxable INTEGER NOT NULL
            )
          ''');

          await db.execute('''
            CREATE TABLE orders (
              id TEXT PRIMARY KEY,
              createdAt TEXT NOT NULL,
              totalAmount REAL NOT NULL,
              taxAmount REAL NOT NULL,
              discountAmount REAL NOT NULL,
              status TEXT NOT NULL,
              customerId TEXT
            )
          ''');
        },
      );
    } catch (e) {
      throw StorageException('Failed to initialize local database: $e');
    }
  }

  @override
  Future<List<Product>> getProducts() async {
    if (_db == null) throw StorageException('Database not initialized');
    final List<Map<String, dynamic>> maps = await _db!.query('products');
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  @override
  Future<void> saveProduct(Product product) async {
    if (_db == null) throw StorageException('Database not initialized');
    await _db!.insert(
      'products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteProduct(String id) async {
    if (_db == null) throw StorageException('Database not initialized');
    await _db!.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> saveOrder(Order order) async {
    if (_db == null) throw StorageException('Database not initialized');
    await _db!.insert(
      'orders',
      {
        'id': order.id,
        'createdAt': order.createdAt.toIso8601String(),
        'totalAmount': order.totalAmount,
        'taxAmount': order.taxAmount,
        'discountAmount': order.discountAmount,
        'status': order.status.name,
        'customerId': order.customerId,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<Order>> getOrders() async {
    if (_db == null) throw StorageException('Database not initialized');
    final List<Map<String, dynamic>> maps = await _db!.query('orders', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) {
      return Order(
        id: maps[i]['id'],
        items: const [], // Simplified for demo purposes
        createdAt: DateTime.parse(maps[i]['createdAt']),
        totalAmount: maps[i]['totalAmount'],
        taxAmount: maps[i]['taxAmount'],
        discountAmount: maps[i]['discountAmount'],
        status: PaymentStatus.values.firstWhere((e) => e.name == maps[i]['status']),
        customerId: maps[i]['customerId'],
      );
    });
  }
}
