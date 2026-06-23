import 'package:flutter/material.dart';

enum FilterMode { today, thisMonth, thisWeek }

class FilterTabBar extends StatelessWidget {
  final FilterMode selected;
  final ValueChanged<FilterMode> onFilterChanged;

  const FilterTabBar({
    super.key,
    required this.selected,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white12 : Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _tab(context, '本週', FilterMode.thisWeek, primary),
              _tab(context, '月', FilterMode.thisMonth, primary),
              _tab(context, '日', FilterMode.today, primary),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tab(
      BuildContext context, String label, FilterMode mode, Color primary) {
    final isSelected = selected == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => onFilterChanged(mode),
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
              color: isSelected ? Colors.white : Colors.grey.shade600,
              fontWeight:
                  isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

}
