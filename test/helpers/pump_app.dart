import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nesst/core/theme.dart';

/// Pumps [child] inside a MaterialApp with Nesst theme and optional provider overrides.
/// Sets a fixed 390x844 surface (iPhone 14 logical size) for golden consistency.
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget child, {
    List<Override> overrides = const [],
    Size surfaceSize = const Size(390, 844),
  }) async {
    await binding.setSurfaceSize(surfaceSize);
    addTearDown(() => binding.setSurfaceSize(null));

    await pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: child,
        ),
      ),
    );
  }
}
