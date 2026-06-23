import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/category_provider.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/transaction_list_item.dart';
import '../../widgets/transaction_detail_sheet.dart';
import '../../widgets/add_record_bottom_sheet.dart';
import '../../widgets/empty_state.dart';
import '../../models/transaction_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().loadHomeData();
    });
  }

  void _showDetailSheet(TransactionModel t) {
    final txProvider = context.read<TransactionProvider>();
    final catProvider = context.read<CategoryProvider>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => TransactionDetailSheet(
        transaction: t,
        category: catProvider.findById(t.categoryId),
        onEdit: () {
          Navigator.pop(sheetCtx);
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(20))),
            builder: (_) => MultiProvider(
              providers: [
                ChangeNotifierProvider.value(value: txProvider),
                ChangeNotifierProvider.value(value: catProvider),
              ],
              child: AddRecordBottomSheet(existingTransaction: t),
            ),
          ).then((_) => txProvider.loadHomeData());
        },
        onDelete: () {
          Navigator.pop(sheetCtx);
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('刪除確認'),
              content: const Text('確定要刪除這筆記錄嗎？'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消')),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    txProvider.deleteTransaction(t.id!);
                  },
                  child: const Text('刪除',
                      style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    final catProvider = context.watch<CategoryProvider>();
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      children: [
        _buildHeader(context, primary),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SummaryCard(
                      income: txProvider.monthlyIncome,
                      expense: txProvider.monthlyExpense,
                    ),
                    const SizedBox(height: 12),
                    BalanceCard(
                      income: txProvider.monthlyIncome,
                      expense: txProvider.monthlyExpense,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      '最近紀錄',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              if (txProvider.isLoading)
                const Expanded(
                    child: Center(child: CircularProgressIndicator()))
              else if (txProvider.recentTransactions.isEmpty)
                const Expanded(
                  child: Center(
                    child: EmptyState(
                        icon: Icons.access_time_rounded, message: '暫無資料'),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    itemCount: txProvider.recentTransactions.length,
                    itemBuilder: (_, i) {
                      final t = txProvider.recentTransactions[i];
                      return TransactionListItem(
                        transaction: t,
                        category: catProvider.findById(t.categoryId),
                        onTap: () => _showDetailSheet(t),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, Color primary) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 20,
        right: 20,
        bottom: 20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Text(
        '主頁',
        style: TextStyle(
            fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }
}
