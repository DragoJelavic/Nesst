import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/main.dart';

void main() {
  testWidgets('App renders', (WidgetTester tester) async {
    await tester.pumpWidget(const NesseApp());
    await tester.pumpAndSettle();
  });
}
