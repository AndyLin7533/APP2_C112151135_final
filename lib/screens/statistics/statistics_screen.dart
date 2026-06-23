import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/category_provider.dart';
import '../../models/monthly_stats.dart';
import '../../widgets/monthly_bar_chart.dart';
import '../../widgets/category_pie_chart.dart';
import '../../widgets/category_comparison_chart.dart';
import '../../widgets/category_horizontal_chart.dart';
import '../../widgets/daily_line_chart.dart';
import '../../widgets/monthly_line_chart.dart';
import '../../models/yearly_stats.dart';
import '../../core/app_colors.dart';
import '../../core/formatters.dart';

enum _ViewMode { year, month, day }

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  // 年模式
  List<BarChartGroupData> _barData = [];
  List<String> _monthLabels = [];
  List<double> _yearlyMonthly = [];
  List<CategoryPieData> _yearlyPieData = [];
  List<CategoryPieData> _yearlyIncomePieData = [];
  YearlyStats _yearlyStats = const YearlyStats();

  // 月模式
  List<CategoryPieData> _pieData = [];
  List<CategoryPieData> _incomePieData = [];
  List<double> _dailyExpenses = [];
  MonthlyStats _monthlyStats = const MonthlyStats();
  List<CategoryComparisonItem> _categoryComparison = [];

  // 日模式
  List<CategoryPieData> _dayPieData = [];
  List<CategoryPieData> _dayIncomePieData = [];
  MonthlyStats _dayStats = const MonthlyStats();

  bool _loaded = false;
  int _lastUpdateStamp = 0;

  _ViewMode _viewMode = _ViewMode.day;
  late int _selectedYear;
  late int _selectedMonth;
  late int _selectedDay;

  final _scrollController = ScrollController();
  bool _showScrollTop = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedYear = now.year;
    _selectedMonth = now.month;
    _selectedDay = now.day;
    _scrollController.addListener(() {
      final show = _scrollController.offset > 200;
      if (show != _showScrollTop) setState(() => _showScrollTop = show);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadChartData());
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
        if (mounted) _loadChartData();
      });
    }
  }

  Future<void> _loadChartData() async {
    final txProvider = context.read<TransactionProvider>();
    final catProvider = context.read<CategoryProvider>();

    if (_viewMode == _ViewMode.day) {
      final pie = await txProvider.buildPieChartData(
        catProvider.categories,
        year: _selectedYear,
        month: _selectedMonth,
        day: _selectedDay,
      );
      final incomePie = await txProvider.buildPieChartData(
        catProvider.categories,
        year: _selectedYear,
        month: _selectedMonth,
        day: _selectedDay,
        type: 'income',
      );
      final stats = await txProvider.getDayStats(
          _selectedYear, _selectedMonth, _selectedDay, catProvider.categories);
      if (mounted) {
        setState(() {
          _dayPieData = pie;
          _dayIncomePieData = incomePie;
          _dayStats = stats;
          _loaded = true;
        });
      }
      return;
    }

    if (_viewMode == _ViewMode.month) {
      final pie = await txProvider.buildPieChartData(
        catProvider.categories,
        year: _selectedYear,
        month: _selectedMonth,
      );
      final incomePie = await txProvider.buildPieChartData(
        catProvider.categories,
        year: _selectedYear,
        month: _selectedMonth,
        type: 'income',
      );
      final daily =
          await txProvider.getDailyExpenseList(_selectedYear, _selectedMonth);
      final stats = await txProvider.getMonthlyStats(
          _selectedYear, _selectedMonth, catProvider.categories);
      final comparison = await txProvider.getCategoryComparisonData(
          _selectedYear, _selectedMonth, catProvider.categories);
      if (mounted) {
        setState(() {
          _pieData = pie;
          _incomePieData = incomePie;
          _dailyExpenses = daily;
          _monthlyStats = stats;
          _categoryComparison = comparison;
          _loaded = true;
        });
      }
    } else {
      final monthly = await txProvider.getYearlyMonthlyExpenseList(_selectedYear);
      final pie = await txProvider.buildPieChartData(
        catProvider.categories,
        year: _selectedYear,
      );
      final incomePie = await txProvider.buildPieChartData(
        catProvider.categories,
        year: _selectedYear,
        type: 'income',
      );
      final stats = await txProvider.getYearlyStats(
          _selectedYear, catProvider.categories);
      if (mounted) {
        setState(() {
          _yearlyMonthly = monthly;
          _yearlyPieData = pie;
          _yearlyIncomePieData = incomePie;
          _yearlyStats = stats;
          _loaded = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<TransactionProvider>();
    final primary = Theme.of(context).colorScheme.primary;
    final now = DateTime.now();
    final years = List.generate(now.year - 2019, (i) => now.year - i);

    return Column(
      children: [
        _buildHeader(context, primary),
        Expanded(
          child: Stack(
            children: [
              _viewMode == _ViewMode.month
                  ? _buildMonthContent(primary, years)
                  : _viewMode == _ViewMode.year
                      ? _buildYearContent(primary, years)
                      : _buildDayContent(primary, years),
              Positioned(
                bottom: 16,
                right: 16,
                child: AnimatedOpacity(
                  opacity: _showScrollTop ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: IgnorePointer(
                    ignoring: !_showScrollTop,
                    child: FloatingActionButton.small(
                      heroTag: 'stats_scroll_top',
                      onPressed: _scrollToTop,
                      backgroundColor: Theme.of(context).cardColor,
                      elevation: 4,
                      child: Icon(
                        Icons.keyboard_arrow_up_rounded,
                        color: primary,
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

  // ── 月統計 ─────────────────────────────────────────────────────────────────

  Widget _buildMonthContent(Color primary, List<int> years) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildModeToggle(primary),
          const SizedBox(height: 12),
          _buildDropdownRow(primary, years),
          const SizedBox(height: 16),
          if (!_loaded)
            const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            _buildSummaryRow(),
            const SizedBox(height: 12),
            _buildExtraRow(),
            const SizedBox(height: 12),
            _buildLargestExpenseCard(),
            const SizedBox(height: 12),
            _sectionCard(
              title: '$_selectedYear年$_selectedMonth月 各類別支出',
              child: CategoryHorizontalChart(data: _pieData),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title: '$_selectedYear年$_selectedMonth月 支出分類',
              child: CategoryPieChart(data: _pieData),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title: '$_selectedYear年$_selectedMonth月 收入分類',
              child: CategoryPieChart(data: _incomePieData),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title: '$_selectedYear年$_selectedMonth月 每日支出趨勢',
              child: DailyLineChart(dailyAmounts: _dailyExpenses),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title: '$_selectedYear年$_selectedMonth月 類別比較',
              child: CategoryComparisonChart(data: _categoryComparison),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryRow() {
    return Row(
      children: [
        _statCard(
          label: '本月收入',
          value: '\$${AppFormatters.amount(_monthlyStats.income)}',
          color: AppColors.income,
        ),
        const SizedBox(width: 10),
        _statCard(
          label: '本月支出',
          value: '\$${AppFormatters.amount(_monthlyStats.expense)}',
          color: AppColors.expense,
        ),
        const SizedBox(width: 10),
        _statCard(
          label: '本月結餘',
          value:
              '${_monthlyStats.balance >= 0 ? '+' : ''}\$${AppFormatters.amount(_monthlyStats.balance)}',
          color: _monthlyStats.balance >= 0
              ? AppColors.income
              : AppColors.expense,
        ),
      ],
    );
  }

  Widget _buildExtraRow() {
    return Row(
      children: [
        _statCard(
          label: '平均每日支出',
          value: '\$${AppFormatters.amount(_monthlyStats.avgDailyExpense)}',
          color: Colors.orange,
        ),
        const SizedBox(width: 10),
        _statCard(
          label: '最高支出類別',
          value: _monthlyStats.topCategoryName ?? '—',
          color: Colors.purple,
          isText: true,
        ),
      ],
    );
  }

  Widget _statCard({
    required String label,
    required String value,
    required Color color,
    bool isText = false,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style:
                    TextStyle(fontSize: 11, color: Colors.grey.shade500)),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: isText ? 16 : 15,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLargestExpenseCard({MonthlyStats? stats, String title = '本月最大單筆支出'}) {
    final s = stats ?? _monthlyStats;
    final tx = s.largestExpense;
    if (tx == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(Icons.calendar_today_rounded, tx.date),
                    const SizedBox(height: 4),
                    _infoRow(
                        Icons.category_rounded,
                        s.largestCategoryName ?? '未分類'),
                    if (tx.note?.isNotEmpty == true) ...[
                      const SizedBox(height: 4),
                      _infoRow(Icons.notes_rounded, tx.note!),
                    ],
                  ],
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '\$${AppFormatters.amount(tx.amount)}',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.expense,
                  ),
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 13, color: Colors.grey.shade400),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ── 年統計 ─────────────────────────────────────────────────────────────────

  Widget _buildYearContent(Color primary, List<int> years) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildModeToggle(primary),
          const SizedBox(height: 12),
          _buildDropdownRow(primary, years),
          const SizedBox(height: 16),
          if (!_loaded)
            const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            _buildYearlySummaryRow(),
            const SizedBox(height: 12),
            _buildYearlyExtraRow(),
            const SizedBox(height: 12),
            _buildYearlyLargestExpenseCard(),
            const SizedBox(height: 12),
            _sectionCard(
              title: '$_selectedYear年 年度支出趨勢',
              child: MonthlyLineChart(monthlyAmounts: _yearlyMonthly),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title: '$_selectedYear年 各類別支出',
              child: CategoryHorizontalChart(data: _yearlyPieData),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title: '$_selectedYear年 年度支出分類',
              child: CategoryPieChart(data: _yearlyPieData),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title: '$_selectedYear年 年度收入分類',
              child: CategoryPieChart(data: _yearlyIncomePieData),
            ),
          ],
        ],
      ),
    );
  }

  // ── 日統計 ─────────────────────────────────────────────────────────────────

  Widget _buildDayContent(Color primary, List<int> years) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildModeToggle(primary),
          const SizedBox(height: 12),
          _buildDropdownRow(primary, years),
          const SizedBox(height: 16),
          if (!_loaded)
            const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            _buildDaySummaryRow(),
            const SizedBox(height: 12),
            _buildLargestExpenseCard(
              stats: _dayStats,
              title: '當日最大單筆支出',
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title:
                  '$_selectedYear年$_selectedMonth月$_selectedDay日 支出分類',
              child: CategoryHorizontalChart(data: _dayPieData),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title:
                  '$_selectedYear年$_selectedMonth月$_selectedDay日 支出圓餅',
              child: CategoryPieChart(data: _dayPieData),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title:
                  '$_selectedYear年$_selectedMonth月$_selectedDay日 收入分類',
              child: CategoryPieChart(data: _dayIncomePieData),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDaySummaryRow() {
    return Row(
      children: [
        _statCard(
          label: '當日收入',
          value: '\$${AppFormatters.amount(_dayStats.income)}',
          color: AppColors.income,
        ),
        const SizedBox(width: 10),
        _statCard(
          label: '當日支出',
          value: '\$${AppFormatters.amount(_dayStats.expense)}',
          color: AppColors.expense,
        ),
        const SizedBox(width: 10),
        _statCard(
          label: '當日結餘',
          value:
              '${_dayStats.balance >= 0 ? '+' : ''}\$${AppFormatters.amount(_dayStats.balance)}',
          color: _dayStats.balance >= 0 ? AppColors.income : AppColors.expense,
        ),
      ],
    );
  }

  Widget _buildYearlySummaryRow() {
    return Row(
      children: [
        _statCard(
          label: '年度總收入',
          value: '\$${AppFormatters.amount(_yearlyStats.income)}',
          color: AppColors.income,
        ),
        const SizedBox(width: 10),
        _statCard(
          label: '年度總支出',
          value: '\$${AppFormatters.amount(_yearlyStats.expense)}',
          color: AppColors.expense,
        ),
        const SizedBox(width: 10),
        _statCard(
          label: '年度結餘',
          value:
              '${_yearlyStats.balance >= 0 ? '+' : ''}\$${AppFormatters.amount(_yearlyStats.balance)}',
          color: _yearlyStats.balance >= 0
              ? AppColors.income
              : AppColors.expense,
        ),
      ],
    );
  }

  Widget _buildYearlyExtraRow() {
    final topMonthLabel = _yearlyStats.topMonth != null
        ? '${_yearlyStats.topMonth}月'
        : '—';
    return Row(
      children: [
        _statCard(
          label: '平均月支出',
          value: '\$${AppFormatters.amount(_yearlyStats.avgMonthlyExpense)}',
          color: Colors.orange,
        ),
        const SizedBox(width: 10),
        _statCard(
          label: '最高支出月份',
          value: topMonthLabel,
          color: Colors.purple,
          isText: true,
        ),
      ],
    );
  }

  Widget _buildYearlyLargestExpenseCard() {
    final tx = _yearlyStats.largestExpense;
    if (tx == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('年度最大單筆支出',
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(Icons.calendar_today_rounded, tx.date),
                    const SizedBox(height: 4),
                    _infoRow(Icons.category_rounded,
                        _yearlyStats.largestCategoryName ?? '未分類'),
                    if (tx.note?.isNotEmpty == true) ...[
                      const SizedBox(height: 4),
                      _infoRow(Icons.notes_rounded, tx.note!),
                    ],
                  ],
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '\$${AppFormatters.amount(tx.amount)}',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.expense,
                  ),
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── 共用元件 ───────────────────────────────────────────────────────────────

  Widget _sectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildModeToggle(Color primary) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white12 : Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildToggleTab('日', _ViewMode.day, primary),
          _buildToggleTab('月', _ViewMode.month, primary),
          _buildToggleTab('年', _ViewMode.year, primary),
        ],
      ),
    );
  }

  Widget _buildToggleTab(String label, _ViewMode mode, Color primary) {
    final isSelected = _viewMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (_viewMode != mode) {
            final maxDay = DateTime(_selectedYear, _selectedMonth + 1, 0).day;
            setState(() {
              _viewMode = mode;
              if (_selectedDay > maxDay) _selectedDay = maxDay;
              _loaded = false;
              _showScrollTop = false;
            });
            _loadChartData();
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.grey.shade600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownRow(Color primary, List<int> years) {
    final daysInMonth = DateTime(_selectedYear, _selectedMonth + 1, 0).day;
    return Row(
      children: [
        _buildDropdown<int>(
          value: _selectedYear,
          hint: '年',
          items: years,
          label: (y) => '$y年',
          onChanged: (y) {
            final maxDay = DateTime(y!, _selectedMonth + 1, 0).day;
            setState(() {
              _selectedYear = y;
              if (_selectedDay > maxDay) _selectedDay = maxDay;
              _loaded = false;
              _showScrollTop = false;
            });
            _loadChartData();
          },
        ),
        if (_viewMode == _ViewMode.month || _viewMode == _ViewMode.day) ...[
          const SizedBox(width: 12),
          _buildDropdown<int>(
            value: _selectedMonth,
            hint: '月',
            items: List.generate(12, (i) => i + 1),
            label: (m) => '$m月',
            onChanged: (m) {
              final maxDay = DateTime(_selectedYear, m! + 1, 0).day;
              setState(() {
                _selectedMonth = m;
                if (_selectedDay > maxDay) _selectedDay = maxDay;
                _loaded = false;
                _showScrollTop = false;
              });
              _loadChartData();
            },
          ),
        ],
        if (_viewMode == _ViewMode.day) ...[
          const SizedBox(width: 12),
          _buildDropdown<int>(
            value: _selectedDay,
            hint: '日',
            items: List.generate(daysInMonth, (i) => i + 1),
            label: (d) => '$d日',
            onChanged: (d) {
              setState(() {
                _selectedDay = d!;
                _loaded = false;
                _showScrollTop = false;
              });
              _loadChartData();
            },
          ),
        ],
      ],
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required String hint,
    required List<T> items,
    required String Function(T) label,
    required ValueChanged<T?> onChanged,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white12 : Colors.grey.shade300),
          borderRadius: BorderRadius.circular(10),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            hint: Text(hint,
                style:
                    TextStyle(color: Colors.grey.shade500, fontSize: 15)),
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).textTheme.bodyMedium?.color),
            items: items
                .map((e) => DropdownMenuItem<T>(
                      value: e,
                      child: Text(label(e)),
                    ))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ),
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
        '財務統計',
        style: TextStyle(
            fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }
}
