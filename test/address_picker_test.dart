import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:bersihin/core/config/maps_config.dart';
import 'package:bersihin/core/theme/app_theme.dart';
import 'package:bersihin/presentation/screens/address/address_picker_screen.dart';

/// Regression test untuk layar `/address-picker`.
///
/// Dua masalah yang pernah ditemukan lewat pengujian langsung:
///
/// 1. `GoogleMap` dibuat tanpa kunci API. SDK Maps melempar
///    `IllegalStateException` di thread native sehingga proses aplikasi
///    langsung dibunuh (tidak bisa ditangkap Dart). Karena itu widget peta
///    hanya boleh dibuat bila kunci tersedia.
/// 2. Daftar suggestion memakai `ListTile` di dalam `Container` berwarna.
///    Flutter melempar assertion "ListTile background color or ink splashes
///    may be invisible" karena `ListTile` melukis pada ancestor `Material`.
class _FakeGeocoding extends GeocodingPlatform {
  @override
  Future<void> setLocaleIdentifier(String localeIdentifier) async {}

  @override
  Future<bool> isPresent() async => true;

  @override
  Future<List<Location>> locationFromAddress(String address) async {
    return <Location>[
      Location(latitude: -6.2, longitude: 106.8, timestamp: _epoch),
    ];
  }

  @override
  Future<List<Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    return <Placemark>[
      const Placemark(
        thoroughfare: 'Jalan testing',
        locality: 'Jakarta',
        administrativeArea: 'DKI Jakarta',
        country: 'Indonesia',
      ),
    ];
  }
}

final DateTime _epoch = DateTime.utc(2026);

void main() {
  Widget buildScreen() {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const AddressPickerScreen(),
      ),
    );
  }

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GeocodingPlatform.instance = _FakeGeocoding();
  });

  testWidgets('tanpa kunci Maps, widget GoogleMap tidak pernah dibuat', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    expect(find.byType(AddressPickerScreen), findsOneWidget);
    expect(find.byType(GoogleMap), findsNothing);
    expect(find.text('Pilih lokasi untuk melihat peta'), findsOneWidget);
  });

  testWidgets('daftar suggestion dirender tanpa assertion ListTile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Jakarta');
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ListTile), findsWidgets);
    expect(find.text('Jalan testing'), findsOneWidget);
  });

  test('MapsConfig tanpa kunci dianggap belum dikonfigurasi', () {
    // Di suite test tidak ada --dart-define=MAPS_API_KEY, jadi kunci kosong.
    expect(MapsConfig.apiKey.trim(), isEmpty);
    expect(MapsConfig.isConfigured, isFalse);
  });
}
