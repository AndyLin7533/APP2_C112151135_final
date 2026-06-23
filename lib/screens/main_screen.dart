import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home/home_screen.dart';
import 'transactions/transactions_screen.dart';
import 'statistics/statistics_screen.dart';
import 'settings/settings_screen.dart';
import '../widgets/add_record_bottom_sheet.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    HomeScreen(),
    TransactionsScreen(),
    StatisticsScreen(),
    SettingsScreen(),
  ];

  void _showAddRecord() {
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
        child: const AddRecordBottomSheet(),
      ),
    ).then((_) => txProvider.loadHomeData());
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: _pages[_selectedIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddRecord,
        backgroundColor: primary,
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: Theme.of(context).cardColor,
        elevation: 8,
        child: Row(
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _navItem(Icons.home_rounded, 0),
                  _navItem(Icons.list_alt_rounded, 1),
                ],
              ),
            ),
            const SizedBox(width: 72),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _navItem(Icons.pie_chart_outline_rounded, 2),
                  _navItem(Icons.settings_outlined, 3),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, int index) {
    final isSelected = _selectedIndex == index;
    final primary = Theme.of(context).colorScheme.primary;
    return IconButton(
      icon: Icon(
        icon,
        color: isSelected ? primary : Colors.grey.shade400,
        size: 26,
      ),
      onPressed: () => setState(() => _selectedIndex = index),
    );
  }
}
