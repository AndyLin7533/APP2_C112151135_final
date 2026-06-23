import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'budget_app.db');
    return openDatabase(
      path,
      version: 5,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static const _expenseOrder = ['飲食', '交通', '娛樂', '帳單', '購物', '醫療', '其他'];
  static const _incomeOrder = ['薪水', '獎金', '兼職', '投資', '發票', '其他'];

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3 && newVersion >= 3) {
      await db.execute(
          'ALTER TABLE transactions ADD COLUMN quantity INTEGER NOT NULL DEFAULT 1');
    }
    if (oldVersion < 4 && newVersion >= 4) {
      final rows = await db.query('categories',
          where: 'name = ? AND type = ?', whereArgs: ['帳單', 'expense']);
      if (rows.isEmpty) {
        await db.insert('categories', {'name': '帳單', 'type': 'expense'});
      }
    }
    if (oldVersion < 5 && newVersion >= 5) {
      // 加 sort_order 欄位
      await db.execute(
          'ALTER TABLE categories ADD COLUMN sort_order INTEGER NOT NULL DEFAULT 999');
      // 依預設順序設初始值
      for (int i = 0; i < _expenseOrder.length; i++) {
        await db.update('categories', {'sort_order': i},
            where: 'name = ? AND type = ?',
            whereArgs: [_expenseOrder[i], 'expense']);
      }
      for (int i = 0; i < _incomeOrder.length; i++) {
        await db.update('categories', {'sort_order': i},
            where: 'name = ? AND type = ?',
            whereArgs: [_incomeOrder[i], 'income']);
      }
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name VARCHAR(50) NOT NULL,
        type TEXT NOT NULL DEFAULT 'expense',
        sort_order INTEGER NOT NULL DEFAULT 999
      )
    ''');
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        category_id INTEGER,
        date TEXT NOT NULL,
        note TEXT,
        quantity INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (category_id) REFERENCES categories(id)
      )
    ''');
    await db.execute('CREATE INDEX idx_transactions_date ON transactions(date)');
    await db.execute('CREATE INDEX idx_transactions_type ON transactions(type)');
    await _insertDefaultCategories(db);
  }

  Future<void> _insertDefaultCategories(Database db) async {
    for (int i = 0; i < _expenseOrder.length; i++) {
      await db.insert('categories',
          {'name': _expenseOrder[i], 'type': 'expense', 'sort_order': i});
    }
    for (int i = 0; i < _incomeOrder.length; i++) {
      await db.insert('categories',
          {'name': _incomeOrder[i], 'type': 'income', 'sort_order': i});
    }
  }

  // --- Categories ---

  Future<List<CategoryModel>> getAllCategories() async {
    final db = await database;
    final rows =
        await db.query('categories', orderBy: 'sort_order ASC, id ASC');
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<void> updateCategorySortOrders(List<int> orderedIds) async {
    final db = await database;
    final batch = db.batch();
    for (int i = 0; i < orderedIds.length; i++) {
      batch.update('categories', {'sort_order': i},
          where: 'id = ?', whereArgs: [orderedIds[i]]);
    }
    await batch.commit(noResult: true);
  }

  // --- Transaction CRUD ---

  Future<int> insertTransaction(TransactionModel t) async {
    final db = await database;
    return db.insert('transactions', t.toMap());
  }

  Future<int> updateTransaction(TransactionModel t) async {
    final db = await database;
    return db.update('transactions', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteTransactions(List<int> ids) async {
    if (ids.isEmpty) return;
    final db = await database;
    final placeholders = List.filled(ids.length, '?').join(',');
    await db.delete('transactions',
        where: 'id IN ($placeholders)', whereArgs: ids);
  }

  Future<List<TransactionModel>> getRecentTransactions({int limit = 10}) async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
      limit: limit,
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<List<TransactionModel>> getTransactionsByDateRange(
      String start, String end,
      {String? type, int? categoryId}) async {
    final db = await database;
    final conditions = <String>['date >= ?', 'date <= ?'];
    final args = <dynamic>[start, end];
    if (type != null) {
      conditions.add('type = ?');
      args.add(type);
    }
    if (categoryId != null) {
      if (categoryId == -1) {
        conditions.add('category_id IS NULL');
      } else {
        conditions.add('category_id = ?');
        args.add(categoryId);
      }
    }
    final rows = await db.query(
      'transactions',
      where: conditions.join(' AND '),
      whereArgs: args,
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  // --- Aggregations ---

  Future<double> getMonthlyTotal(String monthPattern, String type) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM transactions WHERE type = ? AND date LIKE ?',
      [type, monthPattern],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<Map<int, double>> getMonthlyCategoryExpenses(
      String monthPattern, {String type = 'expense'}) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''SELECT category_id, SUM(amount) as total
         FROM transactions
         WHERE type = ? AND date LIKE ?
         GROUP BY category_id''',
      [type, monthPattern],
    );
    final Map<int, double> result = {};
    for (final row in rows) {
      final catId = row['category_id'] as int? ?? 0;
      result[catId] = (row['total'] as num).toDouble();
    }
    return result;
  }

  Future<double> getYearlyTotal(int year, String type) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM transactions WHERE type = ? AND date LIKE ?',
      [type, '$year-%'],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<List<double>> getYearlyMonthlyExpenses(int year) async {
    final db = await database;
    final List<double> result = List.filled(12, 0.0);
    for (int m = 1; m <= 12; m++) {
      final pattern = '$year-${m.toString().padLeft(2, '0')}-%';
      final rows = await db.rawQuery(
        'SELECT SUM(amount) as total FROM transactions WHERE type = ? AND date LIKE ?',
        ['expense', pattern],
      );
      result[m - 1] = (rows.first['total'] as num?)?.toDouble() ?? 0.0;
    }
    return result;
  }

  Future<TransactionModel?> getLargestExpenseOfYear(int year) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''SELECT * FROM transactions
         WHERE type = 'expense' AND date LIKE ?
         ORDER BY amount DESC LIMIT 1''',
      ['$year-%'],
    );
    if (rows.isEmpty) return null;
    return TransactionModel.fromMap(rows.first as Map<String, dynamic>);
  }

  Future<Map<int, double>> getDailyExpenses(int year, int month) async {
    final db = await database;
    final prefix = '$year-${month.toString().padLeft(2, '0')}-';
    final rows = await db.rawQuery(
      '''SELECT date, SUM(amount) as total
         FROM transactions
         WHERE type = 'expense' AND date LIKE ?
         GROUP BY date''',
      ['$prefix%'],
    );
    final Map<int, double> result = {};
    for (final row in rows) {
      final day = int.parse((row['date'] as String).split('-')[2]);
      result[day] = (row['total'] as num).toDouble();
    }
    return result;
  }

  Future<int?> getTopExpenseCategoryId(String monthPattern) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''SELECT category_id, SUM(amount) as total
         FROM transactions
         WHERE type = 'expense' AND date LIKE ?
         GROUP BY category_id
         ORDER BY total DESC
         LIMIT 1''',
      [monthPattern],
    );
    if (rows.isEmpty) return null;
    return rows.first['category_id'] as int?;
  }

  Future<TransactionModel?> getLargestExpense(String monthPattern) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''SELECT * FROM transactions
         WHERE type = 'expense' AND date LIKE ?
         ORDER BY amount DESC
         LIMIT 1''',
      [monthPattern],
    );
    if (rows.isEmpty) return null;
    return TransactionModel.fromMap(rows.first as Map<String, dynamic>);
  }

  Future<Map<int, double>> getCategoryMonthlyAverages({String type = 'expense'}) async {
    final db = await database;
    final countRows = await db.rawQuery(
      "SELECT COUNT(DISTINCT substr(date, 1, 7)) as cnt FROM transactions WHERE type = ?",
      [type],
    );
    final monthCount = (countRows.first['cnt'] as int?) ?? 0;
    if (monthCount == 0) return {};
    final rows = await db.rawQuery(
      'SELECT category_id, SUM(amount) as total FROM transactions WHERE type = ? GROUP BY category_id',
      [type],
    );
    final Map<int, double> result = {};
    for (final row in rows) {
      final catId = row['category_id'] as int? ?? 0;
      result[catId] = (row['total'] as num).toDouble() / monthCount;
    }
    return result;
  }

  Future<List<Map<String, dynamic>>> getLast6MonthsExpenses() async {
    final db = await database;
    final now = DateTime.now();
    final List<Map<String, dynamic>> results = [];
    for (int i = 5; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      final pattern =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-%';
      final rows = await db.rawQuery(
        'SELECT SUM(amount) as total FROM transactions WHERE type = ? AND date LIKE ?',
        ['expense', pattern],
      );
      results.add({
        'month': '${date.year}-${date.month.toString().padLeft(2, '0')}',
        'total': (rows.first['total'] as num?)?.toDouble() ?? 0.0,
      });
    }
    return results;
  }
}
