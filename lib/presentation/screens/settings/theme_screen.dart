import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import 'settings_scaffold.dart';

/// Layar pengaturan tema (Terang / Gelap / Ikuti sistem).
class ThemeScreen extends ConsumerWidget {
  const ThemeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final asyncMode = ref.watch(themeModeProvider);

    return SettingsScaffold(
      title: 'Tampilan',
      body: asyncMode.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Gagal memuat pengaturan')),
        data: (mode) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SettingsSectionLabel('Tema aplikasi'),
            SettingsCard(
              children: [
                _ThemeOptionTile(
                  icon: Icons.light_mode_outlined,
                  title: 'Terang',
                  subtitle: 'Selalu gunakan tema terang',
                  isSelected: mode == AppThemeMode.light,
                  onTap: () =>
                      ref.read(themeModeProvider.notifier).setThemeMode(AppThemeMode.light),
                ),
                _ThemeOptionTile(
                  icon: Icons.dark_mode_outlined,
                  title: 'Gelap',
                  subtitle: 'Selalu gunakan tema gelap',
                  isSelected: mode == AppThemeMode.dark,
                  onTap: () =>
                      ref.read(themeModeProvider.notifier).setThemeMode(AppThemeMode.dark),
                ),
                _ThemeOptionTile(
                  icon: Icons.brightness_auto_outlined,
                  title: 'Ikuti sistem',
                  subtitle: 'Sesuaikan dengan pengaturan sistem HP',
                  isSelected: mode == AppThemeMode.system,
                  onTap: () =>
                      ref.read(themeModeProvider.notifier).setThemeMode(AppThemeMode.system),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SettingsSectionLabel('Pratinjau'),
            SettingsCard(
              children: [
                _PreviewCard(
                  title: 'Tema terang',
                  child: _LightPreview(),
                ),
                const SizedBox(height: 12),
                _PreviewCard(
                  title: 'Tema gelap',
                  child: _DarkPreview(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = AppTheme.primaryOf(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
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
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? primary.withValues(alpha: 0.1)
                    : AppTheme.dividerOf(context).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 22,
                color: isSelected ? primary : AppTheme.textSecondaryOf(context),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondaryOf(context),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: primary, size: 24)
            else
              const SizedBox(width: 24),
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            color: AppTheme.textSecondaryOf(context),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardOf(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.dividerOf(context)),
          ),
          child: child,
        ),
      ],
    );
  }
}

class _LightPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.1),
              child: Icon(Icons.cleaning_services, color: AppTheme.primaryGreen, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, Davai',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'Mau pesan cuci apa hari ini?',
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: AppTheme.backgroundLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.dividerColor),
          ),
          child: Center(
            child: Text(
              'Kartu layanan contoh',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
          ),
        ),
      ],
    );
  }
}

class _DarkPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppTheme.darkPrimaryGreen.withValues(alpha: 0.18),
              child: Icon(Icons.cleaning_services, color: AppTheme.darkPrimaryGreen, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, Davai',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkTextPrimary,
                    ),
                  ),
                  Text(
                    'Mau pesan cuci apa hari ini?',
                    style: TextStyle(fontSize: 13, color: AppTheme.darkTextSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: AppTheme.darkElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.darkDividerColor),
          ),
          child: Center(
            child: Text(
              'Kartu layanan contoh',
              style: TextStyle(fontSize: 13, color: AppTheme.darkTextSecondary),
            ),
          ),
        ),
      ],
    );
  }
}