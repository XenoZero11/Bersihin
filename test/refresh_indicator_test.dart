import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:bersihin/core/theme/app_theme.dart';
import 'package:bersihin/presentation/screens/bookings/bookings_screen.dart';
import 'package:bersihin/presentation/screens/home/home_screen.dart';
import 'package:bersihin/presentation/screens/services/promo_screen.dart';

import 'support/fake_image_http.dart';

/// Tarik layar ke bawah dari posisi paling atas, lalu pastikan indikator
/// refresh muncul dan animasi selesai tanpa error layout.
Future<void> _pullToRefresh(WidgetTester tester) async {
  final vertical = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  expect(vertical, findsWidgets);

  await tester.drag(vertical.first, const Offset(0, 320));
  await tester.pump();
  expect(find.byType(RefreshProgressIndicator), findsWidgets);

  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID', null));

  setUp(() => HttpOverrides.global = FakeImageHttpOverrides());
  tearDown(() => HttpOverrides.global = null);

  testWidgets('Home mendukung tarik-untuk-refresh', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(RefreshIndicator), findsOneWidget);
    await _pullToRefresh(tester);
    expect(find.text('Promo Aktif'), findsOneWidget);
  });

  testWidgets('Bookings mendukung tarik-untuk-refresh', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const BookingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(RefreshIndicator), findsOneWidget);
    await _pullToRefresh(tester);
    expect(find.text('Riwayat'), findsOneWidget);
  });

  testWidgets('Promo mendukung tarik-untuk-refresh', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const PromoScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(RefreshIndicator), findsOneWidget);
    await _pullToRefresh(tester);
    expect(find.text('Pilih Promo'), findsOneWidget);
  });
}
