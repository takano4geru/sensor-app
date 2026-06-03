import 'sensor_type.dart';

class SensorRecord {
  final DateTime timestamp;
  final SensorType sensorType;

  final double? x;
  final double? y;
  final double? z;

  final double? latitude;
  final double? longitude;
  final double? altitude;
  final double? speed;
  final double? heading;

  const SensorRecord({
    required this.timestamp,
    required this.sensorType,
    this.x,
    this.y,
    this.z,
    this.latitude,
    this.longitude,
    this.altitude,
    this.speed,
    this.heading,
  });

  List<dynamic> toCsvRow() {
    return [
      timestamp.toIso8601String(),
      sensorType.name,
      x,
      y,
      z,
      latitude,
      longitude,
      altitude,
      speed,
      heading,
    ];
  }
}
