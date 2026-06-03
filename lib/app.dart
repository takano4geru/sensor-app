import 'dart:async';

import 'package:flutter/material.dart';

import 'models/sensor_record.dart';
import 'models/sensor_type.dart';
import 'services/csv_export_service.dart';
import 'services/sensor_recorder_service.dart';
import 'services/web_download_service.dart';
import 'widgets/control_panel.dart';
import 'widgets/current_value_card.dart';
import 'widgets/gps_value_card.dart';
import 'widgets/sensor_line_chart.dart';
import 'widgets/status_panel.dart';

class SensorLoggerApp extends StatelessWidget {
  const SensorLoggerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Web Sensor Logger',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF237A6B),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7F8),
        useMaterial3: true,
      ),
      home: const SensorLoggerPage(),
    );
  }
}

class SensorLoggerPage extends StatefulWidget {
  const SensorLoggerPage({super.key});

  @override
  State<SensorLoggerPage> createState() => _SensorLoggerPageState();
}

class _SensorLoggerPageState extends State<SensorLoggerPage> {
  final SensorRecorderService _recorderService = SensorRecorderService();

  bool isRecording = false;
  DateTime? recordingStartedAt;
  Duration elapsed = Duration.zero;
  Timer? elapsedTimer;

  final List<SensorRecord> records = [];

  SensorRecord? latestGps;
  SensorRecord? latestAccelerometer;
  SensorRecord? latestGyroscope;

  String? errorMessage;

  @override
  void dispose() {
    elapsedTimer?.cancel();
    _recorderService.stop();
    super.dispose();
  }

  Future<void> onStartRecording() async {
    if (isRecording) {
      return;
    }

    setState(() {
      errorMessage = null;
      recordingStartedAt = DateTime.now();
      elapsed = Duration.zero;
      isRecording = true;
    });
    _startElapsedTimer();

    await _recorderService.start(
      onRecord: _handleRecord,
      onError: _handleError,
    );
  }

  Future<void> onStopRecording() async {
    await _recorderService.stop();
    elapsedTimer?.cancel();

    if (!mounted) {
      return;
    }

    setState(() {
      isRecording = false;
    });
  }

  Future<void> onReset() async {
    if (isRecording) {
      await onStopRecording();
    }

    setState(() {
      records.clear();
      latestGps = null;
      latestAccelerometer = null;
      latestGyroscope = null;
      recordingStartedAt = null;
      elapsed = Duration.zero;
      errorMessage = null;
    });
  }

  void onExportCsv() {
    if (records.isEmpty) {
      _handleError('保存できるデータがありません。');
      return;
    }

    final csvText = CsvExportService.generate(records);
    WebDownloadService.downloadCsv(csvText, _buildCsvFileName(DateTime.now()));
  }

  void _startElapsedTimer() {
    elapsedTimer?.cancel();
    elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final startedAt = recordingStartedAt;
      if (startedAt == null || !mounted) {
        return;
      }

      setState(() {
        elapsed = DateTime.now().difference(startedAt);
      });
    });
  }

  void _handleRecord(SensorRecord record) {
    if (!mounted) {
      return;
    }

    setState(() {
      records.add(record);
      switch (record.sensorType) {
        case SensorType.gps:
          latestGps = record;
        case SensorType.accelerometer:
          latestAccelerometer = record;
        case SensorType.gyroscope:
          latestGyroscope = record;
      }
    });
  }

  void _handleError(String message) {
    if (!mounted) {
      return;
    }

    setState(() {
      if (errorMessage == null || errorMessage!.isEmpty) {
        errorMessage = message;
      } else if (!errorMessage!.contains(message)) {
        errorMessage = '$errorMessage\n$message';
      }
    });
  }

  String _buildCsvFileName(DateTime timestamp) {
    String two(int value) => value.toString().padLeft(2, '0');
    final date =
        '${timestamp.year}${two(timestamp.month)}${two(timestamp.day)}';
    final time =
        '${two(timestamp.hour)}${two(timestamp.minute)}${two(timestamp.second)}';
    return 'sensor_log_${date}_$time.csv';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Flutter Web Sensor Logger',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                StatusPanel(
                  isRecording: isRecording,
                  elapsed: elapsed,
                  recordCount: records.length,
                  errorMessage: errorMessage,
                ),
                const SizedBox(height: 12),
                ControlPanel(
                  isRecording: isRecording,
                  hasRecords: records.isNotEmpty,
                  onStart: onStartRecording,
                  onStop: onStopRecording,
                  onReset: onReset,
                  onExportCsv: onExportCsv,
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 760;
                    final cardWidth = isWide
                        ? (constraints.maxWidth - 24) / 3
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: GpsValueCard(
                            latitude: latestGps?.latitude,
                            longitude: latestGps?.longitude,
                            altitude: latestGps?.altitude,
                            speed: latestGps?.speed,
                            heading: latestGps?.heading,
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: CurrentValueCard(
                            title: '加速度',
                            x: latestAccelerometer?.x,
                            y: latestAccelerometer?.y,
                            z: latestAccelerometer?.z,
                            unit: 'm/s²',
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: CurrentValueCard(
                            title: 'ジャイロスコープ',
                            x: latestGyroscope?.x,
                            y: latestGyroscope?.y,
                            z: latestGyroscope?.z,
                            unit: 'rad/s',
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                SensorLineChart(
                  title: '加速度グラフ',
                  records: records,
                  sensorType: SensorType.accelerometer,
                ),
                const SizedBox(height: 16),
                SensorLineChart(
                  title: 'ジャイロスコープグラフ',
                  records: records,
                  sensorType: SensorType.gyroscope,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
