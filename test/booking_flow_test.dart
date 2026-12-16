import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:bersihin/core/router/app_router.dart';
import 'package:bersihin/core/theme/app_theme.dart';
import 'package:bersihin/domain/models/index.dart';
import 'package:bersihin/domain/providers/booking_provider.dart';
import 'package:bersihin/presentation/screens/checkout/checkout_screen.dart';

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
}
