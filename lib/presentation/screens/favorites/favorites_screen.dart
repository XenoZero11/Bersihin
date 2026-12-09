import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../widgets/empty_state.dart';

/// Daftar layanan favorit.
///
/// Fitur favorit belum punya backend, jadi layar ini sengaja berupa
/// placeholder yang tetap konsisten dengan tema: pengguna diarahkan ke
/// katalog layanan untuk mulai menandai favorit.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundOf(context),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
          tooltip: 'Kembali',
        ),
        title: Text(
          'Favorit',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                EmptyState(
                  icon: Icons.favorite_border,
                  title: 'Belum ada favorit',
                  message:
                      'Tandai layanan yang sering kamu pakai dengan ikon hati '
                      'agar bisa dipesan ulang lebih cepat.',
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => context.push('/services'),
                    icon: const Icon(Icons.cleaning_services_outlined),
                    label: const Text('Lihat layanan'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
