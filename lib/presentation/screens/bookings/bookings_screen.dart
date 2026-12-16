import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/auth/auth_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency.dart';
import '../../../../domain/models/index.dart';
import '../../../../domain/providers/booking_provider.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../widgets/empty_state.dart';

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final authState = ref.watch(authStateProvider);
    final isLoggedIn = authState.value?.id.isNotEmpty ?? false;
    final activeBooking = ref.watch(activeBookingProvider);

    final history = isLoggedIn ? _historyBookings : <Booking>[];

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Text(
              'Bookings',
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
            if (!isLoggedIn) ...[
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
                      Icons.calendar_today_outlined,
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
                      'Masuk untuk melihat pesanan aktif dan riwayat kebersihan.',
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
            ] else ...[
              if (activeBooking != null) ...[
                _SectionLabel(label: 'Berlangsung'),
                const SizedBox(height: 10),
                _BookingCard(
                  booking: activeBooking,
                  isActive: true,
                  onTap: () => context.push('/track/${activeBooking.id}'),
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
                        'Butuh bersih-bersih lagi? Tekan tombol booking di Home.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondaryOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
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
                Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: AppTheme.textSecondaryOf(context),
                ),
                const SizedBox(width: 6),
                Text(
                  dateFormat.format(booking.scheduledAt),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(width: 14),
                CircleAvatar(
                  radius: 11,
                  backgroundColor: AppTheme.dividerOf(context),
                  backgroundImage: NetworkImage(booking.cleaner.avatarUrl),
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
                Text(
                  formatCurrency(booking.totalPrice),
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
                      'Lacak status kebersihan secara live',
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
      confirmed: () => 'CONFIRMED',
      cleanerOnWay: (_) => 'ON THE WAY',
      inProgress: (_) => 'IN PROGRESS',
      completed: () => 'COMPLETED',
    );
  }
}

final List<Booking> _historyBookings = [
  Booking(
    id: 'BR-240421',
    serviceName: 'Deep Cleaning',
    placeType: 'Apartment',
    placeSize: '3 rooms',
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
      ChecklistItem(id: 'c1', name: 'Living room', isCompleted: true),
      ChecklistItem(id: 'c2', name: 'Bedroom', isCompleted: true),
      ChecklistItem(id: 'c3', name: 'Bathroom', isCompleted: true),
      ChecklistItem(id: 'c4', name: 'Kitchen', isCompleted: true),
    ],
    addons: const [],
  ),
  Booking(
    id: 'BR-240312',
    serviceName: 'General Cleaning',
    placeType: 'Kos',
    placeSize: '1 room',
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
      ChecklistItem(id: 'c1', name: 'Bedroom', isCompleted: true),
      ChecklistItem(id: 'c2', name: 'Bathroom', isCompleted: true),
    ],
    addons: const [],
  ),
];
