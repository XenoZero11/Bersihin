import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Flag penyimpanan apakah pengguna sudah melihat layar onboarding.
const String kHasSeenOnboardingKey = 'has_seen_onboarding';

/// Menyimpan status onboarding sebagai [AsyncValue] agar gate route `/`
/// bisa menunggu pembacaan SharedPreferences sebelum memilih layar.
class OnboardingNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(kHasSeenOnboardingKey) ?? false;
    } catch (_) {
      // Jika penyimpanan gagal dibaca, anggap belum pernah melihat onboarding
      // supaya pengguna baru tetap mendapat perkenalan aplikasi.
      return false;
    }
  }

  /// Menandai onboarding sudah dilihat dan menyimpannya.
  Future<void> complete() async {
    state = const AsyncValue.data(true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kHasSeenOnboardingKey, true);
    } catch (_) {
      // Abaikan kegagalan penyimpanan; aplikasi tetap lanjut ke Home.
    }
  }
}

final onboardingSeenProvider =
    AsyncNotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);
