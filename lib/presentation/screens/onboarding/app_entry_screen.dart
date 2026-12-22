import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/onboarding/onboarding_provider.dart';
import '../home/home_screen.dart';
import 'onboarding_screen.dart';

/// Gerbang route `/`: tampilkan onboarding bila pengguna belum pernah
/// melihatnya, selain itu langsung ke [HomeScreen].
class AppEntryScreen extends ConsumerWidget {
  const AppEntryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seen = ref.watch(onboardingSeenProvider);

    return seen.when(
      data: (hasSeen) => hasSeen ? const HomeScreen() : const OnboardingScreen(),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => const OnboardingScreen(),
    );
  }
}
