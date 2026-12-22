import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/onboarding/onboarding_provider.dart';
import '../../../../core/utils/haptics.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
}

const List<_OnboardingSlide> _slides = [
  _OnboardingSlide(
    icon: Icons.cleaning_services_rounded,
    title: 'Bersih-bersih Tanpa Ribet',
    subtitle: 'Pesan jasa bersih-bersih profesional dalam hitungan menit.',
    accent: Color(0xFF2D9CDB),
  ),
  _OnboardingSlide(
    icon: Icons.tune_rounded,
    title: 'Pilih Layanan Sesuai Kebutuhan',
    subtitle:
        'Dari General Cleaning hingga Deep Cleaning, semua bisa disesuaikan.',
    accent: Color(0xFF6FCF97),
  ),
  _OnboardingSlide(
    icon: Icons.local_shipping_rounded,
    title: 'Pantau Petugas Secara Langsung',
    subtitle: 'Lacak pesanan dan bayar dengan aman lewat aplikasi.',
    accent: Color(0xFFF2994A),
  ),
];

/// Layar perkenalan aplikasi (3 slide) yang hanya tampil sekali.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _index == _slides.length - 1;

  Future<void> _finish() async {
    await ref.read(onboardingSeenProvider.notifier).complete();
  }

  void _next() {
    Haptics.medium();
    if (_isLast) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 88,
              child: Stack(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Image.asset(
                        'assets/icons/app_logo_trim.png',
                        height: 68,
                        semanticLabel: 'Logo Bersihin',
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 12,
                    child: Visibility(
                      visible: !_isLast,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: TextButton(
                        onPressed: _isLast
                            ? null
                            : () {
                                Haptics.light();
                                _finish();
                              },
                        child: const Text('Lewati'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (value) => setState(() => _index = value),
                itemBuilder: (context, i) {
                  final slide = _slides[i];
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 148,
                                height: 148,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      slide.accent.withValues(alpha: 0.25),
                                      slide.accent.withValues(alpha: 0.08),
                                    ],
                                  ),
                                ),
                                child: Icon(
                                  slide.icon,
                                  size: 68,
                                  color: slide.accent,
                                ),
                              ),
                              const SizedBox(height: 36),
                              Text(
                                slide.title,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                slide.subtitle,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) {
                      final active = i == _index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? primary
                              : primary.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _next,
                      child: Text(_isLast ? 'Mulai Sekarang' : 'Lanjut'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
