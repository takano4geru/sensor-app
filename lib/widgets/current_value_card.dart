import 'package:flutter/material.dart';

import '../utils/number_format.dart';

class CurrentValueCard extends StatelessWidget {
  const CurrentValueCard({
    super.key,
    required this.title,
    required this.x,
    required this.y,
    required this.z,
    required this.unit,
  });

  final String title;
  final double? x;
  final double? y;
  final double? z;
  final String unit;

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
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            _AxisValue(axis: 'x', value: x, unit: unit),
            _AxisValue(axis: 'y', value: y, unit: unit),
            _AxisValue(axis: 'z', value: z, unit: unit),
          ],
        ),
      ),
    );
  }
}

class _AxisValue extends StatelessWidget {
  const _AxisValue({
    required this.axis,
    required this.value,
    required this.unit,
  });

  final String axis;
  final double? value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              axis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Text(
              '${formatOptionalDouble(value)} $unit',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
