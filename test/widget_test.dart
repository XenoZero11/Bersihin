import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bersihin/core/theme/app_theme.dart';
import 'package:bersihin/presentation/widgets/app_bottom_nav_bar.dart';

/// The nav bar is shared by every screen now, so it is tested in isolation:
/// the full app boots network images (`NetworkImage` avatars) which cannot be
/// resolved in an offline widget test, and none of that affects the bar.
Widget _harness({required int currentIndex}) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        bottomNavigationBar: AppBottomNavBar(currentIndex: currentIndex),
      ),
    ),
  );
}

void main() {
  testWidgets('renders exactly the four design tabs', (tester) async {
    await tester.pumpWidget(_harness(currentIndex: 0));

    final navBar = tester.widget<BottomNavigationBar>(
      find.byType(BottomNavigationBar),
    );

    expect(navBar.items.map((item) => item.label), <String>[
      'Home',
      'Bookings',
      'Chat',
      'Profile',
    ]);
    expect(navBar.currentIndex, 0);
    expect(find.text('Bookings'), findsOneWidget);
  });

  testWidgets('Bookings is tab index 1 and can be selected', (tester) async {
    await tester.pumpWidget(_harness(currentIndex: 1));

    final navBar = tester.widget<BottomNavigationBar>(
      find.byType(BottomNavigationBar),
    );

    expect(navBar.items[1].label, 'Bookings');
    expect(navBar.currentIndex, 1);
  });
}
