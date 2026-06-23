import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import '../core/app_colors.dart';

class AddRecordBottomSheet extends StatefulWidget {
  final TransactionModel? existingTransaction;

  const AddRecordBottomSheet({super.key, this.existingTransaction});

  @override
  State<AddRecordBottomSheet> createState() => _AddRecordBottomSheetState();
}

class _AddRecordBottomSheetState extends State<AddRecordBottomSheet> {
  late String _type;
  late DateTime _selectedDate;
  int? _selectedCategoryId;
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  int _quantity = 1;
  String? _amountError;

  bool get _isEdit => widget.existingTransaction != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTransaction;
    _type = existing?.type ?? 'expense';
    _selectedDate = existing != null
        ? DateTime.tryParse(existing.date) ?? DateTime.now()
        : DateTime.now();
    _selectedCategoryId = existing?.categoryId;

    final qty = existing?.quantity ?? 1;
    _quantity = qty.clamp(1, 10);

    // 金額欄位顯示單價
    if (existing != null) {
      final unitPrice = existing.amount / qty;
      _amountController.text = unitPrice == unitPrice.truncateToDouble()
          ? unitPrice.toStringAsFixed(0)
          : unitPrice.toStringAsFixed(2);
    }

    _noteController.text = existing?.note ?? '';
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _submit() async {
    final unitPrice = double.tryParse(_amountController.text.trim());
    if (unitPrice == null || unitPrice <= 0) {
      setState(() => _amountError = '請輸入有效金額');
      return;
    }
    if (unitPrice > 9999999) {
      setState(() => _amountError = '金額上限為 \$9,999,999');
      return;
    }

    final total = unitPrice * _quantity;
    final note = _noteController.text.trim();
    final model = TransactionModel(
      id: widget.existingTransaction?.id,
      type: _type,
      amount: total,
      categoryId: _selectedCategoryId,
      date: _formatDate(_selectedDate),
      note: note.isEmpty ? null : note,
      quantity: _quantity,
    );
    final provider = context.read<TransactionProvider>();
    if (!_isEdit) {
      await provider.addTransaction(model);
    } else {
      await provider.updateTransaction(model);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final categories =
        context.watch<CategoryProvider>().categoriesForType(_type);
    final primary = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 標題
            Center(
              child: Text(
                _isEdit ? '編輯記錄' : '新增記錄',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),

            // 收入 / 支出 切換
            Row(
              children: [
                Expanded(
                    child: _typeButton('expense', '支出', AppColors.expense)),
                const SizedBox(width: 12),
                Expanded(
                    child: _typeButton('income', '收入', AppColors.income)),
              ],
            ),
            const SizedBox(height: 16),

            // 單價 + 數量（同一行）
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 單價
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: '單價',
                      prefixText: '\$ ',
                      errorText: _amountError,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) {
                      if (_amountError != null) {
                        setState(() => _amountError = null);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                // 數量下拉
                Expanded(
                  flex: 2,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: '數量',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    ),
                    child: DropdownButton<int>(
                      value: _quantity,
                      isExpanded: true,
                      underline: const SizedBox(),
                      items: List.generate(
                        10,
                        (i) => DropdownMenuItem(
                          value: i + 1,
                          child: Text('${i + 1}'),
                        ),
                      ),
                      onChanged: (v) {
                        if (v != null) setState(() => _quantity = v);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 分類
            InputDecorator(
              decoration: const InputDecoration(
                labelText: '分類',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              ),
              child: DropdownButton<int>(
                value: _selectedCategoryId,
                isExpanded: true,
                underline: const SizedBox(),
                items: [
                  const DropdownMenuItem<int>(value: null, child: Text('未分類')),
                  ...categories.map(
                    (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ),
                ],
                onChanged: (v) => setState(() => _selectedCategoryId = v),
              ),
            ),
            const SizedBox(height: 16),

            // 日期
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: '日期',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(_formatDate(_selectedDate)),
              ),
            ),
            const SizedBox(height: 16),

            // 備註
            TextField(
              controller: _noteController,
              maxLength: 30,
              maxLines: 2,
              minLines: 2,
              buildCounter: (context,
                  {required currentLength,
                  required isFocused,
                  maxLength}) {
                final isMax = currentLength == (maxLength ?? 30);
                return Text(
                  '$currentLength/${maxLength ?? 30}',
                  style: TextStyle(
                    color: isMax ? Colors.red : Colors.grey.shade500,
                    fontSize: 12,
                  ),
                );
              },
              decoration: const InputDecoration(
                labelText: '備註（選填）',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // 確認按鈕
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(_isEdit ? '儲存修改' : '確認新增',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeButton(String type, String label, Color color) {
    final isSelected = _type == type;
    return GestureDetector(
      onTap: () => setState(() {
        _type = type;
        _selectedCategoryId = null;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: isSelected ? 0 : 1),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : color,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}
