import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/sensor_record.dart';
import '../models/sensor_type.dart';

class SensorLineChart extends StatelessWidget {
  const SensorLineChart({
    super.key,
    required this.title,
    required this.records,
    required this.sensorType,
  });

  final String title;
  final List<SensorRecord> records;
  final SensorType sensorType;

  @override
  Widget build(BuildContext context) {
    final chartRecords = records
        .where((record) => record.sensorType == sensorType)
        .toList(growable: false);
    final visibleRecords = chartRecords.length > 200
        ? chartRecords.sublist(chartRecords.length - 200)
        : chartRecords;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const _Legend(color: Color(0xFF1F77B4), label: 'x'),
                const _Legend(color: Color(0xFFD62728), label: 'y'),
                const _Legend(color: Color(0xFF2CA02C), label: 'z'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 260,
              child: visibleRecords.isEmpty
                  ? const Center(child: Text('記録データなし'))
                  : LineChart(_buildChartData(visibleRecords)),
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _buildChartData(List<SensorRecord> visibleRecords) {
    final startedAt = visibleRecords.first.timestamp;

    return LineChartData(
      minX: 0,
      gridData: const FlGridData(show: true),
      borderData: FlBorderData(
        border: Border.all(color: const Color(0xFFE0E3E7)),
      ),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          axisNameWidget: const Text('秒'),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            maxIncluded: false,
            interval: _xInterval(visibleRecords),
            getTitlesWidget: (value, meta) {
              return SideTitleWidget(
                meta: meta,
                child: Text(value.toStringAsFixed(0)),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 44,
            getTitlesWidget: (value, meta) {
              return SideTitleWidget(
                meta: meta,
                child: Text(value.toStringAsFixed(1)),
              );
            },
          ),
        ),
      ),
      lineBarsData: [
        _lineData(
          visibleRecords,
          startedAt,
          (record) => record.x,
          const Color(0xFF1F77B4),
        ),
        _lineData(
          visibleRecords,
          startedAt,
          (record) => record.y,
          const Color(0xFFD62728),
        ),
        _lineData(
          visibleRecords,
          startedAt,
          (record) => record.z,
          const Color(0xFF2CA02C),
        ),
      ],
    );
  }

  double _xInterval(List<SensorRecord> records) {
    final seconds = records.last.timestamp
        .difference(records.first.timestamp)
        .inSeconds;
    if (seconds <= 10) {
      return 2;
    }
    if (seconds <= 60) {
      return 10;
    }
    return 30;
  }

  LineChartBarData _lineData(
    List<SensorRecord> records,
    DateTime startedAt,
    double? Function(SensorRecord record) selector,
    Color color,
  ) {
    final spots = records
        .where((record) => selector(record) != null)
        .map(
          (record) => FlSpot(
            record.timestamp.difference(startedAt).inMilliseconds / 1000,
            selector(record)!,
          ),
        )
        .toList(growable: false);

    return LineChartBarData(
      spots: spots,
      color: color,
      barWidth: 2,
      dotData: const FlDotData(show: false),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
    );
  }
}
