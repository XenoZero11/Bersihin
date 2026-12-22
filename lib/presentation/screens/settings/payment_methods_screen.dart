import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/local/isar_service.dart';
import '../../../../data/local/mappers.dart';
import '../../../../data/local/models/payment_method_isar.dart';
import '../../../../domain/models/booking.dart';
import '../../widgets/empty_state.dart';
import 'settings_scaffold.dart';

/// Layar "Metode pembayaran": daftar metode tersimpan + tambah/hapus.
///
/// Yang disimpan hanya *pilihan* metode (kanal e-wallet/VA/QRIS beserta
/// penyedianya), bukan data kartu. Nomor kartu tidak pernah disimpan di
/// perangkat — transaksi tetap diproses lewat halaman pembayaran ter-tokenisasi
/// (Midtrans Snap) di `payment_screen.dart`.
class PaymentMethodsScreen extends ConsumerStatefulWidget {
  const PaymentMethodsScreen({super.key});

  static const String routeName = '/settings/payment-methods';

  @override
  ConsumerState<PaymentMethodsScreen> createState() =>
      _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends ConsumerState<PaymentMethodsScreen> {
  List<PaymentMethodIsar>? _methods;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final methods = await ref.read(isarServiceProvider).getPaymentMethods();
    if (!mounted) return;
    setState(() => _methods = methods);
  }

  Future<void> _persist(List<PaymentMethodIsar> methods) async {
    final isar = ref.read(isarServiceProvider);
    final user = await isar.getUser();
    if (user == null) {
      if (!mounted) return;
      showSettingsInfo(
        context,
        'Profil belum tersedia. Masuk kembali untuk menyimpan metode.',
      );
      return;
    }
    user.paymentMethods = methods;
    await isar.saveUser(user);
    if (!mounted) return;
    setState(() => _methods = methods);
  }

  Future<void> _addMethod(PaymentMethod method) async {
    final current = List<PaymentMethodIsar>.from(_methods ?? const []);
    if (current.any((item) => item.id == method.when(
          ewallet: (id, _, __, ___, ____) => id,
          virtualAccount: (id, _, __, ___, ____) => id,
          qris: (id, _, __, ___) => id,
        ))) {
      showSettingsInfo(context, 'Metode ini sudah tersimpan');
      return;
    }
    setState(() => _busy = true);
    if (current.isEmpty) {
      current.add(method.toIsar()..isDefault = true);
    } else {
      current.add(method.toIsar());
    }
    await _persist(current);
    if (!mounted) return;
    setState(() => _busy = false);
    showSettingsInfo(context, 'Metode pembayaran ditambahkan');
  }

  Future<void> _removeMethod(PaymentMethodIsar method) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus metode?'),
        content: Text(
          '${method.name} akan dihapus dari metode pembayaran tersimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppTheme.errorRed),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final remaining = (_methods ?? const <PaymentMethodIsar>[])
        .where((item) => item.id != method.id)
        .toList();
    if (remaining.isNotEmpty && method.isDefault) {
      remaining.first.isDefault = true;
    }
    setState(() => _busy = true);
    await _persist(remaining);
    if (!mounted) return;
    setState(() => _busy = false);
  }

  Future<void> _setDefault(PaymentMethodIsar selected) async {
    final updated = (_methods ?? const <PaymentMethodIsar>[])
        .map((item) => item..isDefault = item.id == selected.id)
        .toList();
    setState(() => _busy = true);
    await _persist(updated);
    if (!mounted) return;
    setState(() => _busy = false);
  }

