# Dashboard & Saint of the Day Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build the Dashboard screen (greeting, saint card, tasks summary, Couple's Pulse, stats) and Saint Detail screen (warm reading layout, prayer text, pray button with streak tracking), wired to Supabase.

**Architecture:** Feature-first Flutter with Riverpod providers. Models map to Supabase tables. Providers use Supabase queries and RPCs. Shared widgets (SaintCard, PrayButton, TaskRow, etc.) are composed into screens. Saint Detail is a full-screen push route from Dashboard.

**Tech Stack:** Flutter, flutter_riverpod, supabase_flutter, go_router, google_fonts, intl

---

## Wave 1: Data Layer (parallelizable — no interdependencies)

### Task 1: Seed Saints Migration

**Files:**
- Create: `supabase/migrations/002_seed_saints.sql`

**Step 1: Write the seed migration**

```sql
-- Seed 7 Croatian saints (March 2-8) for development
INSERT INTO public.saints (name, feast_month, feast_day, biography, patronage, prayer, liturgical_color) VALUES

('Sveti Čedomil (Chad)', 3, 2,
 'Sveti Čedomil bio je anglosaksonski biskup Mercije u 7. stoljeću. Poznat po poniznosti i jednostavnom životu, putovao je pješice umjesto na konju. Bio je učenik svetog Aidana na Lindisfarneu. Kao biskup, posvetio se evangelizaciji i molitvi, živeći u strogoj askezi. Umro je od kuge 672. godine.',
 'Zaštitnik poniznosti',
 'Sveti Čedomile, uči nas poniznosti u svakodnevnom životu. Pomozi nam služiti drugima s radošću i ljubavlju. Po tvom zagovoru, daj nam snage hoditi putem jednostavnosti. Amen.',
 'white'),

('Sveta Kunigunda', 3, 3,
 'Sveta Kunigunda bila je njemačka carica, supruga cara Henrika II. Zajedno su živjeli u pobožnom braku posvećenom Bogu. Nakon suprugove smrti, povukla se u benediktinski samostan u Kaufungenu. Bila je poznata po milosrđu prema siromašnima i gradnji crkava. Proglašena svetom 1200. godine.',
 'Zaštitnica bračnih parova',
 'Sveta Kunigundo, zaštitnice bračnih parova, moli za naš brak. Pomozi nam rasti u vjeri i ljubavi kao što si ti rasla sa svetim Henrikom. Blagoslovi naš zajednički put. Amen.',
 'white'),

('Sveti Kazimir', 3, 4,
 'Sveti Kazimir bio je kraljevski princ Poljske i Litve u 15. stoljeću. Odbio je krunu i posvetio život molitvi i služenju siromašnima. Poznat po dubokoj pobožnosti prema Blaženoj Djevici Mariji, svakodnevno je molio njezin himan. Umro je mlad od tuberkuloze s 25 godina.',
 'Zaštitnik mladih i Litve',
 'Sveti Kazimire, mladiću čista srca, pomozi nam staviti Boga na prvo mjesto u životu. Nauči nas da prava veličina nije u moći nego u poniznoj službi. Po tvom zagovoru, ojačaj našu vjeru. Amen.',
 'white'),

('Sveti Ivan Josip od Križa', 3, 5,
 'Sveti Ivan Josip od Križa bio je talijanski franjevac i mistik 18. stoljeća. Radio je među siromašnima Napulja, posjećujući zatvorenike i bolesnike. Poznat po darovima proroštva i čudesa, privlačio je mnoge vjernike. Kanoniziran je 1839. godine.',
 'Zaštitnik ispovjednika',
 'Sveti Ivane Josipe, vjerni sljedbeniku Kristov, pomozi nam svjedočiti vjeru djelima ljubavi. Daj nam srce otvoreno za potrebe drugih. Po tvom primjeru, nauči nas služiti s radošću. Amen.',
 'white'),

('Sveta Koleta', 3, 6,
 'Sveta Koleta bila je francuska redovnica i reformatorica reda Klarisa u 15. stoljeću. Dobila je posebnu dozvolu od pape za reformu franjevačkih samostana. Osnovala je 17 reformiranih samostana diljem Francuske i Belgije. Bila je poznata po mističnim iskustvima i strogom postu.',
 'Zaštitnica trudnica',
 'Sveta Koleto, hrabra reformatorice, pomozi nam obnoviti svoju vjeru svaki dan. Moli za sve trudnice i obitelji koje čekaju novo dijete. Po tvom zagovoru, daruj nam snagu za obnovu. Amen.',
 'white'),

('Svete Perpetua i Felicita', 3, 7,
 'Svete Perpetua i Felicita bile su kršćanske mučenice iz Kartage u 3. stoljeću. Perpetua je bila mlada plemkinja, a Felicita njezina sluškinja. Zajedno su uhićene i osuđene na smrt u areni. Njihova hrabrost i vjera nadahnule su mnoge kršćane kroz stoljeća.',
 'Zaštitnice majki i prijateljica',
 'Svete Perpetuo i Felicito, mučenice nepokolebljive vjere, dajte nam hrabrosti svjedočiti svoju vjeru. Pomozite nam biti vjerni prijatelji jedni drugima. Po vašem zagovoru, ojačajte naše zajedništvo. Amen.',
 'red'),

('Sveti Ivan od Boga', 3, 8,
 'Sveti Ivan od Boga bio je portugalski redovnik i osnivač Reda milosrdne braće (Hospitalaca) u 16. stoljeću. Nakon obraćenja, posvetio se brizi o bolesnima i siromašnima u Granadi. Osnovao je bolnicu koja je postala uzor kršćanskog milosrđa. Proglašen zaštitnikom bolničara.',
 'Zaštitnik bolničara i bolesnih',
 'Sveti Ivane od Boga, uzore milosrđa, pomozi nam prepoznati Krista u bolesnima i potrebitima. Daj nam srce puno suosjećanja i ruke spremne za službu. Po tvom zagovoru, blagoslovi sve koji se brinu za bolesne. Amen.',
 'white')

ON CONFLICT (feast_month, feast_day) DO NOTHING;
```

