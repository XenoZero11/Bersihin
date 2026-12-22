import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../domain/models/index.dart';
import '../../../../domain/providers/booking_provider.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../widgets/empty_state.dart';

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final activeBooking = ref.watch(activeBookingProvider);
    // Pesanan yang sudah selesai bukan lagi "berlangsung": ia pindah ke
    // Riwayat sebagai entri terbaru, di atas riwayat mock.
    final completedBooking =
        activeBooking?.status is BookingCompleted ? activeBooking : null;
    final ongoingBooking = completedBooking == null ? activeBooking : null;
    final history = <Booking>[
      if (completedBooking != null) completedBooking,
      ..._historyBookings,
    ];

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            Haptics.light();
            await Future<void>.delayed(const Duration(milliseconds: 400));
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
            Text(
              'Pesanan',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Semua pesanan dan riwayat kebersihanmu',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondaryOf(context),
              ),
            ),
            const SizedBox(height: 20),
            if (ongoingBooking != null) ...[
              _SectionLabel(label: 'Berlangsung'),
              const SizedBox(height: 10),
              _BookingCard(
                booking: ongoingBooking,
                isActive: true,
                onTap: () => context.push('/track/${ongoingBooking.id}'),
              ),
              const SizedBox(height: 22),
            ],
            _SectionLabel(label: 'Riwayat'),
            const SizedBox(height: 10),
            if (history.isEmpty)
              EmptyState(
                icon: Icons.cleaning_services_outlined,
                title: 'Belum ada riwayat',
                message: activeBooking == null
                    ? 'Pesanan yang sudah selesai akan muncul di sini.'
                    : 'Selesaikan pesanan berjalanmu untuk melihat riwayat.',
              )
            else
              ...history.map(
                (booking) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _BookingCard(
                    booking: booking,
                    isActive: false,
                    onTap: () => context.push('/track/${booking.id}'),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardOf(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.dividerOf(context)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Butuh bersih-bersih lagi? Tekan tombol pesan di Beranda.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryOf(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final bool isActive;
  final VoidCallback onTap;

  const _BookingCard({
    required this.booking,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('EEE, dd MMM · HH:mm', 'id_ID');
    final statusColor = _statusColor(booking.status, context);
    final statusLabel = _statusLabel(booking.status);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardOf(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? AppTheme.primaryGreen : AppTheme.dividerOf(context),
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.serviceName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${booking.id} · ${booking.placeType} · ${booking.placeSize}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondaryOf(context),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 15,
                        color: AppTheme.textSecondaryOf(context),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          dateFormat.format(booking.scheduledAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(width: 10),
                      CircleAvatar(
                        radius: 11,
                        backgroundColor: AppTheme.dividerOf(context),
                        // Data mock/offline bisa tidak punya URL avatar:
                        // `NetworkImage('')` akan melempar error 400.
                        backgroundImage:
                            booking.cleaner.avatarUrl.trim().isEmpty
                                ? null
                                : NetworkImage(booking.cleaner.avatarUrl.trim()),
                        child: booking.cleaner.avatarUrl.trim().isEmpty
                            ? Icon(
                                Icons.person,
                                size: 12,
                                color: AppTheme.textSecondaryOf(context),
                              )
                            : null,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          booking.cleaner.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatCurrency(booking.totalPrice),
                  maxLines: 1,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (isActive) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Lacak status pesanan secara langsung',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryOf(context),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppTheme.primaryGreen,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Color _statusColor(BookingStatus status, BuildContext context) {
    return status.when(
      confirmed: () => AppTheme.infoBlue,
      cleanerOnWay: (_) => AppTheme.accentOrange,
      inProgress: (_) => AppTheme.primaryGreen,
      completed: () => AppTheme.textSecondaryOf(context),
    );
  }

  static String _statusLabel(BookingStatus status) {
    return status.when(
      confirmed: () => 'DIKONFIRMASI',
      cleanerOnWay: (_) => 'DALAM PERJALANAN',
      inProgress: (_) => 'SEDANG DIKERJAKAN',
      completed: () => 'SELESAI',
    );
  }
}

final List<Booking> _historyBookings = [
  Booking(
    id: 'BR-240421',
    serviceName: 'Deep Cleaning',
    placeType: 'Apartemen',
    placeSize: '3 kamar',
    scheduledAt: DateTime(2024, 4, 21, 13, 0),
    totalPrice: 185000,
    status: const BookingStatus.completed(),
    cleaner: const Cleaner(
      id: 'cleaner_2',
      name: 'Rizky P.',
      rating: 4.8,
      jobsCompleted: 312,
      avatarUrl: 'https://i.pravatar.cc/150?u=cleaner_2',
      isOnline: false,
    ),
    checklist: const [
      ChecklistItem(id: 'c1', name: 'Ruang tamu', isCompleted: true),
      ChecklistItem(id: 'c2', name: 'Kamar tidur', isCompleted: true),
      ChecklistItem(id: 'c3', name: 'Kamar mandi', isCompleted: true),
      ChecklistItem(id: 'c4', name: 'Dapur', isCompleted: true),
    ],
    addons: const [],
  ),
  Booking(
    id: 'BR-240312',
    serviceName: 'General Cleaning',
    placeType: 'Kos',
    placeSize: '1 kamar',
    scheduledAt: DateTime(2024, 3, 12, 10, 0),
    totalPrice: 75000,
    status: const BookingStatus.completed(),
    cleaner: const Cleaner(
      id: 'cleaner_3',
      name: 'Sari W.',
      rating: 4.9,
      jobsCompleted: 501,
      avatarUrl: 'https://i.pravatar.cc/150?u=cleaner_3',
      isOnline: true,
    ),
    checklist: const [
      ChecklistItem(id: 'c1', name: 'Kamar tidur', isCompleted: true),
      ChecklistItem(id: 'c2', name: 'Kamar mandi', isCompleted: true),
    ],
    addons: const [],
  ),
];
