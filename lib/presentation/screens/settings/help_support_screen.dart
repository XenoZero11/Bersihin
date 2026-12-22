import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import 'settings_scaffold.dart';

/// Satu pertanyaan umum beserta jawabannya.
class _FaqItem {
  const _FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;
}

const List<_FaqItem> _kFaqItems = [
  _FaqItem(
    question: 'Bagaimana cara memesan layanan kebersihan?',
    answer: 'Pilih jenis tempat dan ukurannya, lalu pilih layanan yang kamu '
        'butuhkan. Setelah itu tentukan alamat, jadwal, dan lakukan pembayaran. '
        'Kami akan mengirim petugas sesuai jadwal.',
  ),
  _FaqItem(
    question: 'Apakah petugas membersihkan peralatan sendiri?',
    answer: 'Ya. Petugas BersihIn membawa peralatan dan bahan pembersih '
        'sendiri. Kamu hanya perlu menyediakan akses air dan listrik.',
  ),
  _FaqItem(
    question: 'Bisakah saya menjadwalkan ulang pesanan?',
    answer: 'Bisa, selama pesanan belum diproses. Buka menu Pesanan, pilih '
        'pesanan terkait, lalu ajukan perubahan jadwal minimal 2 jam sebelum '
        'waktu pengerjaan.',
  ),
  _FaqItem(
    question: 'Bagaimana cara menggunakan promo?',
    answer: 'Buka menu Promo dari halaman utama untuk melihat promo yang sedang aktif, '
        'atau masukkan kode promo pada halaman Ringkasan Pesanan lalu tekan Terapkan. '
        'Potongan harga dihitung otomatis dari subtotal pesananmu.',
  ),
  _FaqItem(
    question: 'Metode pembayaran apa saja yang diterima?',
    answer: 'Kami menerima e-wallet (GoPay, OVO, DANA), transfer virtual '
        'account, QRIS, serta kartu debit/kredit. Semua pembayaran diproses '
        'oleh penyedia pembayaran tersertifikasi.',
  ),
  _FaqItem(
    question: 'Bagaimana bila hasil pembersihan tidak memuaskan?',
    answer: 'Hubungi kami lewat formulir di bawah maksimal 24 jam setelah '
        'pesanan selesai. Tim kami akan meninjau laporan dan menawarkan '
        'pengerjaan ulang atau pengembalian dana sesuai kebijakan.',
  ),
  _FaqItem(
    question: 'Apakah saya bisa memilih petugas yang sama?',
    answer: 'Simpan petugas favoritmu dari halaman detail pesanan. Saat memesan '
        'berikutnya, petugas tersebut akan diprioritaskan selama jadwalnya '
        'tersedia.',
  ),
];

/// Layar "Bantuan & dukungan": FAQ, formulir kontak, dan pintasan chat.
class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  static const String routeName = '/settings/help-support';

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  final Set<int> _expanded = <int>{};
  bool _submitting = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    // Pengiriman belum terhubung ke backend: pesan disimulasikan berhasil agar
    // alur UI tetap bisa diuji tanpa layanan ticketing.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _submitting = false);
    _subjectController.clear();
    _messageController.clear();
    FocusScope.of(context).unfocus();
    showSettingsInfo(
      context,
      'Terima kasih! Laporanmu sudah kami terima. Tim dukungan akan membalas '
      'lewat email dalam 1x24 jam.',
    );
  }

  void _openIntroChat() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppTheme.cardOf(context),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chat dengan dukungan',
                style: Theme.of(sheetContext)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Petugas dukungan aktif setiap hari pukul 08.00 - 21.00 WIB. '
                'Mulai percakapan dari pesanan aktif agar kami bisa langsung '
                'melihat detailnya.',
                style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondaryOf(sheetContext),
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    showSettingsInfo(
                      context,
                      'Fitur chat akan tersedia pada pembaruan berikutnya.',
                    );
                  },
                  child: const Text('Mulai Chat'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SettingsScaffold(
      title: 'Bantuan & dukungan',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _SupportHero(onChat: _openIntroChat),
          const SizedBox(height: 20),
          Text(
            'Pertanyaan umum',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.dividerOf(context)),
            ),
            child: Column(
              children: [
                for (var index = 0; index < _kFaqItems.length; index++) ...[
                  if (index > 0)
                    Divider(
                      height: 1,
                      color: AppTheme.dividerOf(context),
                    ),
                  _FaqTile(
                    item: _kFaqItems[index],
                    expanded: _expanded.contains(index),
                    onTap: () => setState(() {
                      if (!_expanded.remove(index)) _expanded.add(index);
                    }),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Kirim laporan',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.dividerOf(context)),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _subjectController,
                    textInputAction: TextInputAction.next,
                    maxLength: 60,
                    decoration: const InputDecoration(
                      labelText: 'Subjek',
                      hintText: 'Contoh: Petugas datang terlambat',
                      border: OutlineInputBorder(),
                      counterText: '',
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Subjek wajib diisi';
                      if (text.length < 5) return 'Subjek terlalu pendek';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _messageController,
                    minLines: 4,
                    maxLines: 8,
                    maxLength: 600,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      labelText: 'Pesan',
                      hintText: 'Jelaskan kendala yang kamu alami',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Pesan wajib diisi';
                      if (text.length < 15) {
                        return 'Tuliskan minimal 15 karakter agar kami paham';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Kirim Laporan',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.dividerOf(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kontak lain',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _ContactRow(
                  icon: Icons.mail_outline,
                  label: 'Email',
                  value: 'halo@bersihin.id',
                ),
                const SizedBox(height: 8),
                _ContactRow(
                  icon: Icons.phone_outlined,
                  label: 'Telepon',
                  value: '+62 21 5000 1234',
                ),
                const SizedBox(height: 8),
                _ContactRow(
                  icon: Icons.schedule,
                  label: 'Jam operasional',
                  value: 'Setiap hari, 08.00 - 21.00 WIB',
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.push('/help'),
                  icon: const Icon(Icons.help_outline, size: 18),
                  label: const Text('Lihat pusat bantuan'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportHero extends StatelessWidget {
  const _SupportHero({required this.onChat});

  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.primaryOf(context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ada yang bisa kami bantu?',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tim dukungan siap membantu setiap hari, 08.00 - 21.00 WIB.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: onChat,
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: const Text('Chat Dukungan'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryOf(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.support_agent,
            size: 56,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({
    required this.item,
    required this.expanded,
    required this.onTap,
  });

  final _FaqItem item;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.question,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  expanded ? Icons.remove_circle_outline : Icons.add_circle_outline,
                  size: 20,
                  color: AppTheme.textSecondaryOf(context),
                ),
              ],
            ),
            if (expanded) ...[
              const SizedBox(height: 8),
              Text(
                item.answer,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondaryOf(context),
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.primaryOf(context)),
        const SizedBox(width: 10),
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondaryOf(context),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
