import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/faith/widgets/pray_button.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('PrayButton', () {
    testWidgets('shows male text when not prayed', (tester) async {
      await tester.pumpApp(
        PrayButton(hasPrayed: false, isMale: true, onPray: () {}),
      );
      expect(find.text('Molio sam danas'), findsOneWidget);
    });

    testWidgets('shows female text when not prayed', (tester) async {
      await tester.pumpApp(
        PrayButton(hasPrayed: false, isMale: false, onPray: () {}),
      );
      expect(find.text('Molila sam danas'), findsOneWidget);
    });

    testWidgets('shows blessing text when prayed', (tester) async {
      await tester.pumpApp(
        PrayButton(hasPrayed: true, isMale: true, onPray: () {}),
      );
      expect(find.text('Izmoljeno \u2014 Bog te blagoslovio'), findsOneWidget);
    });

    testWidgets('calls onPray when tapped and not yet prayed', (tester) async {
      var called = false;
      await tester.pumpApp(
        PrayButton(hasPrayed: false, isMale: true, onPray: () => called = true),
      );
      await tester.tap(find.byType(PrayButton));
      expect(called, isTrue);
    });

    testWidgets('does not call onPray when already prayed', (tester) async {
      var called = false;
      await tester.pumpApp(
        PrayButton(hasPrayed: true, isMale: true, onPray: () => called = true),
      );
      await tester.tap(find.byType(PrayButton));
      expect(called, isFalse);
    });
  });
}
