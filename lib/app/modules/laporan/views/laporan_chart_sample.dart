import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class LaporanChartSample extends StatelessWidget {
  final List<Map<String, dynamic>> laporanList;
  final String filterType;
  final int selectedMonth;
  final int selectedYear;
  final DateTime selectedDate;

  const LaporanChartSample({
    super.key,
    required this.laporanList,
    required this.filterType,
    required this.selectedMonth,
    required this.selectedYear,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    // Group data by day or month
    Map<String, int> dataMap = {};
    for (var item in laporanList) {
      final tglStr = item['tanggal_order']?.toString() ?? '';
      DateTime? tgl;
      try {
        tgl = DateTime.parse(tglStr);
      } catch (_) {
        continue;
      }
      int jumlah = 0;
      try {
        jumlah = int.tryParse(item['jumlah_po'].toString()) ?? 0;
      } catch (_) {}
      if (filterType == 'hari') {
        if (tgl.year == selectedDate.year && tgl.month == selectedDate.month) {
          String key = tgl.day.toString();
          dataMap[key] = (dataMap[key] ?? 0) + jumlah;
        }
      } else {
        if (tgl.year == selectedYear) {
          String key = tgl.month.toString();
          dataMap[key] = (dataMap[key] ?? 0) + jumlah;
        }
      }
    }
    final keys =
        dataMap.keys.toList()
          ..sort((a, b) => int.parse(a).compareTo(int.parse(b)));
    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (double value, TitleMeta meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= keys.length) return const SizedBox();
                  return Text(keys[idx]);
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(keys.length, (idx) {
            return BarChartGroupData(
              x: idx,
              barRods: [
                BarChartRodData(
                  toY: dataMap[keys[idx]]?.toDouble() ?? 0,
                  color: Colors.green,
                  width: 18,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
