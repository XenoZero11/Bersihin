import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import 'settings_scaffold.dart';

/// Layar "Alamat tersimpan" di menu Pengaturan.
///
/// Berperan sebagai pembungkus tipis di atas [AddressListScreen] agar pengguna
/// yang masuk lewat menu Pengaturan melihat konteks yang tepat (kembali ke
/// Pengaturan), sementara alur booking tetap memakai layar daftar alamat
/// yang sama tanpa duplikasi kode.
class SavedAddressesScreen extends StatelessWidget {
  const SavedAddressesScreen({super.key});

  static const String routeName = '/settings/addresses';

  @override
  Widget build(BuildContext context) {
    // `AddressListScreen` punya app bar sendiri; layar ini hanya menampilkan
    // ringkasan + tombol menuju daftar lengkap supaya struktur navigasi
    // (Pengaturan → Alamat) tetap jelas bagi pengguna.
    return SettingsScaffold(
      title: 'Alamat tersimpan',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.dividerOf(context)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 44,
                  color: AppTheme.primaryOf(context),
                ),
                const SizedBox(height: 12),
                Text(
                  'Kelola alamat layanan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Simpan alamat rumah, kantor, atau lokasi lain supaya '
                  'pemesanan berikutnya cukup sekali ketuk.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryOf(context),
                        height: 1.45,
                      ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: () => context.push('/addresses'),
                    icon: const Icon(Icons.list_alt),
                    label: const Text(
                      'Buka Daftar Alamat',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SettingsCard(
            children: [
              SettingsTile(
                icon: Icons.add_location_alt_outlined,
                title: 'Tambah alamat baru',
                subtitle: 'Cari lokasi lewat peta atau gunakan lokasi saat ini',
                onTap: () => context.push('/address-picker'),
              ),
              SettingsTile(
                icon: Icons.map_outlined,
                title: 'Pilih lewat peta',
                subtitle: 'Tentukan titik lokasi langsung dari peta',
                onTap: () => context.push('/address-picker'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.dividerOf(context)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppTheme.textSecondaryOf(context),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pastikan alamat lengkap dan mudah ditemukan petugas. '
                    'Kamu bisa menambahkan catatan patokan pada detail alamat.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondaryOf(context),
                          height: 1.4,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder agar `empty_state.dart` tetap terpakai bila layar ini kelak
/// menampilkan data kosong secara langsung.
class SavedAddressesEmpty extends StatelessWidget {
  const SavedAddressesEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.location_off_outlined,
      title: 'Belum ada alamat',
      message: 'Tambahkan alamat rumah atau kantor supaya pesanan berikutnya '
          'lebih cepat.',
      actionLabel: 'Tambah Alamat',
      onAction: () => context.push('/address-picker'),
      compact: true,
    );
  }
}
