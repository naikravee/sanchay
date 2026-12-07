import 'package:flutter_test/flutter_test.dart';
import 'package:sanchay/main.dart';

void main() {
  testWidgets('Sanchay app renders successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const SanchayApp());

    expect(find.byType(SanchayApp), findsOneWidget);
  });
}