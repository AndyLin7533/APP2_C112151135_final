import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../providers/transaction_provider.dart';
import 'empty_state.dart';

class CategoryPieChart extends StatefulWidget {
  final List<CategoryPieData> data;

  const CategoryPieChart({super.key, required this.data});

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  int? _touchedIndex;

  static const double _centerSpace = 24.0;
  static const double _gap = 12.0;
  // 百分比欄固定寬：最寬為 "100.0%" (6 chars) @ fontSize 12
  static const double _pctWidth = 58.0;

  @override
  Widget build(BuildContext context) {
    final hasData = widget.data.any((d) => d.value > 0);
    if (!hasData) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: EmptyState(icon: Icons.close_rounded, message: '無資料可統計'),
        ),
      );
    }

    return SizedBox(
      height: 220,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 圓餅佔 45% 寬，確保不溢出
          final pieWidth = constraints.maxWidth * 0.45;
          final outerRadius = pieWidth / 2;
          final sectionRadius =
              (outerRadius - _centerSpace).clamp(20.0, 80.0);
          final touchedRadius = sectionRadius + 8;

          final sections = widget.data.asMap().entries
              .where((e) => e.value.value > 0)
              .map((e) {
                final d = e.value;
                final isTouched = _touchedIndex == e.key;
                return PieChartSectionData(
                  value: d.value,
                  color: d.color,
                  radius: isTouched ? touchedRadius : sectionRadius,
                  title: '',
                  showTitle: false,
                );
              })
              .toList();

          // 固定寬：dot(10) + space(6) + name(~40) + space(4) + pct(58)
          const legendWidth = 120.0;

          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: pieWidth,
                child: PieChart(
                  PieChartData(
                    sections: sections,
                    centerSpaceRadius: _centerSpace,
                    sectionsSpace: 2,
                    pieTouchData: PieTouchData(
                      touchCallback: (event, response) {
                        setState(() {
                          if (response?.touchedSection != null &&
                              event is! FlTapUpEvent &&
                              event is! FlPanEndEvent) {
                            _touchedIndex = response!
                                .touchedSection!.touchedSectionIndex;
                          } else {
                            _touchedIndex = null;
                          }
                        });
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: _gap),
              SizedBox(width: legendWidth, child: _buildLegend(context)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyMedium?.color;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (int i = 0; i < widget.data.length; i++) ...[
          if (i > 0) const SizedBox(height: 6),
          GestureDetector(
            onTap: () =>
                setState(() => _touchedIndex = _touchedIndex == i ? null : i),
            child: Builder(builder: (context) {
              final d = widget.data[i];
              final isTouched = _touchedIndex == i;
              final color = isTouched ? d.color : textColor;
              final weight = isTouched ? FontWeight.bold : FontWeight.normal;
              return Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: d.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      d.name,
                      style: TextStyle(
                          fontSize: 12, color: color, fontWeight: weight),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: _pctWidth,
                    child: Text(
                      '${d.percentage.toStringAsFixed(1)}%',
                      textAlign: TextAlign.right,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: TextStyle(
                          fontSize: 12, color: color, fontWeight: weight),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ],
    );
  }
}
