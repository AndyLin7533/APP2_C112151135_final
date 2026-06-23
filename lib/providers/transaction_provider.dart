import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/monthly_stats.dart';
import '../models/yearly_stats.dart';
import '../services/database_helper.dart';
import '../core/app_colors.dart';

class TransactionProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<TransactionModel> _recentTransactions = [];
  List<TransactionModel> _filteredTransactions = [];
  double _monthlyIncome = 0;
  double _monthlyExpense = 0;
  bool _isLoading = false;
  int _updateStamp = 0;

  List<TransactionModel> get recentTransactions => _recentTransactions;
  List<TransactionModel> get filteredTransactions => _filteredTransactions;
  double get monthlyIncome => _monthlyIncome;
  double get monthlyExpense => _monthlyExpense;
  bool get isLoading => _isLoading;
  int get updateStamp => _updateStamp;

  Future<void> loadHomeData() async {
    _isLoading = true;
    notifyListeners();
    final now = DateTime.now();
    final pattern = '${now.year}-${now.month.toString().padLeft(2, '0')}-%';
    _monthlyIncome = await _db.getMonthlyTotal(pattern, 'income');
    _monthlyExpense = await _db.getMonthlyTotal(pattern, 'expense');
    _recentTransactions = await _db.getRecentTransactions(limit: 20);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadFilteredTransactions(String start, String end,
      {String? type, int? categoryId}) async {
    _filteredTransactions = await _db.getTransactionsByDateRange(start, end,
        type: type, categoryId: categoryId);
    notifyListeners();
  }

  Future<void> addTransaction(TransactionModel t) async {
    await _db.insertTransaction(t);
    _updateStamp++;
    await loadHomeData();
  }

  Future<void> updateTransaction(TransactionModel t) async {
    await _db.updateTransaction(t);
    _updateStamp++;
    await loadHomeData();
  }

  Future<void> deleteTransaction(int id) async {
    await _db.deleteTransaction(id);
    _updateStamp++;
    await loadHomeData();
  }

  Future<void> deleteTransactions(List<int> ids) async {
    await _db.deleteTransactions(ids);
    _updateStamp++;
    await loadHomeData();
  }

  Future<List<BarChartGroupData>> buildBarChartData() async {
    final rows = await _db.getLast6MonthsExpenses();
    if (rows.every((r) => (r['total'] as double) == 0)) return [];
    return rows.asMap().entries.map((e) {
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: e.value['total'] as double,
            color: AppColors.primary,
            width: 18,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    }).toList();
  }

  Future<List<CategoryPieData>> buildPieChartData(
      List<CategoryModel> categories,
      {int? year, int? month, int? day, String type = 'expense'}) async {
    final now = DateTime.now();
    final y = year ?? now.year;
    final String pattern;
    if (day != null && month != null) {
      pattern = '$y-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
    } else if (month != null) {
      pattern = '$y-${month.toString().padLeft(2, '0')}-%';
    } else {
      pattern = '$y-%';
    }
    final catExpenses = await _db.getMonthlyCategoryExpenses(pattern, type: type);

    const pieColors = [
      AppColors.primary,       // 淺青
      Color(0xFF2196F3),       // 藍
      Color(0xFF9C27B0),       // 紫
      Color(0xFFFF9800),       // 橘
      Color(0xFFE91E63),       // 粉紅
      Color(0xFF009688),       // 深青
      Color(0xFFFF5722),       // 深橘紅
      Color(0xFF607D8B),       // 藍灰
      Color(0xFF8BC34A),       // 草綠
      Color(0xFFFFEB3B),       // 黃
    ];

    final total = catExpenses.values.fold(0.0, (a, b) => a + b);
    final typedCategories = categories.where((c) => c.type == type).toList();

    int colorIdx = 0;
    return typedCategories.map((cat) {
      final value = catExpenses[cat.id] ?? 0.0;
      final pct = total > 0 ? value / total * 100 : 0.0;
      final color = pieColors[colorIdx++ % pieColors.length];
      return CategoryPieData(
          name: cat.name, value: value, percentage: pct, color: color);
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getLast6MonthsRaw() async {
    return _db.getLast6MonthsExpenses();
  }

  Future<MonthlyStats> getMonthlyStats(
      int year, int month, List<CategoryModel> categories) async {
    final pattern = '$year-${month.toString().padLeft(2, '0')}-%';
    final income = await _db.getMonthlyTotal(pattern, 'income');
    final expense = await _db.getMonthlyTotal(pattern, 'expense');
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final avgDaily = daysInMonth > 0 ? expense / daysInMonth : 0.0;
    final topCatId = await _db.getTopExpenseCategoryId(pattern);
    final topCat = topCatId != null
        ? categories.cast<CategoryModel?>().firstWhere(
            (c) => c?.id == topCatId,
            orElse: () => null)
        : null;
    final largestTx = await _db.getLargestExpense(pattern);
    final largestCat = largestTx?.categoryId != null
        ? categories.cast<CategoryModel?>().firstWhere(
            (c) => c?.id == largestTx!.categoryId,
            orElse: () => null)
        : null;
    return MonthlyStats(
      income: income,
      expense: expense,
      balance: income - expense,
      avgDailyExpense: avgDaily,
      topCategoryName: topCat?.name,
      largestExpense: largestTx,
      largestCategoryName: largestCat?.name,
    );
  }

  Future<List<double>> getDailyExpenseList(int year, int month) async {
    final dailyMap = await _db.getDailyExpenses(year, month);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    return List.generate(daysInMonth, (i) => dailyMap[i + 1] ?? 0.0);
  }

  Future<YearlyStats> getYearlyStats(
      int year, List<CategoryModel> categories) async {
    final income = await _db.getYearlyTotal(year, 'income');
    final expense = await _db.getYearlyTotal(year, 'expense');
    final monthly = await _db.getYearlyMonthlyExpenses(year);
    double topAmount = 0;
    int? topMonth;
    for (int i = 0; i < monthly.length; i++) {
      if (monthly[i] > topAmount) {
        topAmount = monthly[i];
        topMonth = i + 1;
      }
    }
    final largestTx = await _db.getLargestExpenseOfYear(year);
    final largestCat = largestTx?.categoryId != null
        ? categories.cast<CategoryModel?>().firstWhere(
            (c) => c?.id == largestTx!.categoryId,
            orElse: () => null)
        : null;
    return YearlyStats(
      income: income,
      expense: expense,
      balance: income - expense,
      avgMonthlyExpense: expense / 12,
      topMonth: topAmount > 0 ? topMonth : null,
      topMonthAmount: topAmount,
      largestExpense: largestTx,
      largestCategoryName: largestCat?.name,
    );
  }

  Future<List<double>> getYearlyMonthlyExpenseList(int year) async {
    return _db.getYearlyMonthlyExpenses(year);
  }

  Future<List<CategoryComparisonItem>> getCategoryComparisonData(
      int year, int month, List<CategoryModel> categories) async {
    final currentPattern = '$year-${month.toString().padLeft(2, '0')}-%';

    final prevDate = month == 1 ? DateTime(year - 1, 12) : DateTime(year, month - 1);
    final prevPattern =
        '${prevDate.year}-${prevDate.month.toString().padLeft(2, '0')}-%';

    final current = await _db.getMonthlyCategoryExpenses(currentPattern);
    final previous = await _db.getMonthlyCategoryExpenses(prevPattern);
    final averages = await _db.getCategoryMonthlyAverages();

    final expenseCategories =
        categories.where((c) => c.type == 'expense').toList();

    final items = expenseCategories
        .map((cat) => CategoryComparisonItem(
              name: cat.name,
              current: current[cat.id] ?? 0.0,
              previous: previous[cat.id] ?? 0.0,
              average: averages[cat.id] ?? 0.0,
            ))
        .toList();

    items.sort((a, b) => b.current.compareTo(a.current));
    return items;
  }

  Future<MonthlyStats> getDayStats(
      int year, int month, int day, List<CategoryModel> categories) async {
    final dateStr =
        '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
    final income = await _db.getMonthlyTotal(dateStr, 'income');
    final expense = await _db.getMonthlyTotal(dateStr, 'expense');
    final topCatId = await _db.getTopExpenseCategoryId(dateStr);
    final topCat = topCatId != null
        ? categories.cast<CategoryModel?>().firstWhere(
            (c) => c?.id == topCatId,
            orElse: () => null)
        : null;
    final largestTx = await _db.getLargestExpense(dateStr);
    final largestCat = largestTx?.categoryId != null
        ? categories.cast<CategoryModel?>().firstWhere(
            (c) => c?.id == largestTx!.categoryId,
            orElse: () => null)
        : null;
    return MonthlyStats(
      income: income,
      expense: expense,
      balance: income - expense,
      topCategoryName: topCat?.name,
      largestExpense: largestTx,
      largestCategoryName: largestCat?.name,
    );
  }
}

class CategoryComparisonItem {
  final String name;
  final double current;
  final double previous;
  final double average;

  const CategoryComparisonItem({
    required this.name,
    required this.current,
    required this.previous,
    required this.average,
  });
}

class CategoryPieData {
  final String name;
  final double value;
  final double percentage;
  final Color color;

  const CategoryPieData({
    required this.name,
    required this.value,
    required this.percentage,
    required this.color,
  });
}
