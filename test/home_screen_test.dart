import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bersihin/core/theme/app_theme.dart';
import 'package:bersihin/domain/models/index.dart';
import 'package:bersihin/domain/providers/booking_provider.dart';
import 'package:bersihin/presentation/screens/home/home_screen.dart';

Widget _harness({ProviderContainer? container}) {
  final app = MaterialApp(
    theme: AppTheme.lightTheme,
    home: const HomeScreen(),
  );
  if (container != null) {
    return UncontrolledProviderScope(container: container, child: app);
  }
  return ProviderScope(child: app);
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Scroll vertikal CustomScrollView (bukan carousel horizontal) sambil
/// memastikan tidak ada exception layout di setiap langkah.
Future<void> _scrollThrough(
  WidgetTester tester,
  List<String> found, {
  int steps = 8,
}) async {
  final vertical = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  for (var i = 0; i < steps; i++) {
    for (final text in const [
      'Promo Aktif',
      'Layanan Populer',
      'Akses Cepat',
      'Pesanan Aktif',
    ]) {
      if (find.text(text).evaluate().isNotEmpty && !found.contains(text)) {
        found.add(text);
      }
    }
    expect(tester.takeException(), isNull);
    await tester.drag(vertical.first, const Offset(0, -300));
    await tester.pump();
  }
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('dashboard home tampil lengkap tanpa error layout',
      (tester) async {
    _setViewport(tester, const Size(412, 915));

    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Promo Aktif'), findsOneWidget);
    expect(find.text('Layanan Populer'), findsOneWidget);
    expect(find.text('Pesan Sekarang'), findsOneWidget);
    expect(find.text('Pesan Baru'), findsOneWidget);

    final found = <String>[];
    await _scrollThrough(tester, found);
    expect(found, containsAll(['Akses Cepat']));
  });

  testWidgets('header home menampilkan logo Bersihin', (tester) async {
    _setViewport(tester, const Size(412, 915));

    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final logo = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == 'assets/icons/app_logo_mark.png',
    );
    expect(logo, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard home tetap rapi di layar sempit 320dp',
      (tester) async {
    _setViewport(tester, const Size(320, 640));

    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final found = <String>[];
    await _scrollThrough(tester, found);
    expect(found, containsAll(['Promo Aktif', 'Layanan Populer', 'Akses Cepat']));
  });

  testWidgets('kartu pesanan aktif tampil tanpa error layout', (tester) async {
    _setViewport(tester, const Size(412, 915));
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(activeBookingProvider.notifier).setBooking(
          Booking(
            id: 'BR-TEST',
            serviceName: 'Deep Cleaning',
            placeType: 'Kos',
            placeSize: '1 room',
            scheduledAt: DateTime(2026, 12, 20, 9),
            totalPrice: 180000,
            status: const BookingStatus.cleanerOnWay(etaMinutes: 18),
            cleaner: const Cleaner(
              id: 'cleaner_1',
              name: 'Nadia A.',
              rating: 4.9,
              jobsCompleted: 428,
              avatarUrl: '',
              isOnline: true,
            ),
            checklist: const [
              ChecklistItem(id: 'c1', name: 'Bedroom', isCompleted: false),
            ],
            addons: const [],
          ),
        );

    await tester.pumpWidget(_harness(container: container));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final found = <String>[];
    await _scrollThrough(tester, found);

    expect(found, contains('Pesanan Aktif'));
    expect(find.text('Lacak'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