**Step 2: Apply the migration**

Run via Supabase MCP tool: `apply_migration` with name `seed_saints` and the SQL above.

**Step 3: Verify**

Run: `execute_sql` with `SELECT name, feast_month, feast_day FROM saints ORDER BY feast_day;`
Expected: 7 rows for March 2-8.

**Step 4: Commit**

```bash
git add supabase/migrations/002_seed_saints.sql
git commit -m "feat: seed 7 Croatian saints for March 2-8"
```

---

### Task 2: Saint Model

**Files:**
- Create: `lib/features/faith/models/saint.dart`
- Create: `test/features/faith/models/saint_test.dart`

**Step 1: Write the failing test**

```dart
// test/features/faith/models/saint_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/faith/models/saint.dart';

void main() {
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
      final saint = Saint.fromJson({...json, 'feast_month': 12, 'feast_day': 25});
      // Only false if today is not Dec 25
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
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/features/faith/models/saint_test.dart`
Expected: FAIL — `Saint` class not found.

**Step 3: Write the model**

```dart
// lib/features/faith/models/saint.dart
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
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/features/faith/models/saint_test.dart`
Expected: All 4 tests PASS.

**Step 5: Commit**

```bash
git add lib/features/faith/models/saint.dart test/features/faith/models/saint_test.dart
git commit -m "feat: add Saint model with fromJson and isToday"
```

---

### Task 3: TaskSummary Model

**Files:**
- Create: `lib/features/tasks/models/task_summary.dart`
- Create: `test/features/tasks/models/task_summary_test.dart`

**Step 1: Write the failing test**

```dart
// test/features/tasks/models/task_summary_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/tasks/models/task_summary.dart';

void main() {
  group('TaskSummary', () {
    final json = {
      'id': 'task-1',
      'title': 'Kupiti kruh',
      'assigned_to': 'user-1',
      'due_date': '2026-03-02',
      'priority': 'high',
      'is_completed': false,
      'created_by': 'user-1',
    };

    test('fromJson parses all fields', () {
      final task = TaskSummary.fromJson(json);
      expect(task.id, 'task-1');
      expect(task.title, 'Kupiti kruh');
      expect(task.assignedTo, 'user-1');
      expect(task.dueDate, DateTime(2026, 3, 2));
      expect(task.priority, 'high');
      expect(task.isCompleted, isFalse);
      expect(task.createdBy, 'user-1');
    });

    test('fromJson handles null due_date', () {
      final task = TaskSummary.fromJson({...json, 'due_date': null});
      expect(task.dueDate, isNull);
    });

    test('fromJson handles null assigned_to', () {
      final task = TaskSummary.fromJson({...json, 'assigned_to': null});
      expect(task.assignedTo, isNull);
    });

    test('isDueToday returns true for today', () {
      final todayStr = DateTime.now().toIso8601String().split('T').first;
      final task = TaskSummary.fromJson({...json, 'due_date': todayStr});
      expect(task.isDueToday, isTrue);
    });
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/features/tasks/models/task_summary_test.dart`
Expected: FAIL — `TaskSummary` class not found.

**Step 3: Write the model**

```dart
// lib/features/tasks/models/task_summary.dart
class TaskSummary {
  const TaskSummary({
    required this.id,
    required this.title,
    this.assignedTo,
    this.dueDate,
    this.priority = 'medium',
    this.isCompleted = false,
    required this.createdBy,
  });

  final String id;
  final String title;
  final String? assignedTo;
  final DateTime? dueDate;
  final String priority;
  final bool isCompleted;
  final String createdBy;

  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  factory TaskSummary.fromJson(Map<String, dynamic> json) {
    return TaskSummary(
      id: json['id'] as String,
      title: json['title'] as String,
      assignedTo: json['assigned_to'] as String?,
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
      priority: (json['priority'] as String?) ?? 'medium',
      isCompleted: (json['is_completed'] as bool?) ?? false,
      createdBy: json['created_by'] as String,
    );
  }
}
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/features/tasks/models/task_summary_test.dart`
Expected: All 4 tests PASS.

**Step 5: Commit**

```bash
git add lib/features/tasks/models/task_summary.dart test/features/tasks/models/task_summary_test.dart
git commit -m "feat: add TaskSummary model with fromJson"
```

---

## Wave 2: Providers (depend on models from Wave 1)

### Task 4: Faith Providers (saint of the day, prayer completion, streak)

**Files:**
- Create: `lib/features/faith/providers/faith_providers.dart`
- Create: `test/features/faith/providers/faith_providers_test.dart`

**Step 1: Write the failing tests**

```dart
// test/features/faith/providers/faith_providers_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/faith/models/saint.dart';
import 'package:nesst/features/faith/providers/faith_providers.dart';

void main() {
  group('saintOfTheDayProvider', () {
    test('returns a Saint when data exists', () async {
      final now = DateTime.now();
      final mockSaint = Saint(
        id: 'abc',
        name: 'Sveti Test',
        feastMonth: now.month,
        feastDay: now.day,
        biography: 'Bio text',
        prayer: 'Prayer text',
      );

      final container = ProviderContainer(
        overrides: [
          saintOfTheDayProvider.overrideWith((ref) async => mockSaint),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(saintOfTheDayProvider.future);
      expect(result, isNotNull);
      expect(result!.name, 'Sveti Test');
    });

    test('returns null when no saint for today', () async {
      final container = ProviderContainer(
        overrides: [
          saintOfTheDayProvider.overrideWith((ref) async => null),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(saintOfTheDayProvider.future);
      expect(result, isNull);
    });
  });

  group('prayerStreakProvider', () {
    test('returns streak count', () async {
      final container = ProviderContainer(
        overrides: [
          prayerStreakProvider.overrideWith((ref) async => 5),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(prayerStreakProvider.future);
      expect(result, 5);
    });
  });

  group('couplePrayerDaysProvider', () {
    test('returns couple prayer days count', () async {
      final container = ProviderContainer(
        overrides: [
          couplePrayerDaysProvider.overrideWith((ref) async => 3),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(couplePrayerDaysProvider.future);
      expect(result, 3);
    });
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/features/faith/providers/faith_providers_test.dart`
Expected: FAIL — providers not found.

