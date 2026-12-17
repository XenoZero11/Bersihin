import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:bersihin/core/router/app_router.dart';
import 'package:bersihin/core/theme/app_theme.dart';
import 'package:bersihin/domain/models/index.dart';
import 'package:bersihin/domain/providers/booking_provider.dart';
import 'package:bersihin/presentation/screens/bookings/bookings_screen.dart';
import 'package:bersihin/presentation/screens/checkout/checkout_screen.dart';

import 'support/fake_image_http.dart';

/// Langkah pemesanan yang bisa dipilih pengguna lewat UI:
/// Home -> /choose-place -> /services -> /customize -> /addons -> /schedule
/// -> /checkout (metode bayar dipilih DI SINI) -> /payment.
void main() {
  late ProviderContainer container;

  // ScheduleScreen memakai DateFormat dengan locale 'id_ID', sama seperti
  // inisialisasi di main.dart.
  setUpAll(() => initializeDateFormatting('id_ID', null));

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() => container.dispose());

  BookingFlowNotifier notifier() =>
      container.read(bookingFlowProvider.notifier);

  BookingFlowState state() => container.read(bookingFlowProvider);

  /// Semua langkah sebelum checkout, tanpa memilih metode pembayaran.
  void fillStepsBeforeCheckout() {
    final n = notifier();
    n.selectPlaceType(kPlaceTypes.first);
    n.selectService(kServices.first);
    n.selectDate(DateTime(2026, 12, 20));
    n.selectTimeSlot(
      TimeSlot(
        id: 'slot-1',
        dateTime: DateTime(2026, 12, 20, 9),
        isAvailable: true,
      ),
    );
  }

  group('BookingFlowNotifier gerbang checkout', () {
    test('langkah sebelum checkout saja sudah cukup untuk membuka checkout',
        () {
      fillStepsBeforeCheckout();

      final flow = state();
      expect(flow.selectedPlaceType, isNotNull);
      expect(flow.selectedPlaceSize, isNotNull);
      expect(flow.selectedService, isNotNull);
      expect(flow.selectedDate, isNotNull);
      expect(flow.selectedTimeSlot, isNotNull);

      // Metode pembayaran baru dipilih di layar /checkout, jadi tidak boleh
      // ikut menentukan apakah /checkout boleh dibuka.
      expect(flow.selectedPaymentMethod, isNull);
      expect(notifier().canOpenCheckout, isTrue);
      expect(notifier().isReadyToPay, isFalse);
    });

    test('checkout belum siap dibayar sebelum metode pembayaran dipilih', () {
      fillStepsBeforeCheckout();

      expect(notifier().isReadyToPay, isFalse);

      notifier().selectPaymentMethod(kPaymentMethods.first);

      expect(notifier().isReadyToPay, isTrue);
    });

    test('tanpa langkah sebelumnya checkout tetap tertutup', () {
      expect(notifier().canOpenCheckout, isFalse);
    });

    test('harga dan total tetap konsisten setelah langkah dilengkapi', () {
      final service = kServices.first;

      notifier().selectPlaceType(kPlaceTypes.first);
      notifier().selectService(service);

      expect(notifier().basePrice, service.basePrice);
      expect(notifier().totalPrice, service.basePrice);
    });
  });

  group('Booking aktif', () {
    Booking bookingFromFlow() => Booking(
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
        );

    test('confirmBooking() membuat booking dari state alur', () {
      fillStepsBeforeCheckout();
      final total = notifier().totalPrice;

      notifier().confirmBooking();

      final booking = container.read(activeBookingProvider);
      expect(booking, isNotNull);
      expect(booking!.serviceName, kServices.first.name);
      expect(booking.placeType, kPlaceTypes.first.displayName);
      expect(booking.totalPrice, total);
      expect(booking.status, isA<BookingCleanerOnWay>());
      expect(booking.id, startsWith('BR-'));
    });

    test('confirmBooking() idempoten saat dipanggil dua kali', () {
      fillStepsBeforeCheckout();

      notifier().confirmBooking();
      final first = container.read(activeBookingProvider);
      notifier().confirmBooking();

      expect(container.read(activeBookingProvider)!.id, first!.id);
    });

    test('advanceStatus() berjalan dari menuju ke selesai', () {
      container.read(activeBookingProvider.notifier).setBooking(bookingFromFlow());

      final notif = container.read(activeBookingProvider.notifier);

      notif.advanceStatus();
      expect(container.read(activeBookingProvider)!.status, isA<BookingInProgress>());

      notif.advanceStatus();
      expect(container.read(activeBookingProvider)!.status, isA<BookingCompleted>());

      // Status selesai tidak boleh berubah lagi.
      notif.advanceStatus();
      expect(container.read(activeBookingProvider)!.status, isA<BookingCompleted>());
    });

    test('booking aktif bertahan setelah tidak ada layar yang mendengarkannya', () async {
      container.read(activeBookingProvider.notifier).setBooking(bookingFromFlow());

      // Biarkan event loop berjalan agar auto-dispose (bila ada) sempat jalan.
      await Future<void>.delayed(Duration.zero);

      expect(container.read(activeBookingProvider), isNotNull,
          reason: 'booking aktif harus bertahan lintas navigasi');
    });
  });

  group('CheckoutScreen', () {
    Future<void> pumpCheckout(WidgetTester tester) async {
      // Viewport lebar: font bawaan flutter_test (Ahem) jauh lebih lebar dari
      // Inter, sehingga ukuran ponsel asli memicu overflow palsu.
      tester.view.physicalSize = const Size(1600, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const CheckoutScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('menampilkan metode pembayaran walau belum ada yang dipilih',
        (tester) async {
      fillStepsBeforeCheckout();

      await pumpCheckout(tester);

      expect(find.text('Please complete all previous steps'), findsNothing);
      expect(find.text('Payment method'), findsOneWidget);
      for (final method in kPaymentMethods) {
        expect(find.text(method.name), findsOneWidget);
      }
    });

    testWidgets('checkout tetap terkunci bila langkah sebelumnya bolong',
        (tester) async {
      await pumpCheckout(tester);

      expect(find.text('Please complete all previous steps'), findsOneWidget);
      expect(find.text('Payment method'), findsNothing);
    });

    testWidgets('tombol lanjut ke pembayaran menunggu metode dipilih',
        (tester) async {
      fillStepsBeforeCheckout();

      await pumpCheckout(tester);

      var button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton).first,
      );
      expect(button.onPressed, isNull);

      await tester.tap(find.text(kPaymentMethods.first.name).first);
      await tester.pumpAndSettle();

      button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton).first,
      );
      expect(button.onPressed, isNotNull);
      expect(state().selectedPaymentMethod, isNotNull);
    });
  });

  group('Alur nyata lewat router aplikasi', () {
    /// Memakai [appRouterProvider] asli: membuktikan rute /checkout dan
    /// /payment benar-benar bisa dicapai tanpa login.
    testWidgets('checkout -> pilih metode -> halaman pembayaran', (tester) async {
      tester.view.physicalSize = const Size(1600, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      fillStepsBeforeCheckout();

      final router = container.read(appRouterProvider);
      // Langsung ke /checkout agar Home (yang memuat gambar jaringan) tidak
      // ikut dibangun di dalam tes offline.
      router.go('/checkout');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Payment method'), findsOneWidget);

      await tester.tap(find.text(kPaymentMethods.first.name).first);
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Lanjut ke pembayaran'));
      await tester.pumpAndSettle();

      expect(find.text('Pembayaran'), findsOneWidget);
      expect(find.text('Pilih metode pembayaran'), findsOneWidget);
    });

    testWidgets('rantai layanan -> addons -> jadwal -> checkout tanpa login',
        (tester) async {
      tester.view.physicalSize = const Size(1600, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      fillStepsBeforeCheckout();

      final router = container.read(appRouterProvider);
      router.go('/services');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // /services -> /customize
      await tester.tap(find.text(kServices.first.name).first);
      await tester.pumpAndSettle();

      // /customize -> /addons
      await tester.tap(find.widgetWithText(ElevatedButton, 'Continue').last);
      await tester.pumpAndSettle();

      // /addons -> /schedule
      await tester.tap(find.widgetWithText(ElevatedButton, 'Continue').last);
      await tester.pumpAndSettle();

      // /schedule -> /checkout (tanggal & slot sudah terisi)
      await tester.tap(find.widgetWithText(ElevatedButton, 'Continue').last);
      await tester.pumpAndSettle();

      // Checkout terbuka dan metode bayar bisa dipilih.
      expect(find.text('Please complete all previous steps'), findsNothing);
      expect(find.text('Payment method'), findsOneWidget);
      expect(container.read(bookingFlowProvider).selectedService,
          isNotNull);
    });

    /// Regression test: pilihan di langkah awal alur harus bertahan sampai
    /// langkah berikutnya.
    ///
    /// Renderer Riverpod 4 membuat provider `@riverpod` **auto-dispose**
    /// secara default. `/choose-place` adalah satu-satunya layar yang
    /// mendengarkan `bookingFlowProvider`; begitu pindah ke
    /// `/address-picker` (layar yang tidak mendengarkan provider alur),
    /// provider dibuang dan
    /// state alur (tipe tempat, ukuran, layanan) ikut hilang. Akibatnya
    /// `/customize` menampilkan pesan "Please select place and service
    /// first" padahal pengguna sudah memilih tempat dan layanan.
    testWidgets('pilihan tempat & layanan bertahan dari /choose-place ke /customize',
        (tester) async {
      tester.view.physicalSize = const Size(1600, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final router = container.read(appRouterProvider);
      router.go('/choose-place');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Pilih tipe tempat (ukuran otomatis terisi).
      await tester.tap(find.text(kPlaceTypes.first.displayName).first);
      await tester.pumpAndSettle();
      expect(container.read(bookingFlowProvider).selectedPlaceType, isNotNull);

      // 2. Langkah "/address-picker" tidak mendengarkan provider alur.
      router.go('/address-picker?pick=1');
      await tester.pumpAndSettle();

      // 3. Lanjut ke daftar layanan (route /services tetap milik alur booking).
      router.go('/services');
      await tester.pumpAndSettle();

      expect(
        container.read(bookingFlowProvider).selectedPlaceType,
        isNotNull,
        reason: 'pilihan tempat harus tetap ada setelah pindah layar',
      );

      // 4. Pilih layanan -> /customize harus bisa dirender normal.
      await tester.tap(find.text(kServices.first.name).first);
      await tester.pumpAndSettle();

      expect(find.text('Please select place and service first'), findsNothing);
      expect(container.read(bookingFlowProvider).selectedService, isNotNull);
      expect(find.text(kServices.first.name), findsWidgets);

      // 5. /customize -> /addons tetap berjalan normal.
      await tester.tap(find.widgetWithText(ElevatedButton, 'Continue').first);
      await tester.pumpAndSettle();

      expect(find.text('Add extra services'), findsOneWidget);
    });

    testWidgets('tombol lanjut di choose-place menunggu tipe & ukuran tempat',
        (tester) async {
      tester.view.physicalSize = const Size(1600, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final router = container.read(appRouterProvider);
      router.go('/choose-place');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      var button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Lanjut Pilih Alamat'),
      );
      expect(button.onPressed, isNull, reason: 'tipe tempat belum dipilih');

      // Pilih tipe tempat; ukurannya otomatis terisi opsi pertama sehingga
      // tombol lanjut langsung aktif.
      await tester.tap(find.text(kPlaceTypes.first.displayName).first);
      await tester.pumpAndSettle();

      expect(container.read(bookingFlowProvider).selectedPlaceSize, isNotNull);

      button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Lanjut Pilih Alamat'),
      );
      expect(button.onPressed, isNotNull);
    });
  });

  group('BookingsScreen', () {
    // Riwayat memakai data mock dengan avatar `https://i.pravatar.cc/...`;
    // tanpa override ini `NetworkImage` melempar `NetworkImageLoadException`
    // karena tes berjalan tanpa jaringan.
    setUp(() => HttpOverrides.global = FakeImageHttpOverrides());
    tearDown(() => HttpOverrides.global = null);

    Booking bookingWith(BookingStatus status) => Booking(
          id: 'BR-BOOKINGS',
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
          ],
          addons: const [],
        );

    Future<void> pumpBookings(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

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
    }

    testWidgets('booking selesai pindah dari Berlangsung ke Riwayat',
        (tester) async {
      container
          .read(activeBookingProvider.notifier)
          .setBooking(bookingWith(const BookingStatus.completed()));

      await pumpBookings(tester);

      expect(find.text('Berlangsung'), findsNothing);
      expect(find.text('Riwayat'), findsOneWidget);
      expect(find.text('COMPLETED'), findsWidgets);
    });

    testWidgets('booking berjalan tetap tampil di section Berlangsung',
        (tester) async {
      container
          .read(activeBookingProvider.notifier)
          .setBooking(bookingWith(const BookingStatus.cleanerOnWay(etaMinutes: 18)));

      await pumpBookings(tester);

      expect(find.text('Berlangsung'), findsOneWidget);
      expect(find.text('ON THE WAY'), findsOneWidget);
    });
  });
}
