import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' hide Transaction;
import '../models/transaction_model.dart';
import '../../../features/budget/data/models/budget_model.dart';

class DatabaseService extends ChangeNotifier {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _db;

  List<Transaction> _transactions = [];
  List<Budget> _budgets = [];

  String? _username;
  bool _isDarkMode = false;
  String _currencySymbol = '₺';

  List<Transaction> get transactions => _transactions;
  List<Budget> get budgets => _budgets;

  String? get username => _username;
  bool get isDarkMode => _isDarkMode;
  String get currencySymbol => _currencySymbol;

  double get totalIncome {
    return _transactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpense {
    return _transactions
        .where((t) => !t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalBalance => totalIncome - totalExpense;

  // Generate 7-day data for charts (Monday to Sunday of the current week)
  List<double> get weeklyIncomeData {
    final list = List.filled(7, 0.0);
    final now = DateTime.now();
    // Monday of this week
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeek = DateTime(monday.year, monday.month, monday.day);
    
    for (var tx in _transactions) {
      if (tx.isIncome && tx.date.isAfter(startOfWeek.subtract(const Duration(seconds: 1)))) {
        final difference = tx.date.difference(startOfWeek).inDays;
        if (difference >= 0 && difference < 7) {
          list[difference] += tx.amount;
        }
      }
    }
    return list;
  }

  List<double> get weeklyExpenseData {
    final list = List.filled(7, 0.0);
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeek = DateTime(monday.year, monday.month, monday.day);
    
    for (var tx in _transactions) {
      if (!tx.isIncome && tx.date.isAfter(startOfWeek.subtract(const Duration(seconds: 1)))) {
        final difference = tx.date.difference(startOfWeek).inDays;
        if (difference >= 0 && difference < 7) {
          list[difference] += tx.amount;
        }
      }
    }
    return list;
  }

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDatabase();
    return _db!;
  }

  Future<Database> initDatabase() async {
    final dbPath = await getDatabasesPath();
    final pathString = join(dbPath, 'pocket_flow.db');

    return await openDatabase(
      pathString,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            amount REAL,
            category TEXT,
            date TEXT,
            is_income INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE budgets (
            category TEXT PRIMARY KEY,
            limit_amount REAL
          )
        ''');

        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT
          )
        ''');

        // Seed default budget limits
        for (var budget in MockBudgetData.defaultBudgets) {
          await db.insert('budgets', budget);
        }

        // No transactions seeded. Users start with an empty database.
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS settings (
              key TEXT PRIMARY KEY,
              value TEXT
            )
          ''');
        }
      },
    );
  }

  Future<void> loadData() async {
    final db = await database;
    
    // Fetch transactions
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      orderBy: 'date DESC',
    );
    _transactions = List.generate(maps.length, (i) => Transaction.fromMap(maps[i]));

    // Fetch budget limits
    final List<Map<String, dynamic>> budgetMaps = await db.query('budgets');
    
    // Calculate spent dynamically per category (based on expenses for the current month)
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    
    _budgets = [];
    for (var bMap in budgetMaps) {
      final category = bMap['category'] as String;
      
      // Calculate total spent for this category in the current month
      final spentMap = await db.rawQuery('''
        SELECT SUM(amount) as total FROM transactions 
        WHERE category = ? AND is_income = 0 AND date >= ?
      ''', [category, firstDayOfMonth.toIso8601String()]);
      
      final double spent = (spentMap.first['total'] as num?)?.toDouble() ?? 0.0;
      
      _budgets.add(Budget.fromMap(bMap, spent: spent));
    }

    // Fetch settings
    final List<Map<String, dynamic>> settingsList = await db.query('settings');
    final settingsMap = {for (var item in settingsList) item['key'] as String: item['value'] as String};
    
    _username = settingsMap['username'];
    _isDarkMode = settingsMap['is_dark_mode'] == 'true';
    _currencySymbol = settingsMap['currency_symbol'] ?? '₺';

    notifyListeners();
  }

  Future<void> setUsername(String? name) async {
    final db = await database;
    _username = name;
    if (name == null) {
      await db.delete('settings', where: 'key = ?', whereArgs: ['username']);
    } else {
      await db.insert(
        'settings',
        {'key': 'username', 'value': name},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await loadData();
  }

  Future<void> setDarkMode(bool value) async {
    final db = await database;
    _isDarkMode = value;
    await db.insert(
      'settings',
      {'key': 'is_dark_mode', 'value': value.toString()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    notifyListeners();
  }

  Future<void> setCurrency(String symbol) async {
    final db = await database;
    _currencySymbol = symbol;
    await db.insert(
      'settings',
      {'key': 'currency_symbol', 'value': symbol},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await loadData();
  }

  Future<void> addTransaction(Transaction tx) async {
    final db = await database;
    await db.insert('transactions', tx.toMap());
    await loadData();
  }

  Future<void> deleteTransaction(int id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
    await loadData();
  }

  Future<void> setBudgetLimit(String category, double limit) async {
    final db = await database;
    await db.insert(
      'budgets',
      {'category': category, 'limit_amount': limit},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await loadData();
  }

  Future<void> resetDatabase() async {
    final db = await database;
    await db.delete('transactions');
    await db.delete('budgets');
    
    // Re-seed budgets
    for (var budget in MockBudgetData.defaultBudgets) {
      await db.insert('budgets', budget);
    }
    
    // No transactions seeded. Database remains empty after reset.

    await loadData();
  }
}