**Step 3: Write the providers**

```dart
// lib/features/faith/providers/faith_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/saint.dart';

/// Today's saint based on feast_month and feast_day.
final saintOfTheDayProvider = FutureProvider<Saint?>((ref) async {
  final now = DateTime.now();
  final response = await SupabaseConfig.client
      .from('saints')
      .select()
      .eq('feast_month', now.month)
      .eq('feast_day', now.day)
      .maybeSingle();

  if (response == null) return null;
  return Saint.fromJson(response);
});

/// Whether the current user has prayed today (saint prayer type).
final hasPrayedTodayProvider = StreamProvider<bool>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return Stream.value(false);

  return SupabaseConfig.client
      .from('prayer_completions')
      .stream(primaryKey: ['id'])
      .eq('user_id', user.id)
      .map((rows) {
        final today = DateTime.now();
        return rows.any((row) {
          final completedAt = DateTime.parse(row['completed_at'] as String);
          return completedAt.year == today.year &&
              completedAt.month == today.month &&
              completedAt.day == today.day &&
              row['prayer_type'] == 'saint';
        });
      });
});

/// User's consecutive prayer streak (days).
final prayerStreakProvider = FutureProvider<int>((ref) async {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return 0;

  final result = await SupabaseConfig.client
      .rpc('get_prayer_streak', params: {'p_user_id': user.id});

  return (result as int?) ?? 0;
});

/// Days this week both partners prayed.
final couplePrayerDaysProvider = FutureProvider<int>((ref) async {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || user.coupleId == null) return 0;

  final result = await SupabaseConfig.client.rpc(
    'get_couple_prayer_days_this_week',
    params: {'p_couple_id': user.coupleId},
  );

  return (result as int?) ?? 0;
});

/// Records a saint prayer completion for today.
final prayForSaintProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;

    await SupabaseConfig.client.from('prayer_completions').insert({
      'user_id': user.id,
      'couple_id': user.coupleId,
      'prayer_type': 'saint',
      'prayer_ref': 'saint_of_the_day',
    });

    // Refresh dependent providers
    ref.invalidate(hasPrayedTodayProvider);
    ref.invalidate(prayerStreakProvider);
    ref.invalidate(couplePrayerDaysProvider);
  };
});
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/features/faith/providers/faith_providers_test.dart`
Expected: All 3 tests PASS.

**Step 5: Commit**

```bash
git add lib/features/faith/providers/faith_providers.dart test/features/faith/providers/faith_providers_test.dart
git commit -m "feat: add faith providers (saint, prayer completion, streak)"
```

---

### Task 5: Task Summary Providers

**Files:**
- Create: `lib/features/tasks/providers/task_providers.dart`
- Create: `test/features/tasks/providers/task_providers_test.dart`

**Step 1: Write the failing tests**

```dart
// test/features/tasks/providers/task_providers_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/tasks/models/task_summary.dart';
import 'package:nesst/features/tasks/providers/task_providers.dart';

void main() {
  group('myTasksTodayProvider', () {
    test('returns list of task summaries', () async {
      final mockTasks = [
        TaskSummary(id: '1', title: 'Test', createdBy: 'u1'),
      ];

      final container = ProviderContainer(
        overrides: [
          myTasksTodayProvider.overrideWith((ref) => Stream.value(mockTasks)),
        ],
      );
      addTearDown(container.dispose);

      // Let the stream emit
      await container.read(myTasksTodayProvider.future);
      final result = container.read(myTasksTodayProvider).valueOrNull;
      expect(result, hasLength(1));
      expect(result!.first.title, 'Test');
    });
  });

  group('partnerTasksTodayProvider', () {
    test('returns list of partner tasks', () async {
      final container = ProviderContainer(
        overrides: [
          partnerTasksTodayProvider
              .overrideWith((ref) => Stream.value(<TaskSummary>[])),
        ],
      );
      addTearDown(container.dispose);

      await container.read(partnerTasksTodayProvider.future);
      final result = container.read(partnerTasksTodayProvider).valueOrNull;
      expect(result, isEmpty);
    });
  });

  group('completedTodayCountProvider', () {
    test('returns count', () async {
      final container = ProviderContainer(
        overrides: [
          completedTodayCountProvider.overrideWith((ref) async => 3),
        ],
      );
      addTearDown(container.dispose);

      final result =
          await container.read(completedTodayCountProvider.future);
      expect(result, 3);
    });
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/features/tasks/providers/task_providers_test.dart`
Expected: FAIL — providers not found.

**Step 3: Write the providers**

