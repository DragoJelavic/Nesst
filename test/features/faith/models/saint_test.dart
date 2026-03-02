import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nesst/features/faith/models/saint.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('hr', null);
  });

  group('Saint', () {
    final json = {
      'id': 'abc-123',
      'name': 'Sveti Kazimir',
      'feast_month': 3,
      'feast_day': 4,
      'biography': 'Sveti Kazimir bio je kraljevski princ.',
      'patronage': 'Zaštitnik mladih',
      'prayer': 'Sveti Kazimire, pomozi nam.',
      'image_url': null,
      'liturgical_color': 'white',
    };

    test('fromJson parses all fields', () {
      final saint = Saint.fromJson(json);
      expect(saint.id, 'abc-123');
      expect(saint.name, 'Sveti Kazimir');
      expect(saint.feastMonth, 3);
      expect(saint.feastDay, 4);
      expect(saint.biography, 'Sveti Kazimir bio je kraljevski princ.');
      expect(saint.patronage, 'Zaštitnik mladih');
      expect(saint.prayer, 'Sveti Kazimire, pomozi nam.');
      expect(saint.imageUrl, isNull);
      expect(saint.liturgicalColor, 'white');
    });

    test('isToday returns true when feast matches today', () {
      final now = DateTime.now();
      final todaySaint = Saint.fromJson({
        ...json,
        'feast_month': now.month,
        'feast_day': now.day,
      });
      expect(todaySaint.isToday, isTrue);
    });

    test('isToday returns false when feast does not match', () {
      final saint =
          Saint.fromJson({...json, 'feast_month': 12, 'feast_day': 25});
      if (DateTime.now().month != 12 || DateTime.now().day != 25) {
        expect(saint.isToday, isFalse);
      }
    });

    test('feastDateFormatted returns Croatian date string', () {
      final saint = Saint.fromJson(json);
      expect(saint.feastDateFormatted, '4. ožujka');
    });
  });
}
