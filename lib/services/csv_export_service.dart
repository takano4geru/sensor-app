import 'package:csv/csv.dart';

import '../models/sensor_record.dart';

class CsvExportService {
  static const List<String> header = [
    'timestamp',
    'sensor_type',
    'x',
    'y',
    'z',
    'latitude',
    'longitude',
    'altitude',
    'speed',
    'heading',
  ];

  static String generate(List<SensorRecord> records) {
    final rows = <List<dynamic>>[
      header,
      ...records.map(
        (record) => record.toCsvRow().map((value) => value ?? '').toList(),
      ),
    ];

    return const CsvEncoder().convert(rows);
  }
}