```dart
// lib/features/tasks/providers/task_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/task_summary.dart';

/// My incomplete tasks due today or overdue (max 4 for Dashboard).
final myTasksTodayProvider = StreamProvider<List<TaskSummary>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || user.coupleId == null) return Stream.value([]);

  final todayStr = DateTime.now().toIso8601String().split('T').first;

  return SupabaseConfig.client
      .from('tasks')
      .stream(primaryKey: ['id'])
      .eq('couple_id', user.coupleId!)
      .map((rows) {
        return rows
            .where((r) =>
                r['assigned_to'] == user.id &&
                r['is_completed'] == false &&
                r['due_date'] != null &&
                (r['due_date'] as String).compareTo(todayStr) <= 0)
            .take(4)
            .map((r) => TaskSummary.fromJson(r))
            .toList();
      });
});

/// Partner's incomplete tasks due today or overdue (max 3 for Dashboard).
final partnerTasksTodayProvider = StreamProvider<List<TaskSummary>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || user.coupleId == null) return Stream.value([]);

  final todayStr = DateTime.now().toIso8601String().split('T').first;

  return SupabaseConfig.client
      .from('tasks')
      .stream(primaryKey: ['id'])
      .eq('couple_id', user.coupleId!)
      .map((rows) {
        return rows
            .where((r) =>
                r['assigned_to'] != null &&
                r['assigned_to'] != user.id &&
                r['is_completed'] == false &&
                r['due_date'] != null &&
                (r['due_date'] as String).compareTo(todayStr) <= 0)
            .take(3)
            .map((r) => TaskSummary.fromJson(r))
            .toList();
      });
});

/// Count of tasks completed today for the couple.
final completedTodayCountProvider = FutureProvider<int>((ref) async {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null || user.coupleId == null) return 0;

  final todayStr = DateTime.now().toIso8601String().split('T').first;

  final response = await SupabaseConfig.client
      .from('tasks')
      .select('id')
      .eq('couple_id', user.coupleId!)
      .eq('is_completed', true)
      .gte('completed_at', todayStr);

  return (response as List).length;
});
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/features/tasks/providers/task_providers_test.dart`
Expected: All 3 tests PASS.

**Step 5: Commit**

```bash
git add lib/features/tasks/providers/task_providers.dart test/features/tasks/providers/task_providers_test.dart
git commit -m "feat: add task summary providers for dashboard"
```

---

### Task 6: Router Update — Add /home/saint Route

**Files:**
- Modify: `lib/core/router.dart`
- Create: `lib/features/faith/screens/saint_detail_screen.dart` (placeholder)

**Step 1: Create placeholder SaintDetailScreen**

```dart
// lib/features/faith/screens/saint_detail_screen.dart
import 'package:flutter/material.dart';
import '../../../core/constants.dart';

class SaintDetailScreen extends StatelessWidget {
  const SaintDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.faithBg,
      body: Center(child: Text('Saint Detail')),
    );
  }
}
```

**Step 2: Add the route to router.dart**

In `lib/core/router.dart`, add the import at the top:
```dart
import '../features/faith/screens/saint_detail_screen.dart';
```

Change the `/home` branch from:
```dart
StatefulShellBranch(routes: [
  GoRoute(
    path: '/home',
    builder: (context, state) => const DashboardScreen(),
  ),
]),
```

To:
```dart
StatefulShellBranch(routes: [
  GoRoute(
    path: '/home',
    builder: (context, state) => const DashboardScreen(),
    routes: [
      GoRoute(
        path: 'saint',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SaintDetailScreen(),
      ),
    ],
  ),
]),
```

**Step 3: Run flutter analyze**

Run: `flutter analyze`
Expected: No issues found.

**Step 4: Commit**

```bash
git add lib/core/router.dart lib/features/faith/screens/saint_detail_screen.dart
git commit -m "feat: add /home/saint route with placeholder screen"
```

---

## Wave 3: Shared Widgets (depend on models + providers)

### Task 7: PrayButton Widget

**Files:**
- Create: `lib/features/faith/widgets/pray_button.dart`
- Create: `test/features/faith/widgets/pray_button_test.dart`

**Step 1: Write the failing test**

```dart
// test/features/faith/widgets/pray_button_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/faith/widgets/pray_button.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('PrayButton', () {
    testWidgets('shows gender-aware text when not prayed', (tester) async {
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

      expect(find.text('Izmoljeno — Bog te blagoslovio'), findsOneWidget);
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
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/features/faith/widgets/pray_button_test.dart`
Expected: FAIL — `PrayButton` not found.

**Step 3: Write the widget**

```dart
// lib/features/faith/widgets/pray_button.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants.dart';
import '../../../core/strings.dart';

class PrayButton extends StatelessWidget {
  const PrayButton({
    super.key,
    required this.hasPrayed,
    required this.isMale,
    required this.onPray,
  });

  final bool hasPrayed;
  final bool isMale;
  final VoidCallback onPray;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          gradient: hasPrayed
              ? null
              : const LinearGradient(
                  colors: [AppColors.faithGold, Color(0xFFD4A843)],
                ),
          color: hasPrayed ? AppColors.success : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.card),
            onTap: hasPrayed
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    onPray();
                  },
            child: Center(
              child: Text(
                hasPrayed
                    ? S.prayedBlessing
                    : S.prayedStatus(isMale),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/features/faith/widgets/pray_button_test.dart`
Expected: All 5 tests PASS.

**Step 5: Commit**

```bash
git add lib/features/faith/widgets/pray_button.dart test/features/faith/widgets/pray_button_test.dart
git commit -m "feat: add PrayButton widget with gold/green toggle"
```

---

### Task 8: SaintCard Widget

**Files:**
- Create: `lib/features/faith/widgets/saint_card.dart`
- Create: `test/features/faith/widgets/saint_card_test.dart`

**Step 1: Write the failing test**

