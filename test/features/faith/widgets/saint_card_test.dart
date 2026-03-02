import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/faith/models/saint.dart';
import 'package:nesst/features/faith/widgets/saint_card.dart';
import '../../../helpers/pump_app.dart';

void main() {
  final testSaint = Saint(
    id: 'abc',
    name: 'Sveti Kazimir',
    feastMonth: 3,
    feastDay: 4,
    biography: 'Bio text',
    patronage: 'Zaštitnik mladih',
    prayer: 'Prayer text',
  );

  group('SaintCard', () {
    testWidgets('displays saint name', (tester) async {
      await tester.pumpApp(
        SaintCard(saint: testSaint, hasPrayed: false, isMale: true, onTap: () {}, onPray: () {}),
      );
      expect(find.text('Sveti Kazimir'), findsOneWidget);
    });

    testWidgets('displays SVETAC DANA label', (tester) async {
      await tester.pumpApp(
        SaintCard(saint: testSaint, hasPrayed: false, isMale: true, onTap: () {}, onPray: () {}),
      );
      expect(find.text('SVETAC DANA'), findsOneWidget);
    });

    testWidgets('displays patronage', (tester) async {
      await tester.pumpApp(
        SaintCard(saint: testSaint, hasPrayed: false, isMale: true, onTap: () {}, onPray: () {}),
      );
      expect(find.text('Zaštitnik mladih'), findsOneWidget);
    });

    testWidgets('displays read prayer link', (tester) async {
      await tester.pumpApp(
        SaintCard(saint: testSaint, hasPrayed: false, isMale: true, onTap: () {}, onPray: () {}),
      );
      expect(find.text('\u010citaj molitvu \u2192'), findsOneWidget);
    });

    testWidgets('calls onTap when read prayer is tapped', (tester) async {
      var tapped = false;
      await tester.pumpApp(
        SaintCard(saint: testSaint, hasPrayed: false, isMale: true, onTap: () => tapped = true, onPray: () {}),
      );
      await tester.tap(find.text('\u010citaj molitvu \u2192'));
      expect(tapped, isTrue);
    });
  });
}
