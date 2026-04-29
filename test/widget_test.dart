import 'package:flutter_test/flutter_test.dart';
import 'package:smart_expense/main.dart';

void main() {
  testWidgets('SmartExpenseApp builds successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SmartExpenseApp());

    // Verify the app loads
    expect(find.text('Smart Expense'), findsOneWidget);
  });
}
