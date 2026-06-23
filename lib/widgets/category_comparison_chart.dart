import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../providers/transaction_provider.dart';
import 'empty_state.dart';

const _colorCurrent = AppColors.primary;
const _colorPrevious = Color(0xFF2196F3);
const _colorAverage = Colors.orange;

class CategoryComparisonChart extends StatefulWidget {
  final List<CategoryComparisonItem> data;

  const CategoryComparisonChart({super.key, required this.data});

  @override
  State<CategoryComparisonChart> createState() =>
      _CategoryComparisonChartState();
}

class _CategoryComparisonChartState extends State<CategoryComparisonChart> {
  int? _touchedGroupIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: EmptyState(icon: Icons.bar_chart_rounded, message: '無類別資料'),
        ),
      );
    }

    final maxVal = widget.data
        .expand((d) => [d.current, d.previous, d.average])
        .fold(0.0, (a, b) => a > b ? a : b);

    const barWidth = 10.0;
    const groupWidth = 44.0;
    final chartWidth =
        (widget.data.length * groupWidth + 40).clamp(0.0, double.infinity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLegend(),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: chartWidth,
              child: BarChart(
                BarChartData(
                  maxY: maxVal * 1.25 + 1,
                  barGroups: widget.data.asMap().entries.map((e) {
                    final i = e.key;
                    final item = e.value;
                    final isTouched = _touchedGroupIndex == i;
                    return BarChartGroupData(
                      x: i,
                      barsSpace: 3,
                      barRods: [
                        _rod(item.current, _colorCurrent, barWidth, isTouched),
                        _rod(item.previous, _colorPrevious, barWidth, isTouched),
                        _rod(item.average, _colorAverage, barWidth, isTouched),
                      ],
                    );
                  }).toList(),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        getTitlesWidget: (value, _) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= widget.data.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Transform.rotate(
                              angle: -0.6,
                              child: Text(
                                widget.data[idx].name,
                                style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey.shade500),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxVal > 0 ? maxVal / 4 : 1,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.grey.shade200,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => Colors.black87,
                      tooltipRoundedRadius: 8,
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final item = widget.data[groupIndex];
                        final labels = ['本月', '上個月', '總平均'];
                        final values = [item.current, item.previous, item.average];
                        final colors = [_colorCurrent, _colorPrevious, _colorAverage];
                        return BarTooltipItem(
                          '${item.name}\n',
                          const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                          children: List.generate(3, (i) {
                            return TextSpan(
                              text:
                                  '${labels[i]}: \$${values[i].toStringAsFixed(0)}${i < 2 ? '\n' : ''}',
                              style: TextStyle(
                                  color: colors[i],
                                  fontSize: 11,
                                  fontWeight: FontWeight.normal),
                            );
                          }),
                        );
                      },
                    ),
                    touchCallback: (event, response) {
                      setState(() {
                        if (response?.spot != null &&
                            event is! FlTapUpEvent &&
                            event is! FlPanEndEvent) {
                          _touchedGroupIndex =
                              response!.spot!.touchedBarGroupIndex;
                        } else {
                          _touchedGroupIndex = null;
                        }
                      });
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  BarChartRodData _rod(double value, Color color, double width, bool touched) {
    return BarChartRodData(
      toY: value,
      color: touched ? color : color.withValues(alpha: 0.85),
      width: width,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
    );
  }

  Widget _buildLegend() {
    return Wrap(
      spacing: 16,
      children: const [
        _LegendDot(color: _colorCurrent, label: '本月'),
        _LegendDot(color: _colorPrevious, label: '上個月'),
        _LegendDot(color: _colorAverage, label: '總平均'),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
      ],
    );
  }
}
