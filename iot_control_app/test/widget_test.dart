import 'package:flutter_test/flutter_test.dart';
import 'package:iot_control_app/main.dart';

void main() {
  testWidgets('NeoHouse app loads', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const NeoHouseApp());

    // Let async widgets (AuthGate) load
    await tester.pumpAndSettle();

    // Just check app renders without crash
    expect(find.byType(NeoHouseApp), findsOneWidget);
  });
}
