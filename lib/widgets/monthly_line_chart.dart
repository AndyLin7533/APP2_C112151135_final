import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'empty_state.dart';

class MonthlyLineChart extends StatelessWidget {
  final List<double> monthlyAmounts;

  const MonthlyLineChart({super.key, required this.monthlyAmounts});

  @override
  Widget build(BuildContext context) {
    final hasData = monthlyAmounts.any((v) => v > 0);
    if (!hasData) {
      return const SizedBox(
        height: 180,
        child: Center(
          child: EmptyState(icon: Icons.show_chart_rounded, message: '本年無支出資料'),
        ),
      );
    }

    final maxY = monthlyAmounts.reduce((a, b) => a > b ? a : b);
    final spots = <FlSpot>[];
    for (int i = 0; i < 12; i++) {
      spots.add(FlSpot((i + 1).toDouble(), monthlyAmounts[i]));
    }

    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          minX: 1,
          maxX: 12,
          minY: 0,
          maxY: maxY * 1.2,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY > 0 ? maxY / 4 : 1,
            getDrawingHorizontalLine: (_) => FlLine(
              color: Colors.grey.shade200,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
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
                interval: 1,
                getTitlesWidget: (value, _) {
                  return Text(
                    '${value.toInt()}月',
                    style: TextStyle(
                        fontSize: 10, color: Colors.grey.shade500),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.3,
              color: AppColors.expense,
              barWidth: 2.5,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                  radius: spot.y > 0 ? 3.5 : 0,
                  color: AppColors.expense,
                  strokeWidth: 0,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.expense.withValues(alpha: 0.08),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => Colors.black87,
              getTooltipItems: (spots) => spots.map((s) {
                return LineTooltipItem(
                  '${s.x.toInt()}月\n\$${s.y.toStringAsFixed(0)}',
                  const TextStyle(color: Colors.white, fontSize: 12),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
