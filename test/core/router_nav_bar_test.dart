import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/core/constants.dart';
import 'package:nesst/core/strings.dart';
import 'package:nesst/core/theme.dart';

/// Tab data: (index, label, icon, useFaithGold)
const _tabs = [
  (S.home, Icons.home_rounded, false),
  (S.tasks, Icons.check_circle_outline_rounded, false),
  (S.faith, Icons.church_rounded, true),
  (S.more, Icons.more_horiz_rounded, false),
];

/// Builds a full nav bar with the given [selectedIndex] highlighted.
Widget _buildNavBar(int selectedIndex) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: AppColors.divider, width: 1),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 56,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (int i = 0; i < _tabs.length; i++)
                  _TestNavTab(
                    icon: _tabs[i].$2,
                    label: _tabs[i].$1,
                    isSelected: i == selectedIndex,
                    useFaithGold: _tabs[i].$3,
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  // ── Group 1: Golden tests ──────────────────────────────────────────────

  group('Nav bar golden tests', () {
    for (int tabIndex = 0; tabIndex < 4; tabIndex++) {
      testWidgets('golden — tab $tabIndex selected', (tester) async {
        tester.view.physicalSize = const Size(390, 100);
        tester.view.devicePixelRatio = 1.0;

        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(_buildNavBar(tabIndex));
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/nav_bar_tab$tabIndex.png'),
        );
      });
    }
  });

  // ── Group 2: Widget tests ─────────────────────────────────────────────

  group('Nav bar widget tests', () {
    testWidgets('faith tab uses gold color when selected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: _TestNavTab(
              icon: Icons.church_rounded,
              label: S.faith,
              isSelected: true,
              useFaithGold: true,
            ),
          ),
        ),
      );

      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.color, equals(AppColors.faithGold));
    });

    testWidgets('non-faith tab uses accent when selected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: _TestNavTab(
              icon: Icons.home_rounded,
              label: S.home,
              isSelected: true,
              useFaithGold: false,
            ),
          ),
        ),
      );

      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.color, equals(AppColors.accent));
    });

    testWidgets('unselected tab is gray at 0.4 opacity', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: _TestNavTab(
              icon: Icons.home_rounded,
              label: S.home,
              isSelected: false,
            ),
          ),
        ),
      );

      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.color, equals(AppColors.gray.withValues(alpha: 0.4)));
    });

    testWidgets('all 4 tab labels from S class', (tester) async {
      await tester.pumpWidget(_buildNavBar(0));
      await tester.pumpAndSettle();

      expect(find.text(S.home), findsOneWidget);
      expect(find.text(S.tasks), findsOneWidget);
      expect(find.text(S.faith), findsOneWidget);
      expect(find.text(S.more), findsOneWidget);
    });
  });
}

// ── Test mirror of the private _NavTab from router.dart ─────────────────

class _TestNavTab extends StatelessWidget {
  const _TestNavTab({
    required this.icon,
    required this.label,
    required this.isSelected,
    this.useFaithGold = false,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final bool useFaithGold;

  @override
  Widget build(BuildContext context) {
    final activeColor =
        useFaithGold && isSelected ? AppColors.faithGold : AppColors.accent;
    final color =
        isSelected ? activeColor : AppColors.gray.withValues(alpha: 0.4);

    return SizedBox(
      width: 64,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
