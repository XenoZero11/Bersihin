import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/models/booking.dart';
import '../../widgets/empty_state.dart';
import 'settings_scaffold.dart';

/// Versi Web untuk layar "Metode pembayaran" yang menyimpan pilihan di memori
/// karena `isar_community` v3 tidak mendukung kompilasi JavaScript (ID 64-bit).
class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  static const String routeName = '/settings/payment-methods';

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _WebPaymentItem {
  _WebPaymentItem({
    required this.id,
    required this.type,
    required this.name,
    required this.description,
    this.isDefault = false,
  });

  final String id;
  final String type;
  final String name;
  final String description;
  bool isDefault;
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final List<_WebPaymentItem> _methods = [];

  IconData _iconForType(String type) {
    switch (type) {
      case 'ewallet':
        return Icons.account_balance_wallet_outlined;
      case 'virtual_account':
        return Icons.account_balance_outlined;
      case 'qris':
        return Icons.qr_code_2;
      default:
        return Icons.credit_card;
    }
  }

  Future<void> _openAddSheet() async {
    final savedIds = _methods.map((m) => m.id).toSet();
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
              child: Text(
                'Tambah metode pembayaran',
                style: Theme.of(sheetContext)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            ...kPaymentMethods.map((method) {
              final id = method.when(
                ewallet: (id, _, __, ___, ____) => id,
                virtualAccount: (id, _, __, ___, ____) => id,
                qris: (id, _, __, ___) => id,
              );
              final name = method.when(
                ewallet: (_, name, __, ___, ____) => name,
                virtualAccount: (_, name, __, ___, ____) => name,
                qris: (_, name, __, ___) => name,
              );
              final desc = method.when(
                ewallet: (_, __, d, ___, ____) => d,
                virtualAccount: (_, __, d, ___, ____) => d,
                qris: (_, __, d, ___) => d,
              );
              final saved = savedIds.contains(id);
              return ListTile(
                leading: Icon(
                  _iconForType(id),
                  color: saved
                      ? AppTheme.textSecondaryOf(sheetContext)
                      : AppTheme.primaryOf(sheetContext),
                ),
                title: Text(name),
                subtitle: Text(desc),
                trailing:
                    saved ? const Icon(Icons.check_circle, size: 20) : null,
                enabled: !saved,
                onTap: saved
                    ? null
                    : () => Navigator.of(sheetContext).pop(method),
              );
            }),
          ],
        ),
      ),
    );

    if (picked == null) return;
    setState(() {
      final id = picked.when(
        ewallet: (id, _, __, ___, ____) => id,
        virtualAccount: (id, _, __, ___, ____) => id,
        qris: (id, _, __, ___) => id,
      );
      final name = picked.when(
        ewallet: (_, name, __, ___, ____) => name,
        virtualAccount: (_, name, __, ___, ____) => name,
        qris: (_, name, __, ___) => name,
      );
      final desc = picked.when(
        ewallet: (_, __, d, ___, ____) => d,
        virtualAccount: (_, __, d, ___, ____) => d,
        qris: (_, __, d, ___) => d,
      );
      _methods.add(_WebPaymentItem(
        id: id,
        type: id,
        name: name,
        description: desc,
        isDefault: _methods.isEmpty,
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SettingsScaffold(
      title: 'Metode pembayaran',
      bottomBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _openAddSheet,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Metode'),
            ),
          ),
        ),
      ),
      body: _methods.isEmpty
          ? EmptyState(
              icon: Icons.credit_card_off_outlined,
              title: 'Belum ada metode pembayaran',
              message:
                  'Simpan metode favoritmu supaya pembayaran berikutnya lebih cepat.',
              actionLabel: 'Tambah Metode',
              onAction: _openAddSheet,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _methods.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final m = _methods[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.cardOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: m.isDefault
                          ? AppTheme.primaryOf(context).withValues(alpha: 0.6)
                          : AppTheme.dividerOf(context),
                    ),
                    boxShadow: AppTheme.cardShadow(context),
                  ),
                  child: Row(
                    children: [
                      Icon(_iconForType(m.type),
                          color: AppTheme.primaryOf(context)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.name,
                                style: theme.textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w600)),
                            Text(m.description,
                                style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppTheme.textSecondaryOf(context))),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppTheme.errorRed),
                        onPressed: () =>
                            setState(() => _methods.removeAt(index)),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
