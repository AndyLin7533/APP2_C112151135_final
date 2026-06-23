import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/category_provider.dart';
import '../../widgets/transaction_list_item.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/filter_tab_bar.dart';
import '../../widgets/add_record_bottom_sheet.dart';
import '../../widgets/transaction_detail_sheet.dart';
import '../../models/transaction_model.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  FilterMode _filterMode = FilterMode.thisWeek;
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  int _selectedDay = DateTime.now().day;

  // 'all' | 'income' | 'expense'
  String _typeFilter = 'all';
  // null = 全部，否則為分類 ID
  int? _categoryIdFilter;

  // 選取模式
  bool _isSelectionMode = false;
  final Set<int> _selectedIds = {};

  int _lastUpdateStamp = 0;

  final _scrollController = ScrollController();
  bool _showScrollTop = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final show = _scrollController.offset > 200;
      if (show != _showScrollTop) setState(() => _showScrollTop = show);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final stamp = context.read<TransactionProvider>().updateStamp;
    if (stamp != _lastUpdateStamp) {
      _lastUpdateStamp = stamp;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadData();
      });
    }
  }

  void _loadData() {
    final range = _dateRange();
    context.read<TransactionProvider>().loadFilteredTransactions(
          range.$1,
          range.$2,
          type: _typeFilter == 'all' ? null : _typeFilter,
          categoryId: _categoryIdFilter,
        );
  }

  (String, String) _dateRange() {
    final now = DateTime.now();
    switch (_filterMode) {
      case FilterMode.today:
        final d = DateTime(_selectedYear, _selectedMonth, _selectedDay);
        return (_fmt(d), _fmt(d));
      case FilterMode.thisWeek:
        final monday = now.subtract(Duration(days: now.weekday - 1));
        return (_fmt(monday), _fmt(now));
      case FilterMode.thisMonth:
        final start = DateTime(_selectedYear, _selectedMonth, 1);
        final end = DateTime(_selectedYear, _selectedMonth + 1, 0);
        return (_fmt(start), _fmt(end));
    }
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _onFilterChanged(FilterMode mode) {
    setState(() => _filterMode = mode);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _showDetailSheet(TransactionModel t) {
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
          _showEditSheet(t);
        },
        onDelete: () {
          Navigator.pop(sheetCtx);
          _confirmDelete(t.id!);
        },
      ),
    );
  }

  void _showEditSheet(TransactionModel t) {
    final txProvider = context.read<TransactionProvider>();
    final catProvider = context.read<CategoryProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: txProvider),
          ChangeNotifierProvider.value(value: catProvider),
        ],
        child: AddRecordBottomSheet(existingTransaction: t),
      ),
    ).then((_) => _loadData());
  }

  // ── 選取模式 ──────────────────────────────────────────────────────────────

  void _enterSelectionMode(int id) {
    setState(() {
      _isSelectionMode = true;
      _selectedIds.add(id);
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedIds.clear();
    });
  }

  void _toggleSelect(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelectionMode = false;
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _selectAll(List<TransactionModel> transactions) {
    setState(() {
      if (_selectedIds.length == transactions.length) {
        _selectedIds.clear();
        _isSelectionMode = false;
      } else {
        _selectedIds
          ..clear()
          ..addAll(transactions.map((t) => t.id!));
      }
    });
  }

  void _confirmBatchDelete(List<TransactionModel> transactions) {
    final count = _selectedIds.length;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('批量刪除'),
        content: Text('確定要刪除 $count 筆記錄嗎？'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context
                  .read<TransactionProvider>()
                  .deleteTransactions(_selectedIds.toList())
                  .then((_) {
                _exitSelectionMode();
                _loadData();
              });
            },
            child:
                const Text('刪除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────

  void _confirmDelete(int id) {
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
              context
                  .read<TransactionProvider>()
                  .deleteTransaction(id)
                  .then((_) => _loadData());
            },
            child: const Text('刪除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    final catProvider = context.watch<CategoryProvider>();
    final primary = Theme.of(context).colorScheme.primary;
    final transactions = txProvider.filteredTransactions;
    final allSelected =
        transactions.isNotEmpty && _selectedIds.length == transactions.length;

    // 依目前類型篩選器決定可選的分類清單
    final categoryItems = _typeFilter == 'all'
        ? <DropdownMenuItem<int?>>[]
        : [
            const DropdownMenuItem<int?>(value: -1, child: Text('未分類')),
            ...catProvider
                .categoriesForType(_typeFilter)
                .map((c) => DropdownMenuItem<int?>(value: c.id, child: Text(c.name))),
          ];

    return Column(
      children: [
        _isSelectionMode
            ? _buildSelectionHeader(context, primary, transactions, allSelected)
            : _buildHeader(context, primary),
        Expanded(
          child: Stack(
            children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    children: [
                      FilterTabBar(
                        selected: _filterMode,
                        onFilterChanged: _onFilterChanged,
                      ),
                      if (_filterMode == FilterMode.today ||
                          _filterMode == FilterMode.thisMonth) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _FilterDropdown<int>(
                                value: _selectedYear,
                                items: List.generate(
                                  DateTime.now().year - 2019,
                                  (i) => DropdownMenuItem<int>(
                                    value: DateTime.now().year - i,
                                    child: Text('${DateTime.now().year - i}年'),
                                  ),
                                ),
                                onChanged: (y) {
                                  if (y == null) return;
                                  final maxDay =
                                      DateTime(y, _selectedMonth + 1, 0).day;
                                  setState(() {
                                    _selectedYear = y;
                                    if (_selectedDay > maxDay) {
                                      _selectedDay = maxDay;
                                    }
                                  });
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) => _loadData());
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _FilterDropdown<int>(
                                value: _selectedMonth,
                                items: List.generate(
                                  12,
                                  (i) => DropdownMenuItem<int>(
                                    value: i + 1,
                                    child: Text('${i + 1}月'),
                                  ),
                                ),
                                onChanged: (m) {
                                  if (m == null) return;
                                  final maxDay =
                                      DateTime(_selectedYear, m + 1, 0).day;
                                  setState(() {
                                    _selectedMonth = m;
                                    if (_selectedDay > maxDay) {
                                      _selectedDay = maxDay;
                                    }
                                  });
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) => _loadData());
                                },
                              ),
                            ),
                            if (_filterMode == FilterMode.today) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: _FilterDropdown<int>(
                                  value: _selectedDay,
                                  items: List.generate(
                                    DateTime(_selectedYear, _selectedMonth + 1, 0).day,
                                    (i) => DropdownMenuItem<int>(
                                      value: i + 1,
                                      child: Text('${i + 1}日'),
                                    ),
                                  ),
                                  onChanged: (d) {
                                    if (d == null) return;
                                    setState(() => _selectedDay = d);
                                    WidgetsBinding.instance
                                        .addPostFrameCallback((_) => _loadData());
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _FilterDropdown<String>(
                              value: _typeFilter,
                              items: const [
                                DropdownMenuItem(value: 'all', child: Text('全部類型')),
                                DropdownMenuItem(value: 'income', child: Text('收入')),
                                DropdownMenuItem(value: 'expense', child: Text('支出')),
                              ],
                              onChanged: (v) {
                                if (v == null) return;
                                setState(() {
                                  _typeFilter = v;
                                  _categoryIdFilter = null;
                                });
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) => _loadData());
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _FilterDropdown<int?>(
                              value: _categoryIdFilter,
                              enabled: _typeFilter != 'all',
                              items: [
                                const DropdownMenuItem<int?>(
                                    value: null, child: Text('全部分類')),
                                ...categoryItems,
                              ],
                              onChanged: _typeFilter == 'all'
                                  ? null
                                  : (v) {
                                      setState(() => _categoryIdFilter = v);
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) => _loadData());
                                    },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(
                    '共 ${transactions.length} 筆記錄',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ),
              ),
              if (transactions.isEmpty)
                const SliverFillRemaining(
                  child: Center(
                    child: EmptyState(
                        icon: Icons.inbox_outlined, message: '查無資料'),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) {
                        final t = transactions[i];
                        return TransactionListItem(
                          transaction: t,
                          category: catProvider.findById(t.categoryId),
                          isSelectable: _isSelectionMode,
                          isSelected: _selectedIds.contains(t.id),
                          onToggleSelect: () => _toggleSelect(t.id!),
                          onLongPress: () => _enterSelectionMode(t.id!),
                          onTap: _isSelectionMode
                              ? null
                              : () => _showDetailSheet(t),
                        );
                      },
                      childCount: transactions.length,
                    ),
                  ),
                ),
            ],
          ),
              Positioned(
                bottom: 16,
                right: 16,
                child: AnimatedOpacity(
                  opacity: _showScrollTop ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: IgnorePointer(
                    ignoring: !_showScrollTop,
                    child: FloatingActionButton.small(
                      heroTag: 'tx_scroll_top',
                      onPressed: _scrollToTop,
                      backgroundColor: Theme.of(context).cardColor,
                      elevation: 4,
                      child: Icon(
                        Icons.keyboard_arrow_up_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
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
        '交易明細',
        style: TextStyle(
            fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }

  Widget _buildSelectionHeader(
    BuildContext context,
    Color primary,
    List<TransactionModel> transactions,
    bool allSelected,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 4,
        left: 4,
        right: 8,
        bottom: 4,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          // 取消
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: _exitSelectionMode,
          ),
          // 已選數量
          Expanded(
            child: Text(
              '已選 ${_selectedIds.length} 筆',
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
          ),
          // 全選 / 取消全選
          TextButton.icon(
            onPressed: () => _selectAll(transactions),
            icon: Icon(
              allSelected
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              color: Colors.white,
              size: 20,
            ),
            label: Text(
              allSelected ? '取消全選' : '全選',
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
          // 刪除
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
            onPressed: _selectedIds.isEmpty
                ? null
                : () => _confirmBatchDelete(transactions),
          ),
        ],
      ),
    );
  }
}

// ── 通用下拉篩選元件 ──────────────────────────────────────────────────────────

class _FilterDropdown<T> extends StatelessWidget {
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final bool enabled;

  const _FilterDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark ? Colors.white12 : (enabled ? Colors.grey.shade300 : Colors.grey.shade200),
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: enabled ? Colors.grey.shade600 : Colors.grey.shade400,
          ),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: enabled
                ? Theme.of(context).textTheme.bodyMedium?.color
                : Colors.grey.shade400,
          ),
        ),
      ),
    );
  }
}
