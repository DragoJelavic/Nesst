import 'package:intl/intl.dart';

class Saint {
  const Saint({
    required this.id,
    required this.name,
    required this.feastMonth,
    required this.feastDay,
    required this.biography,
    this.patronage,
    required this.prayer,
    this.imageUrl,
    this.liturgicalColor = 'white',
  });

  final String id;
  final String name;
  final int feastMonth;
  final int feastDay;
  final String biography;
  final String? patronage;
  final String prayer;
  final String? imageUrl;
  final String liturgicalColor;

  bool get isToday {
    final now = DateTime.now();
    return now.month == feastMonth && now.day == feastDay;
  }

  String get feastDateFormatted {
    final date = DateTime(2024, feastMonth, feastDay);
    return DateFormat('d. MMMM', 'hr').format(date);
  }

  factory Saint.fromJson(Map<String, dynamic> json) {
    return Saint(
      id: json['id'] as String,
      name: json['name'] as String,
      feastMonth: json['feast_month'] as int,
      feastDay: json['feast_day'] as int,
      biography: json['biography'] as String,
      patronage: json['patronage'] as String?,
      prayer: json['prayer'] as String,
      imageUrl: json['image_url'] as String?,
      liturgicalColor: (json['liturgical_color'] as String?) ?? 'white',
    );
  }
}
