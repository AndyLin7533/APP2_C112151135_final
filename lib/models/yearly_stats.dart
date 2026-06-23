import 'transaction_model.dart';

class YearlyStats {
  final double income;
  final double expense;
  final double balance;
  final double avgMonthlyExpense;
  final int? topMonth;
  final double topMonthAmount;
  final TransactionModel? largestExpense;
  final String? largestCategoryName;

  const YearlyStats({
    this.income = 0,
    this.expense = 0,
    this.balance = 0,
    this.avgMonthlyExpense = 0,
    this.topMonth,
    this.topMonthAmount = 0,
    this.largestExpense,
    this.largestCategoryName,
  });
}
