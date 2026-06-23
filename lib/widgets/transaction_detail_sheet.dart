import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../core/app_colors.dart';
import '../core/category_icons.dart';
import '../core/formatters.dart';

class TransactionDetailSheet extends StatelessWidget {
  final TransactionModel transaction;
  final CategoryModel? category;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TransactionDetailSheet({
    super.key,
    required this.transaction,
    this.category,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';
    final amountColor = isIncome ? AppColors.income : AppColors.expense;
    final sign = isIncome ? '+' : '-';
    final catName = category?.name;
    final iconData = CategoryIcons.getIcon(catName);
    final iconColor = CategoryIcons.getColor(catName);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 拖曳指示條
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // 分類圖示
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(iconData, color: iconColor, size: 32),
          ),
          const SizedBox(height: 12),

          // 分類名稱
          Text(
            catName ?? '未分類',
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 6),

          // 金額（總計）
          Text(
            '$sign\$${_formatTotal(transaction.amount)}',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: amountColor,
            ),
          ),
          const SizedBox(height: 24),

          // 詳細資訊
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _infoRow(
                  context,
                  icon: isIncome
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  iconColor: amountColor,
                  label: '類型',
                  value: isIncome ? '收入' : '支出',
                ),
                _divider(),
                _infoRow(
                  context,
                  icon: Icons.calendar_today_outlined,
                  iconColor: Colors.grey,
                  label: '日期',
                  value: transaction.date,
                ),
                if (transaction.quantity > 1) ...[
                  _divider(),
                  _infoRow(
                    context,
                    icon: Icons.numbers_rounded,
                    iconColor: Colors.grey,
                    label: '數量',
                    value: '${transaction.quantity} 件',
                  ),
                  _divider(),
                  _infoRow(
                    context,
                    icon: Icons.sell_outlined,
                    iconColor: Colors.grey,
                    label: '單價',
                    value: '\$${_formatPrice(transaction.unitPrice)}',
                  ),
                ],
                if (transaction.note?.isNotEmpty == true) ...[
                  _divider(),
                  _infoRow(
                    context,
                    icon: Icons.notes_rounded,
                    iconColor: Colors.grey,
                    label: '備註',
                    value: transaction.note!,
                    valueAlign: TextAlign.start,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 操作按鈕
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('編輯'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onDelete,
                  icon: Icon(Icons.delete_outline_rounded,
                      size: 18, color: Colors.red.shade400),
                  label: Text('刪除',
                      style: TextStyle(color: Colors.red.shade400)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Colors.red.shade200),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 16, endIndent: 16);

  String _formatPrice(double value) => AppFormatters.unitPrice(value);
  String _formatTotal(double value) => AppFormatters.amount(value);

  Widget _infoRow(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    TextAlign valueAlign = TextAlign.end,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 10),
          Text(label,
              style:
                  TextStyle(fontSize: 14, color: Colors.grey.shade600)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: valueAlign,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