```dart
// test/features/faith/widgets/saint_card_test.dart
import 'package:flutter/material.dart';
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
        SaintCard(
          saint: testSaint,
          hasPrayed: false,
          isMale: true,
          onTap: () {},
          onPray: () {},
        ),
      );

      expect(find.text('Sveti Kazimir'), findsOneWidget);
    });

    testWidgets('displays SVETAC DANA label', (tester) async {
      await tester.pumpApp(
        SaintCard(
          saint: testSaint,
          hasPrayed: false,
          isMale: true,
          onTap: () {},
          onPray: () {},
        ),
      );

      expect(find.text('SVETAC DANA'), findsOneWidget);
    });

    testWidgets('displays patronage', (tester) async {
      await tester.pumpApp(
        SaintCard(
          saint: testSaint,
          hasPrayed: false,
          isMale: true,
          onTap: () {},
          onPray: () {},
        ),
      );

      expect(find.text('Zaštitnik mladih'), findsOneWidget);
    });

    testWidgets('displays read prayer link', (tester) async {
      await tester.pumpApp(
        SaintCard(
          saint: testSaint,
          hasPrayed: false,
          isMale: true,
          onTap: () {},
          onPray: () {},
        ),
      );

      expect(find.text('Čitaj molitvu →'), findsOneWidget);
    });

    testWidgets('calls onTap when card is tapped', (tester) async {
      var tapped = false;
      await tester.pumpApp(
        SaintCard(
          saint: testSaint,
          hasPrayed: false,
          isMale: true,
          onTap: () => tapped = true,
          onPray: () {},
        ),
      );

      await tester.tap(find.text('Čitaj molitvu →'));
      expect(tapped, isTrue);
    });
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/features/faith/widgets/saint_card_test.dart`
Expected: FAIL — `SaintCard` not found.

**Step 3: Write the widget**

```dart
// lib/features/faith/widgets/saint_card.dart
import 'package:flutter/material.dart';
import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../../core/theme.dart';
import '../models/saint.dart';
import 'pray_button.dart';

class SaintCard extends StatelessWidget {
  const SaintCard({
    super.key,
    required this.saint,
    required this.hasPrayed,
    required this.isMale,
    required this.onTap,
    required this.onPray,
  });

  final Saint saint;
  final bool hasPrayed;
  final bool isMale;
  final VoidCallback onTap;
  final VoidCallback onPray;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.faithBg, AppColors.faithWarm],
        ),
        border: Border.all(
          color: AppColors.faithGold.withValues(alpha: 0.15),
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SVETAC DANA',
                      style: AppTheme.faithLabel,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      saint.name,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brand,
                      ),
                    ),
                    if (saint.patronage != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        saint.patronage!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: AppColors.gray,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.faithGold.withValues(alpha: 0.12),
                ),
                child: const Center(
                  child: Text('🙏', style: TextStyle(fontSize: 24)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              GestureDetector(
                onTap: onTap,
                child: Text(
                  S.readPrayer,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 140,
                height: 36,
                child: PrayButton(
                  hasPrayed: hasPrayed,
                  isMale: isMale,
                  onPray: onPray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/features/faith/widgets/saint_card_test.dart`
Expected: All 5 tests PASS.

**Step 5: Commit**

```bash
git add lib/features/faith/widgets/saint_card.dart test/features/faith/widgets/saint_card_test.dart
git commit -m "feat: add SaintCard widget with warm gradient design"
```

---

### Task 9: TaskRow Widget

**Files:**
- Create: `lib/features/tasks/widgets/task_row.dart`
- Create: `test/features/tasks/widgets/task_row_test.dart`

**Step 1: Write the failing test**

```dart
// test/features/tasks/widgets/task_row_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/tasks/models/task_summary.dart';
import 'package:nesst/features/tasks/widgets/task_row.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('TaskRow', () {
    testWidgets('displays task title', (tester) async {
      final task = TaskSummary(
        id: '1',
        title: 'Kupiti kruh',
        priority: 'high',
        createdBy: 'u1',
      );

      await tester.pumpApp(TaskRow(task: task));
      expect(find.text('Kupiti kruh'), findsOneWidget);
    });

    testWidgets('shows high priority border color', (tester) async {
      final task = TaskSummary(
        id: '1',
        title: 'Hitno',
        priority: 'high',
        createdBy: 'u1',
      );

      await tester.pumpApp(TaskRow(task: task));

      // Find the checkbox container
      final container = tester.widget<Container>(
        find.byKey(const Key('task-checkbox-1')),
      );
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.border, isNotNull);
    });

    testWidgets('shows due date when present', (tester) async {
      final task = TaskSummary(
        id: '1',
        title: 'Test',
        priority: 'medium',
        dueDate: DateTime(2026, 3, 2),
        createdBy: 'u1',
      );

      await tester.pumpApp(TaskRow(task: task));
      expect(find.text('2. ožu'), findsOneWidget);
    });
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/features/tasks/widgets/task_row_test.dart`
Expected: FAIL — `TaskRow` not found.

**Step 3: Write the widget**

```dart
// lib/features/tasks/widgets/task_row.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants.dart';
import '../models/task_summary.dart';

class TaskRow extends StatelessWidget {
  const TaskRow({super.key, required this.task});

  final TaskSummary task;

  Color get _priorityColor {
    switch (task.priority) {
      case 'high':
        return AppColors.pulse;
      case 'medium':
        return AppColors.accent;
      default:
        return AppColors.lightGray;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            key: Key('task-checkbox-${task.id}'),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _priorityColor, width: 2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              task.title,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.brand,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (task.dueDate != null)
            Text(
              DateFormat('d. MMM', 'hr').format(task.dueDate!),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.gray,
              ),
            ),
        ],
      ),
    );
  }
}
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/features/tasks/widgets/task_row_test.dart`
Expected: All 3 tests PASS.

**Step 5: Commit**

```bash
git add lib/features/tasks/widgets/task_row.dart test/features/tasks/widgets/task_row_test.dart
git commit -m "feat: add TaskRow widget with priority checkbox"
```

---

### Task 10: CouplePulseBadge and StatsRow Widgets

