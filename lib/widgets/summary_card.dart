import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/formatters.dart';

class SummaryCard extends StatelessWidget {
  final double income;
  final double expense;

  const SummaryCard({super.key, required this.income, required this.expense});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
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
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _buildAmountItem(
                label: '本月總收入',
                amount: income,
                color: AppColors.income,
                icon: Icons.arrow_circle_up_rounded,
              ),
            ),
            VerticalDivider(
                color: Colors.grey.shade200, thickness: 1, width: 32),
            Expanded(
              child: _buildAmountItem(
                label: '本月總支出',
                amount: expense,
                color: AppColors.expense,
                icon: Icons.arrow_circle_down_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountItem({
    required String label,
    required double amount,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ],
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            '\$${AppFormatters.amount(amount)}',
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: color),
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}
