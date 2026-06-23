import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'empty_state.dart';

class MonthlyBarChart extends StatelessWidget {
  final List<BarChartGroupData> data;
  final List<String> monthLabels;

  const MonthlyBarChart(
      {super.key, required this.data, required this.monthLabels});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: EmptyState(icon: Icons.close_rounded, message: '無資料可統計'),
        ),
      );
    }

    final maxY = data
        .map((g) => g.barRods.first.toY)
        .fold(0.0, (a, b) => a > b ? a : b);

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          maxY: maxY * 1.2 + 1,
          barGroups: data,
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= monthLabels.length) {
                    return const SizedBox();
                  }
                  final label = monthLabels[idx];
                  final parts = label.split('-');
                  return Text(
                    parts.length == 2 ? '${parts[1]}月' : label,
                    style: const TextStyle(fontSize: 11),
                  );
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}
