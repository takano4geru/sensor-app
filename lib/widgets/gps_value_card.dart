import 'package:flutter/material.dart';

import '../utils/number_format.dart';

class GpsValueCard extends StatelessWidget {
  const GpsValueCard({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.speed,
    required this.heading,
  });

  final double? latitude;
  final double? longitude;
  final double? altitude;
  final double? speed;
  final double? heading;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'GPS',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            _GpsLine(
              label: '緯度',
              value: formatOptionalDouble(latitude, fractionDigits: 6),
            ),
            _GpsLine(
              label: '経度',
              value: formatOptionalDouble(longitude, fractionDigits: 6),
            ),
            _GpsLine(
              label: '高度',
              value: '${formatOptionalDouble(altitude, fractionDigits: 2)} m',
            ),
            _GpsLine(
              label: '速度',
              value: '${formatOptionalDouble(speed, fractionDigits: 2)} m/s',
            ),
            _GpsLine(
              label: '方位',
              value: '${formatOptionalDouble(heading, fractionDigits: 2)}°',
            ),
          ],
        ),
      ),
    );
  }
}

class _GpsLine extends StatelessWidget {
  const _GpsLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
