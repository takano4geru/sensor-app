import 'package:flutter_test/flutter_test.dart';
import 'package:sensing_app/app.dart';

void main() {
  testWidgets('renders sensor logger controls', (tester) async {
    await tester.pumpWidget(const SensorLoggerApp());

    expect(find.text('Flutter Web Sensor Logger'), findsOneWidget);
    expect(find.text('記録開始'), findsOneWidget);
    expect(find.text('記録停止'), findsOneWidget);
    expect(find.text('CSV保存'), findsOneWidget);
  });
}
