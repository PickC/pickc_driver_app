import 'package:flutter_test/flutter_test.dart';
import 'package:pickc_driver_app/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PickCDriverApp());
    expect(find.byType(PickCDriverApp), findsOneWidget);
  });
}
