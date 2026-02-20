import 'package:flutter_test/flutter_test.dart';
import 'package:nutriscan/main.dart';

void main() {
  testWidgets('NutriScan app launches and shows home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NutriScanApp());
    await tester.pump();

    // Verify home screen renders core elements
    expect(find.text('Eat Smart,\nLive Strong'), findsOneWidget);
    expect(find.text('Scan Product'), findsOneWidget);
  });
}