  Future<void> _openAddSheet() async {
    final savedIds = (_methods ?? const <PaymentMethodIsar>[])
        .map((method) => method.id)
        .toSet();

    final picked = await showModalBottomSheet<PaymentMethod>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppTheme.cardOf(context),
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Tambah metode pembayaran',
                  style: Theme.of(sheetContext)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            ...kPaymentMethods.map((method) {
              final id = method.when(
                ewallet: (id, _, __, ___, ____) => id,
                virtualAccount: (id, _, __, ___, ____) => id,
                qris: (id, _, __, ___) => id,
              );
              final saved = savedIds.contains(id);
              return ListTile(
                leading: Icon(
                  _iconForType(id),
                  color: saved
                      ? AppTheme.textSecondaryOf(sheetContext)
                      : AppTheme.primaryOf(sheetContext),
                ),
                title: Text(method.when(
                  ewallet: (_, name, __, ___, ____) => name,
                  virtualAccount: (_, name, __, ___, ____) => name,
                  qris: (_, name, __, ___) => name,
                )),
                subtitle: Text(method.when(
                  ewallet: (_, __, description, ___, ____) => description,
                  virtualAccount: (_, __, description, ___, ____) => description,
                  qris: (_, __, description, ___) => description,
                )),
                trailing: saved
                    ? const Icon(Icons.check_circle, size: 20)
                    : null,
                enabled: !saved,
                onTap: saved
                    ? null
                    : () => Navigator.of(sheetContext).pop(method),
              );
            }),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text(
                'Kartu debit/kredit dimasukkan saat pembayaran dan diproses '
                'langsung oleh penyedia pembayaran. Data kartu tidak '
                'disimpan di perangkat.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );

    if (picked != null) await _addMethod(picked);
  }

  IconData _iconForType(String type) {
    switch (type) {
      case ewalletType:
        return Icons.account_balance_wallet_outlined;
      case virtualAccountType:
        return Icons.account_balance_outlined;
      case qrisType:
        return Icons.qr_code_2;
      default:
        return Icons.credit_card;
    }
  }

  @override
  Widget build(BuildContext context) {
    final methods = _methods;

    return SettingsScaffold(
      title: 'Metode pembayaran',
      bottomBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _busy ? null : _openAddSheet,
              icon: const Icon(Icons.add),
              label: const Text(
                'Tambah Metode',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
      ),
      body: methods == null
          ? const Center(child: CircularProgressIndicator())
          : methods.isEmpty
              ? EmptyState(
                  icon: Icons.credit_card_off_outlined,
                  title: 'Belum ada metode pembayaran',
                  message: 'Simpan metode favoritmu supaya pembayaran berikutnya '
                      'lebih cepat.',
                  actionLabel: 'Tambah Metode',
                  onAction: _openAddSheet,
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: methods.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final method = methods[index];
                        return _SavedMethodCard(
                          method: method,
                          icon: _iconForType(method.type),
                          onSetDefault: () => _setDefault(method),
                          onDelete: () => _removeMethod(method),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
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
                            Icons.shield_outlined,
                            size: 18,
                            color: AppTheme.textSecondaryOf(context),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Pembayaran diproses oleh penyedia pembayaran '
                              'tersertifikasi. BersihIn tidak menyimpan nomor '
                              'kartu atau PIN kamu.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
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

class _SavedMethodCard extends StatelessWidget {
  const _SavedMethodCard({
    required this.method,
    required this.icon,
    required this.onSetDefault,
    required this.onDelete,
  });

  final PaymentMethodIsar method;
  final IconData icon;
  final VoidCallback onSetDefault;
  final VoidCallback onDelete;

  String get _providersLabel {
    if (method.providers.isNotEmpty) return method.providers.join(', ');
    if (method.banks.isNotEmpty) return method.banks.join(', ');
    return 'Semua kanal';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: method.isDefault
              ? theme.colorScheme.primary.withValues(alpha: 0.6)
              : AppTheme.dividerOf(context),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: AppTheme.backgroundOf(context),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 22, color: AppTheme.primaryOf(context)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        method.name,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (method.isDefault) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Utama',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _providersLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryOf(context),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: AppTheme.textSecondaryOf(context),
            ),
            onSelected: (value) {
              if (value == 'default') onSetDefault();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (_) => [
              if (!method.isDefault)
                const PopupMenuItem(
                  value: 'default',
                  child: Text('Jadikan utama'),
                ),
              const PopupMenuItem(
                value: 'delete',
                child: Text(
                  'Hapus',
                  style: TextStyle(color: AppTheme.errorRed),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