**Files:**
- Create: `lib/features/dashboard/widgets/couple_pulse_badge.dart`
- Create: `lib/features/dashboard/widgets/stats_row.dart`
- Create: `test/features/dashboard/widgets/dashboard_widgets_test.dart`

**Step 1: Write the failing tests**

```dart
// test/features/dashboard/widgets/dashboard_widgets_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/features/dashboard/widgets/couple_pulse_badge.dart';
import 'package:nesst/features/dashboard/widgets/stats_row.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('CouplePulseBadge', () {
    testWidgets('displays score', (tester) async {
      await tester.pumpApp(const CouplePulseBadge(score: 3));
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('displays heart icon', (tester) async {
      await tester.pumpApp(const CouplePulseBadge(score: 5));
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    });
  });

  group('StatsRow', () {
    testWidgets('displays all three stats', (tester) async {
      await tester.pumpApp(
        const StatsRow(completedToday: 2, prayerStreak: 5, coupleWeekDays: 3),
      );

      expect(find.text('2'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('displays Croatian labels', (tester) async {
      await tester.pumpApp(
        const StatsRow(completedToday: 0, prayerStreak: 0, coupleWeekDays: 0),
      );

      expect(find.text('Gotovo danas'), findsOneWidget);
      expect(find.text('Molitveni niz'), findsOneWidget);
      expect(find.text('Ovaj tjedan'), findsOneWidget);
    });
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/features/dashboard/widgets/dashboard_widgets_test.dart`
Expected: FAIL — widgets not found.

**Step 3: Write CouplePulseBadge**

```dart
// lib/features/dashboard/widgets/couple_pulse_badge.dart
import 'package:flutter/material.dart';
import '../../../core/constants.dart';

class CouplePulseBadge extends StatelessWidget {
  const CouplePulseBadge({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.pulse, Color(0xFFFF8E8E)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.pulse.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.favorite_rounded, color: Colors.white, size: 16),
          Text(
            '$score',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
```

**Step 4: Write StatsRow**

```dart
// lib/features/dashboard/widgets/stats_row.dart
import 'package:flutter/material.dart';
import '../../../core/constants.dart';
import '../../../core/strings.dart';

class StatsRow extends StatelessWidget {
  const StatsRow({
    super.key,
    required this.completedToday,
    required this.prayerStreak,
    required this.coupleWeekDays,
  });

  final int completedToday;
  final int prayerStreak;
  final int coupleWeekDays;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          _StatItem(value: '$completedToday', label: S.doneToday),
          _divider(),
          _StatItem(value: '$prayerStreak', label: S.prayerStreak, emoji: '🔥'),
          _divider(),
          _StatItem(value: '$coupleWeekDays', label: S.thisWeek),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 32,
      color: AppColors.divider,
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.value,
    required this.label,
    this.emoji,
  });

  final String value;
  final String label;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (emoji != null) ...[
                Text(emoji!, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
              ],
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brand,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.gray,
            ),
          ),
        ],
      ),
    );
  }
}
```

**Step 5: Run test to verify it passes**

Run: `flutter test test/features/dashboard/widgets/dashboard_widgets_test.dart`
Expected: All 4 tests PASS.

**Step 6: Commit**

```bash
git add lib/features/dashboard/widgets/ test/features/dashboard/widgets/
git commit -m "feat: add CouplePulseBadge and StatsRow widgets"
```

---

## Wave 4: Screens (depend on widgets + providers)

### Task 11: Dashboard Screen (full rebuild)

**Files:**
- Modify: `lib/features/dashboard/screens/dashboard_screen.dart`
- Create: `test/features/dashboard/screens/dashboard_screen_test.dart`

**Step 1: Write the failing test**

```dart
// test/features/dashboard/screens/dashboard_screen_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nesst/features/auth/models/app_user.dart';
import 'package:nesst/features/auth/providers/auth_provider.dart';
import 'package:nesst/features/dashboard/screens/dashboard_screen.dart';
import 'package:nesst/features/faith/models/saint.dart';
import 'package:nesst/features/faith/providers/faith_providers.dart';
import 'package:nesst/features/tasks/models/task_summary.dart';
import 'package:nesst/features/tasks/providers/task_providers.dart';

import '../../../helpers/pump_app.dart';

final _testUser = AppUser(
  id: 'user-1',
  email: 'test@test.com',
  name: 'Drago',
  gender: 'M',
  coupleId: 'couple-1',
);

final _testSaint = Saint(
  id: 'saint-1',
  name: 'Sveti Kazimir',
  feastMonth: DateTime.now().month,
  feastDay: DateTime.now().day,
  biography: 'Bio text',
  patronage: 'Zaštitnik mladih',
  prayer: 'Prayer text',
);

final _testTasks = [
  TaskSummary(id: '1', title: 'Kupiti kruh', priority: 'high', createdBy: 'user-1'),
  TaskSummary(id: '2', title: 'Oprati suđe', priority: 'medium', createdBy: 'user-1'),
];

List<Override> get _overrides => [
  currentUserProvider.overrideWith((ref) async => _testUser),
  saintOfTheDayProvider.overrideWith((ref) async => _testSaint),
  hasPrayedTodayProvider.overrideWith((ref) => Stream.value(false)),
  prayerStreakProvider.overrideWith((ref) async => 5),
  couplePrayerDaysProvider.overrideWith((ref) async => 3),
  myTasksTodayProvider.overrideWith((ref) => Stream.value(_testTasks)),
  partnerTasksTodayProvider.overrideWith((ref) => Stream.value(<TaskSummary>[])),
  completedTodayCountProvider.overrideWith((ref) async => 2),
];

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('DashboardScreen', () {
    testWidgets('shows greeting', (tester) async {
      await tester.pumpApp(
        const DashboardScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      // Should show one of: Dobro jutro, Dobar dan, Dobra večer
      expect(
        find.textContaining(RegExp(r'Dobr(o jutro|ar dan|a večer)')),
        findsOneWidget,
      );
    });

    testWidgets('shows saint card with saint name', (tester) async {
      await tester.pumpApp(
        const DashboardScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      expect(find.text('Sveti Kazimir'), findsOneWidget);
      expect(find.text('SVETAC DANA'), findsOneWidget);
    });

    testWidgets('shows my tasks', (tester) async {
      await tester.pumpApp(
        const DashboardScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      expect(find.text('Moji zadaci'), findsOneWidget);
      expect(find.text('Kupiti kruh'), findsOneWidget);
      expect(find.text('Oprati suđe'), findsOneWidget);
    });

    testWidgets('shows stats row', (tester) async {
      await tester.pumpApp(
        const DashboardScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      expect(find.text('Gotovo danas'), findsOneWidget);
      expect(find.text('Molitveni niz'), findsOneWidget);
      expect(find.text('Ovaj tjedan'), findsOneWidget);
    });

    testWidgets('shows couple pulse badge', (tester) async {
      await tester.pumpApp(
        const DashboardScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      expect(find.text('3'), findsWidgets); // pulse badge + stats row
    });
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/features/dashboard/screens/dashboard_screen_test.dart`
Expected: FAIL — widgets not rendered (placeholder screen).

