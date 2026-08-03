import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/expense.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expense_tracker.db');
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
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        category TEXT NOT NULL,
        note TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        category TEXT PRIMARY KEY,
        monthlyLimit REAL NOT NULL
      )
    ''');

    // Pre-populate some default budget limits
    await db.insert('budgets', {'category': 'Food', 'monthlyLimit': 500.0});
    await db.insert('budgets', {'category': 'Transport', 'monthlyLimit': 200.0});
    await db.insert('budgets', {'category': 'Bills', 'monthlyLimit': 300.0});
    await db.insert('budgets', {'category': 'Shopping', 'monthlyLimit': 250.0});
  }

  // --- EXPENSES CRUD ---
  Future<int> insertExpense(Expense expense) async {
    final db = await instance.database;
    return await db.insert('expenses', expense.toMap());
  }

  Future<List<Expense>> getAllExpenses() async {
    final db = await instance.database;
    final result = await db.query('expenses', orderBy: 'date DESC');
    return result.map((json) => Expense.fromMap(json)).toList();
  }

  Future<int> updateExpense(Expense expense) async {
    final db = await instance.database;
    return await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<int> deleteExpense(int id) async {
    final db = await instance.database;
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // --- BUDGETS CRUD ---
  Future<void> setBudget(String category, double monthlyLimit) async {
    final db = await instance.database;
    await db.insert(
      'budgets',
      {'category': category, 'monthlyLimit': monthlyLimit},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, double>> getBudgets() async {
    final db = await instance.database;
    final result = await db.query('budgets');
    final Map<String, double> budgetMap = {};
    for (var row in result) {
      budgetMap[row['category'] as String] = (row['monthlyLimit'] as num).toDouble();
    }
    return budgetMap;
  }
}
