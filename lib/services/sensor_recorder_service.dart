import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../models/sensor_record.dart';
import '../models/sensor_type.dart';

class SensorRecorderService {
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  bool _isRunning = false;

  bool get isRunning => _isRunning;

  Future<void> start({
    required void Function(SensorRecord record) onRecord,
    required void Function(String message) onError,
  }) async {
    if (_isRunning) {
      return;
    }

    _isRunning = true;

    final scheme = Uri.base.scheme;
    final host = Uri.base.host;
    final isLocalhost = host == 'localhost' || host == '127.0.0.1';
    if (scheme != 'https' && !isLocalhost) {
      onError('センサー取得にはHTTPS環境が必要です。');
    }

    await _startGps(onRecord: onRecord, onError: onError);
    _startAccelerometer(onRecord: onRecord, onError: onError);
    _startGyroscope(onRecord: onRecord, onError: onError);
  }

  Future<void> stop() async {
    await _positionSubscription?.cancel();
    await _accelerometerSubscription?.cancel();
    await _gyroscopeSubscription?.cancel();

    _positionSubscription = null;
    _accelerometerSubscription = null;
    _gyroscopeSubscription = null;
    _isRunning = false;
  }

  Future<void> _startGps({
    required void Function(SensorRecord record) onRecord,
    required void Function(String message) onError,
  }) async {
    try {
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        onError('位置情報サービスが無効です。');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        onError('位置情報の利用が許可されていません。GPS記録は無効です。');
        return;
      }

      const settings = LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 0,
      );

      _positionSubscription =
          Geolocator.getPositionStream(locationSettings: settings).listen(
            (position) {
              onRecord(
                SensorRecord(
                  timestamp: DateTime.now(),
                  sensorType: SensorType.gps,
                  latitude: position.latitude,
                  longitude: position.longitude,
                  altitude: position.altitude,
                  speed: position.speed,
                  heading: position.heading,
                ),
              );
            },
            onError: (_) => onError('GPSを取得できません。'),
            cancelOnError: false,
          );
    } catch (_) {
      onError('GPSを取得できません。');
    }
  }

  void _startAccelerometer({
    required void Function(SensorRecord record) onRecord,
    required void Function(String message) onError,
  }) {
    try {
      _accelerometerSubscription = accelerometerEventStream().listen(
        (event) {
          onRecord(
            SensorRecord(
              timestamp: DateTime.now(),
              sensorType: SensorType.accelerometer,
              x: event.x,
              y: event.y,
              z: event.z,
            ),
          );
        },
        onError: (_) => onError('加速度センサーを取得できません。'),
        cancelOnError: false,
      );
    } catch (_) {
      onError('加速度センサーを取得できません。');
    }
  }

  void _startGyroscope({
    required void Function(SensorRecord record) onRecord,
    required void Function(String message) onError,
  }) {
    try {
      _gyroscopeSubscription = gyroscopeEventStream().listen(
        (event) {
          onRecord(
            SensorRecord(
              timestamp: DateTime.now(),
              sensorType: SensorType.gyroscope,
              x: event.x,
              y: event.y,
              z: event.z,
            ),
          );
        },
        onError: (_) => onError('ジャイロスコープを取得できません。'),
        cancelOnError: false,
      );
    } catch (_) {
      onError('ジャイロスコープを取得できません。');
    }
  }
}