**Step 3: Rewrite DashboardScreen**

```dart
// lib/features/dashboard/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../auth/providers/auth_provider.dart';
import '../../faith/providers/faith_providers.dart';
import '../../faith/widgets/saint_card.dart';
import '../../tasks/providers/task_providers.dart';
import '../../tasks/widgets/task_row.dart';
import '../widgets/couple_pulse_badge.dart';
import '../widgets/stats_row.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, d. MMMM', 'hr').format(now);

    final user = ref.watch(currentUserProvider).valueOrNull;
    final saint = ref.watch(saintOfTheDayProvider).valueOrNull;
    final hasPrayed = ref.watch(hasPrayedTodayProvider).valueOrNull ?? false;
    final streak = ref.watch(prayerStreakProvider).valueOrNull ?? 0;
    final coupleWeekDays = ref.watch(couplePrayerDaysProvider).valueOrNull ?? 0;
    final myTasks = ref.watch(myTasksTodayProvider).valueOrNull ?? [];
    final partnerTasks = ref.watch(partnerTasksTodayProvider).valueOrNull ?? [];
    final completedToday = ref.watch(completedTodayCountProvider).valueOrNull ?? 0;

    final userName = user?.name;
    final isMale = user?.isMale ?? true;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
        children: [
          const SizedBox(height: AppSpacing.md),
          // Header row: greeting + pulse badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName != null
                          ? '${S.greeting()}, $userName'
                          : S.greeting(),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brand,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateStr,
                      style: const TextStyle(
                          fontSize: 14, color: AppColors.gray),
                    ),
                  ],
                ),
              ),
              CouplePulseBadge(score: coupleWeekDays),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Saint of the Day card
          if (saint != null)
            SaintCard(
              saint: saint,
              hasPrayed: hasPrayed,
              isMale: isMale,
              onTap: () => context.go('/home/saint'),
              onPray: ref.read(prayForSaintProvider),
            ),

          const SizedBox(height: AppSpacing.lg),

          // My tasks
          if (myTasks.isNotEmpty) ...[
            Text(
              S.myTasks,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.brand,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Column(
                children: myTasks.map((t) => TaskRow(task: t)).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
          ],

          // Partner tasks
          if (partnerTasks.isNotEmpty) ...[
            Text(
              S.partnerTasks(!(user?.isMale ?? true)),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.brand,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Opacity(
              opacity: 0.7,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Column(
                  children:
                      partnerTasks.map((t) => TaskRow(task: t)).toList(),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
          ],

          // Stats row
          StatsRow(
            completedToday: completedToday,
            prayerStreak: streak,
            coupleWeekDays: coupleWeekDays,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/features/dashboard/screens/dashboard_screen_test.dart`
Expected: All 5 tests PASS.

**Step 5: Commit**

```bash
git add lib/features/dashboard/screens/dashboard_screen.dart test/features/dashboard/screens/dashboard_screen_test.dart
git commit -m "feat: rebuild Dashboard with saint card, tasks, stats"
```

---

### Task 12: Saint Detail Screen

**Files:**
- Modify: `lib/features/faith/screens/saint_detail_screen.dart`
- Create: `test/features/faith/screens/saint_detail_screen_test.dart`

**Step 1: Write the failing test**

