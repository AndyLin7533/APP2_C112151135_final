import 'transaction_model.dart';

class MonthlyStats {
  final double income;
  final double expense;
  final double balance;
  final double avgDailyExpense;
  final String? topCategoryName;
  final TransactionModel? largestExpense;
  final String? largestCategoryName;

  const MonthlyStats({
    this.income = 0,
    this.expense = 0,
    this.balance = 0,
    this.avgDailyExpense = 0,
    this.topCategoryName,
    this.largestExpense,
    this.largestCategoryName,
  });
}
