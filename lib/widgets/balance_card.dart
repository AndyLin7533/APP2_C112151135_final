import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/formatters.dart';

class BalanceCard extends StatelessWidget {
  final double income;
  final double expense;

  const BalanceCard({super.key, required this.income, required this.expense});

  @override
  Widget build(BuildContext context) {
    final balance = income - expense;
    final isPositive = balance >= 0;
    final color = balance == 0
        ? Colors.grey.shade500
        : isPositive
            ? AppColors.income
            : AppColors.expense;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded,
                  color: color, size: 22),
              const SizedBox(width: 8),
              Text(
                '本月結餘',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: color),
              ),
            ],
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                '${isPositive ? '+' : '-'}\$${AppFormatters.amount(balance.abs())}',
                style: TextStyle(
                    fontSize: 26, fontWeight: FontWeight.bold, color: color),
                maxLines: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
