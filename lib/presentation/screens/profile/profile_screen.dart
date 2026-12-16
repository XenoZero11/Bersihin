import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/auth/auth_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../../../domain/providers/user_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final isLoggedIn = user.id.isNotEmpty;

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundOf(context),
        title: Text('Profil', style: theme.textTheme.titleLarge),
        actions: [
          if (isLoggedIn)
            IconButton(
              icon: const Icon(Icons.settings_outlined, size: 24),
              onPressed: () => context.push('/settings/personal-info'),
              tooltip: 'Pengaturan',
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.dividerOf(context)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppTheme.dividerOf(context),
                  backgroundImage: user.avatarUrl.isEmpty
                      ? null
                      : NetworkImage(user.avatarUrl),
                  child: user.avatarUrl.isEmpty
                      ? Icon(
                          Icons.person,
                          size: 36,
                          color: AppTheme.textSecondaryOf(context),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name.isEmpty ? 'Tamu' : user.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email.isEmpty ? 'Belum masuk' : user.email,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondaryOf(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textSecondaryOf(context)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              user.address.isEmpty
                                  ? 'Alamat belum diatur'
                                  : user.address,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppTheme.textSecondaryOf(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isLoggedIn)
                  Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            user.rating.toStringAsFixed(1),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${user.totalBookings} Pesanan',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondaryOf(context),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Stats row - only show if logged in
          if (isLoggedIn) ...[
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.confirmation_number_outlined,
                    value: user.totalBookings.toString(),
                    label: 'Pesanan',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.star_outline,
                    value: user.rating.toStringAsFixed(1),
                    label: 'Rating',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.card_giftcard_outlined,
                    value: user.vouchersCount.toString(),
                    label: 'Voucher',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Menu sections
            _MenuSection(
              title: 'Akun',
              items: [
                _MenuItem(
                  icon: Icons.person_outline,
                  label: 'Informasi pribadi',
                  onTap: () => context.push('/settings/personal-info'),
                ),
                _MenuItem(
                  icon: Icons.location_on_outlined,
                  label: 'Alamat tersimpan',
                  onTap: () => context.push('/settings/addresses'),
                ),
                _MenuItem(
                  icon: Icons.payment_outlined,
                  label: 'Metode pembayaran',
                  onTap: () => context.push('/settings/payment-methods'),
                ),
                _MenuItem(
                  icon: Icons.brightness_6_outlined,
                  label: 'Tampilan (Tema)',
                  onTap: () => context.push('/settings/theme'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _MenuSection(
              title: 'Bantuan',
              items: [
                _MenuItem(
                  icon: Icons.help_outline,
                  label: 'Bantuan & dukungan',
                  onTap: () => context.push('/settings/help-support'),
                ),
                _MenuItem(
                  icon: Icons.article_outlined,
                  label: 'Syarat & ketentuan',
                  onTap: () => context.push('/settings/terms'),
                ),
                _MenuItem(
                  icon: Icons.privacy_tip_outlined,
                  label: 'Kebijakan privasi',
                  onTap: () => context.push('/settings/privacy'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _MenuSection(
              title: '',
              items: [
                _MenuItem(
                  icon: Icons.logout,
                  label: 'Keluar',
                  onTap: () => _confirmSignOut(context, ref),
                  isDestructive: true,
                ),
              ],
            ),
          ] else ...[
            // Not logged in - show login prompt
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.cardOf(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.dividerOf(context)),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 48,
                    color: AppTheme.primaryGreen,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum masuk',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Masuk atau daftar untuk melihat pesanan, alamat tersimpan, dan metode pembayaran.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondaryOf(context),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push('/login'),
                          child: const Text('Masuk'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => context.push('/register'),
                          child: const Text('Daftar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Help section still visible when not logged in
            _MenuSection(
              title: 'Bantuan',
              items: [
                _MenuItem(
                  icon: Icons.help_outline,
                  label: 'Bantuan & dukungan',
                  onTap: () => context.push('/settings/help-support'),
                ),
                _MenuItem(
                  icon: Icons.article_outlined,
                  label: 'Syarat & ketentuan',
                  onTap: () => context.push('/settings/terms'),
                ),
                _MenuItem(
                  icon: Icons.privacy_tip_outlined,
                  label: 'Kebijakan privasi',
                  onTap: () => context.push('/settings/privacy'),
                ),
              ],
            ),
          ],

          const SizedBox(height: 32),

          // Version info
          Center(
            child: Text(
              'BersihIn · Versi 1.0.0',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondaryOf(context),
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 3),
    );
  }

  /// Konfirmasi lalu keluar dari akun. Redirect ke /login ditangani
  /// `authGuardProvider` (refreshListenable pada GoRouter).
  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Anda perlu masuk kembali untuk melihat pesanan dan melanjutkan pemesanan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorRed),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await ref.read(authRepositoryProvider).signOut();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal keluar. Silakan coba lagi.')),
      );
    }
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dividerOf(context)),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primaryGreen, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondaryOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;

  const _MenuSection({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty) ...[
          Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppTheme.textSecondaryOf(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
        ],
        Container(
          decoration: BoxDecoration(
            color: AppTheme.cardOf(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.dividerOf(context)),
          ),
          child: Column(
            children: items
                .map((item) => _MenuItemTile(item: item))
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _MenuItemTile extends StatelessWidget {
  final _MenuItem item;

  const _MenuItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppTheme.dividerOf(context),
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              item.icon,
              color: item.isDestructive ? AppTheme.errorRed : AppTheme.textSecondaryOf(context),
              size: 22,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: item.isDestructive ? AppTheme.errorRed : null,
                  fontWeight: item.isDestructive ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ),
            if (!item.isDestructive)
              Icon(Icons.chevron_right, color: AppTheme.textSecondaryOf(context)),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });
}
