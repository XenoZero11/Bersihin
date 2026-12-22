import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:bersihin/core/theme/app_theme.dart';
import 'package:bersihin/domain/models/index.dart';
import 'package:bersihin/domain/providers/booking_provider.dart';
import 'package:bersihin/presentation/screens/track/track_screen.dart';

/// Layar track menjalankan timer yang memajukan status pesanan. Tes ini
/// memastikan status benar-benar bergerak dan timer berhenti dengan aman
/// setelah pesanan selesai.
void main() {
  late ProviderContainer container;

  setUpAll(() => initializeDateFormatting('id_ID', null));

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() => container.dispose());

  Booking bookingWith(BookingStatus status) => Booking(
        id: 'BR-TRACK',
        serviceName: 'Deep Cleaning',
        placeType: 'Kos',
        placeSize: '1 room',
        scheduledAt: DateTime(2026, 12, 20, 9),
        totalPrice: 180000,
        status: status,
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
          ChecklistItem(id: 'c2', name: 'Bathroom', isCompleted: false),
        ],
        addons: const [],
      );

  Future<void> pumpTrack(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const TrackScreen(bookingId: 'BR-TRACK'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('status booking maju otomatis setelah 8 detik', (tester) async {
    container
        .read(activeBookingProvider.notifier)
        .setBooking(bookingWith(const BookingStatus.cleanerOnWay(etaMinutes: 18)));

    await pumpTrack(tester);
    expect(find.text('DALAM PERJALANAN'), findsOneWidget);

    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('SEDANG DIKERJAKAN'), findsOneWidget);

    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('SELESAI'), findsOneWidget);
    expect(find.text('Beri penilaian petugas'), findsOneWidget);
  });

  testWidgets('timer berhenti dengan aman saat status sudah selesai',
      (tester) async {
    container
        .read(activeBookingProvider.notifier)
        .setBooking(bookingWith(const BookingStatus.completed()));

    await pumpTrack(tester);
    expect(find.text('SELESAI'), findsOneWidget);

    await tester.pump(const Duration(seconds: 16));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('SELESAI'), findsOneWidget);
  });
}
