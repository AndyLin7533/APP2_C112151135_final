import 'package:flutter/material.dart';
import '../core/formatters.dart';
import '../providers/transaction_provider.dart';
import 'empty_state.dart';

class CategoryHorizontalChart extends StatefulWidget {
  final List<CategoryPieData> data;

  const CategoryHorizontalChart({super.key, required this.data});

  @override
  State<CategoryHorizontalChart> createState() =>
      _CategoryHorizontalChartState();
}

class _CategoryHorizontalChartState extends State<CategoryHorizontalChart> {
  int? _pressedIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return const SizedBox(
        height: 100,
        child: Center(
          child: EmptyState(icon: Icons.bar_chart_rounded, message: '無支出資料'),
        ),
      );
    }

    final sorted = [...widget.data]
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = sorted.first.value; // 若全為 0，maxVal = 0

    return Column(
      children: [
        for (int i = 0; i < sorted.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _buildRow(sorted[i], i, maxVal, context),
        ],
      ],
    );
  }

  Widget _buildRow(
      CategoryPieData item, int index, double maxVal, BuildContext context) {
    final isPressed = _pressedIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => setState(
          () => _pressedIndex = _pressedIndex == index ? null : index),
      child: Row(
        children: [
          // 類別名稱
          SizedBox(
            width: 40,
            child: Text(
              item.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight:
                    isPressed ? FontWeight.bold : FontWeight.normal,
                color: isPressed ? item.color : null,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          // 橫條
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final ratio =
                    maxVal > 0 ? (item.value / maxVal).clamp(0.0, 1.0) : 0.0;
                final barW = constraints.maxWidth * ratio;
                return Stack(
                  children: [
                    // 底色軌道
                    Container(
                      height: 22,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white12
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    // 填充條
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 22,
                      width: barW,
                      decoration: BoxDecoration(
                        color: isPressed
                            ? item.color
                            : item.color.withValues(alpha: 0.80),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          // 長按後顯示金額
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: isPressed
                ? Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      '\$${AppFormatters.amount(item.value)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: item.color,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