```dart
// test/features/faith/screens/saint_detail_screen_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nesst/features/auth/models/app_user.dart';
import 'package:nesst/features/auth/providers/auth_provider.dart';
import 'package:nesst/features/faith/models/saint.dart';
import 'package:nesst/features/faith/providers/faith_providers.dart';
import 'package:nesst/features/faith/screens/saint_detail_screen.dart';

import '../../../helpers/pump_app.dart';

final _testUser = AppUser(
  id: 'user-1',
  email: 'test@test.com',
  name: 'Drago',
  gender: 'M',
  coupleId: 'couple-1',
);

final _testSaint = Saint(
  id: 'saint-1',
  name: 'Sveti Kazimir',
  feastMonth: 3,
  feastDay: 4,
  biography: 'Sveti Kazimir bio je kraljevski princ Poljske i Litve.',
  patronage: 'Zaštitnik mladih i Litve',
  prayer: 'Sveti Kazimire, mladiću čista srca, pomozi nam.',
);

List<Override> get _overrides => [
  currentUserProvider.overrideWith((ref) async => _testUser),
  saintOfTheDayProvider.overrideWith((ref) async => _testSaint),
  hasPrayedTodayProvider.overrideWith((ref) => Stream.value(false)),
  prayerStreakProvider.overrideWith((ref) async => 5),
];

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('SaintDetailScreen', () {
    testWidgets('shows saint name', (tester) async {
      await tester.pumpApp(
        const SaintDetailScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      expect(find.text('Sveti Kazimir'), findsOneWidget);
    });

    testWidgets('shows BLAGDAN label', (tester) async {
      await tester.pumpApp(
        const SaintDetailScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      expect(find.text('BLAGDAN'), findsOneWidget);
    });

    testWidgets('shows patronage', (tester) async {
      await tester.pumpApp(
        const SaintDetailScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      expect(find.text('Zaštitnik mladih i Litve'), findsOneWidget);
    });

    testWidgets('shows biography', (tester) async {
      await tester.pumpApp(
        const SaintDetailScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('kraljevski princ'),
        findsOneWidget,
      );
    });

    testWidgets('shows MOLITVA label', (tester) async {
      await tester.pumpApp(
        const SaintDetailScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      expect(find.text('MOLITVA'), findsOneWidget);
    });

    testWidgets('shows prayer text', (tester) async {
      await tester.pumpApp(
        const SaintDetailScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('čista srca'), findsOneWidget);
    });

    testWidgets('shows pray button', (tester) async {
      await tester.pumpApp(
        const SaintDetailScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      expect(find.text('Molio sam danas'), findsOneWidget);
    });

    testWidgets('has cream background', (tester) async {
      await tester.pumpApp(
        const SaintDetailScreen(),
        overrides: _overrides,
      );
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, const Color(0xFFFDF6EF));
    });
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/features/faith/screens/saint_detail_screen_test.dart`
Expected: FAIL — placeholder screen doesn't have the content.

**Step 3: Rewrite SaintDetailScreen**

```dart
// lib/features/faith/screens/saint_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../../core/theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/faith_providers.dart';
import '../widgets/pray_button.dart';

class SaintDetailScreen extends ConsumerWidget {
  const SaintDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saint = ref.watch(saintOfTheDayProvider).valueOrNull;
    final hasPrayed = ref.watch(hasPrayedTodayProvider).valueOrNull ?? false;
    final user = ref.watch(currentUserProvider).valueOrNull;
    final isMale = user?.isMale ?? true;

    if (saint == null) {
      return const Scaffold(
        backgroundColor: AppColors.faithBg,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.faithBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
                    color: AppColors.brand,
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ),
            // Scrollable content
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                children: [
                  const SizedBox(height: AppSpacing.base),
                  // Prayer circle
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.faithGold.withValues(alpha: 0.15),
                            AppColors.faithGold.withValues(alpha: 0.08),
                          ],
                        ),
                      ),
                      child: const Center(
                        child: Text('🙏', style: TextStyle(fontSize: 36)),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // BLAGDAN label + date
                  Center(
                    child: Text(
                      'BLAGDAN',
                      style: AppTheme.faithLabel,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      saint.feastDateFormatted,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.gray,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  // Saint name
                  Center(
                    child: Text(
                      saint.name,
                      style: AppTheme.faithHeading,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (saint.patronage != null) ...[
                    const SizedBox(height: 4),
                    Center(
                      child: Text(
                        saint.patronage!,
                        style: AppTheme.faithPatronage,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  // Biography
                  Text(
                    saint.biography,
                    style: AppTheme.faithBody,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // Gold divider
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.faithGold.withValues(alpha: 0.5),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // MOLITVA label
                  Center(
                    child: Text(
                      'MOLITVA',
                      style: AppTheme.faithLabel,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  // Prayer text
                  Text(
                    saint.prayer,
                    style: AppTheme.faithPrayer,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  // Pray button
                  PrayButton(
                    hasPrayed: hasPrayed,
                    isMale: isMale,
                    onPray: ref.read(prayForSaintProvider),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/features/faith/screens/saint_detail_screen_test.dart`
Expected: All 8 tests PASS.

**Step 5: Commit**

```bash
git add lib/features/faith/screens/saint_detail_screen.dart test/features/faith/screens/saint_detail_screen_test.dart
git commit -m "feat: build Saint Detail screen with warm reading layout"
```

---

## Wave 5: Final Verification

### Task 13: Run All Tests + Analyze

**Step 1: Run flutter analyze**

Run: `flutter analyze`
Expected: No issues found.

**Step 2: Run all tests**

Run: `flutter test`
Expected: All tests pass (31 existing + ~37 new = ~68 total).

**Step 3: Fix any issues**

If any tests fail or analyze shows issues, fix them before committing.

**Step 4: Final commit if any fixes were needed**

```bash
git add -A
git commit -m "fix: resolve any remaining test or analyze issues"
```

---

## Agent Team Parallelization Guide

**Wave 1 (fully parallel, zero deps):**
- Agent `supabase-backend`: Task 1 (seed saints)
- Agent `flutter-state`: Task 2 (Saint model) + Task 3 (TaskSummary model)

**Wave 2 (depends on Wave 1 models):**
- Agent `flutter-state`: Task 4 (faith providers) + Task 5 (task providers)
- Agent `flutter-ui`: Task 6 (router update)

**Wave 3 (depends on Wave 2 providers + models):**
- Agent `flutter-ui`: Task 7 (PrayButton) + Task 8 (SaintCard) + Task 9 (TaskRow) + Task 10 (CouplePulseBadge + StatsRow)

**Wave 4 (depends on Wave 3 widgets):**
- Agent `flutter-ui`: Task 11 (Dashboard) + Task 12 (Saint Detail)

**Wave 5 (depends on all):**
- Agent `qa-review`: Task 13 (full test suite + analyze)

**Total new files:** ~14 source files + ~8 test files
**Total new tests:** ~37 tests
**Total commits:** ~13
