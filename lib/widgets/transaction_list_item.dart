import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../core/app_colors.dart';
import '../core/category_icons.dart';
import '../core/formatters.dart';

class TransactionListItem extends StatelessWidget {
  final TransactionModel transaction;
  final CategoryModel? category;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isSelectable;
  final bool isSelected;
  final VoidCallback? onToggleSelect;

  const TransactionListItem({
    super.key,
    required this.transaction,
    this.category,
    this.onTap,
    this.onLongPress,
    this.isSelectable = false,
    this.isSelected = false,
    this.onToggleSelect,
  });

  String _truncateNote(String note) =>
      note.length > 5 ? '${note.substring(0, 5)}...' : note;

  String _formatPrice(double value) => AppFormatters.unitPrice(value);
  String _formatTotal(double value) => AppFormatters.amount(value);

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final isIncome = transaction.type == 'income';
    final amountColor = isIncome ? AppColors.income : AppColors.expense;
    final sign = isIncome ? '+' : '-';
    final catName = category?.name;
    final iconData = CategoryIcons.getIcon(catName);
    final iconColor = CategoryIcons.getColor(catName);
    final qty = transaction.quantity;
    final totalText = '$sign\$${_formatTotal(transaction.amount)}';

    return GestureDetector(
      onLongPress: isSelectable ? null : onLongPress,
      onTap: isSelectable ? onToggleSelect : onTap,
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        color: isSelected ? primary.withValues(alpha: 0.08) : null,
        child: ListTile(
          leading: Stack(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconColor.withValues(
                      alpha: isSelectable ? 0.08 : 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  iconData,
                  color: isSelectable
                      ? iconColor.withValues(alpha: 0.5)
                      : iconColor,
                  size: 24,
                ),
              ),
              if (isSelectable)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? primary : Colors.white,
                      border: Border.all(
                        color: isSelected
                            ? primary
                            : Colors.grey.shade400,
                        width: 1.5,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check,
                            size: 11, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
          title: Text(
            catName ?? '未分類',
            style: const TextStyle(fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            transaction.note?.isNotEmpty == true
                ? '${transaction.date}  ${_truncateNote(transaction.note!)}'
                : transaction.date,
            style:
                TextStyle(fontSize: 12, color: Colors.grey.shade500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: qty > 1
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${_formatPrice(transaction.unitPrice)} ×$qty',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          totalText,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: amountColor,
                          ),
                          maxLines: 1,
                        ),
                      ),
                    ],
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      totalText,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: amountColor,
                      ),
                      maxLines: 1,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
