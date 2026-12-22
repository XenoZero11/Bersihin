import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Memastikan aset logo yang diberikan user benar-benar terpasang:
/// logo lengkap untuk onboarding, mark untuk header/launcher, dan logo
/// splash native Android di semua densitas.
void main() {
  test('aset logo dan splash screen Android tersedia', () {
    for (final path in const [
      'assets/icons/app_logo.png',
      'assets/icons/app_logo_mark.png',
      'assets/icons/app_logo_trim.png',
      'android/app/src/main/res/drawable-mdpi/splash_logo.png',
      'android/app/src/main/res/drawable-hdpi/splash_logo.png',
      'android/app/src/main/res/drawable-xhdpi/splash_logo.png',
      'android/app/src/main/res/drawable-xxhdpi/splash_logo.png',
      'android/app/src/main/res/drawable-xxxhdpi/splash_logo.png',
    ]) {
      expect(File(path).existsSync(), isTrue, reason: '$path harus ada');
    }

    for (final path in const [
      'android/app/src/main/res/drawable/launch_background.xml',
      'android/app/src/main/res/drawable-v21/launch_background.xml',
    ]) {
      final content = File(path).readAsStringSync();
      expect(content, contains('@drawable/splash_logo'), reason: path);
    }
  });
}
