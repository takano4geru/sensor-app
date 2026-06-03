import 'package:flutter/material.dart';

class ControlPanel extends StatelessWidget {
  const ControlPanel({
    super.key,
    required this.isRecording,
    required this.hasRecords,
    required this.onStart,
    required this.onStop,
    required this.onReset,
    required this.onExportCsv,
  });

  final bool isRecording;
  final bool hasRecords;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final VoidCallback onReset;
  final VoidCallback onExportCsv;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: isRecording ? null : onStart,
              icon: const Icon(Icons.play_arrow),
              label: const Text('記録開始'),
            ),
            FilledButton.tonalIcon(
              onPressed: isRecording ? onStop : null,
              icon: const Icon(Icons.stop),
              label: const Text('記録停止'),
            ),
            OutlinedButton.icon(
              onPressed: hasRecords || isRecording ? onReset : null,
              icon: const Icon(Icons.refresh),
              label: const Text('リセット'),
            ),
            OutlinedButton.icon(
              onPressed: hasRecords ? onExportCsv : null,
              icon: const Icon(Icons.download),
              label: const Text('CSV保存'),
            ),
          ],
        ),
      ),
    );
  }
}
