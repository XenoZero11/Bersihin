import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../domain/models/index.dart';
import '../../../../domain/providers/booking_provider.dart';

/// Layar pelacakan pesanan.
///
/// Selama layar ini terbuka, status pesanan maju sendiri setiap [demoStep]
/// (mode demo: tidak ada cleaner sungguhan yang mengubah status). Timer berhenti
/// begitu status `completed` supaya tidak ada perubahan tak berujung.
class TrackScreen extends ConsumerStatefulWidget {
  final String bookingId;

  const TrackScreen({super.key, required this.bookingId});

  /// Jeda antar perubahan status di mode demo.
  static const Duration demoStep = Duration(seconds: 8);

  @override
  ConsumerState<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends ConsumerState<TrackScreen> {
  Timer? _statusTimer;

  @override
  void initState() {
    super.initState();
    _statusTimer = Timer.periodic(TrackScreen.demoStep, (_) {
      if (!mounted) return;
      final status = ref.read(activeBookingProvider)?.status;
      if (status == null || status is BookingCompleted) return;
      ref.read(activeBookingProvider.notifier).advanceStatus();
    });
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bookingId = widget.bookingId;
    final activeBooking = ref.watch(activeBookingProvider);

    // Mock data for demo - using actual Booking model fields
    final booking = activeBooking ?? Booking(
      id: bookingId,
      serviceName: 'General Cleaning',
      placeType: 'Apartemen',
      placeSize: '2 kamar',
      scheduledAt: DateTime(2024, 5, 18, 10, 0),
      totalPrice: 125000,
      status: BookingStatus.cleanerOnWay(etaMinutes: 18),
      cleaner: Cleaner(
        id: 'cleaner_1',
        name: 'Nadia A.',
        rating: 4.9,
        jobsCompleted: 428,
        avatarUrl: 'https://i.pravatar.cc/150?u=cleaner_1',
        isOnline: true,
      ),
      checklist: [
        ChecklistItem(id: '1', name: 'Ruang tamu', isCompleted: false),
        ChecklistItem(id: '2', name: 'Kamar tidur 1', isCompleted: false),
        ChecklistItem(id: '3', name: 'Kamar tidur 2', isCompleted: false),
        ChecklistItem(id: '4', name: 'Kamar mandi', isCompleted: false),
        ChecklistItem(id: '5', name: 'Dapur', isCompleted: false),
      ],
      addons: [],
    );

    final dateFormat = DateFormat('EEEE, dd MMM · HH:mm', 'id_ID');

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundOf(context),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text('Lacak Pesanan', style: theme.textTheme.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, size: 24),
            onPressed: () => context.push('/settings/help-support'),
            tooltip: 'Bantuan',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status header (Teal gradient + stylized mini route map)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: Theme.of(context).brightness == Brightness.dark
                  ? const LinearGradient(
                      colors: [Color(0xFF0A3945), Color(0xFF0D5B66)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : AppTheme.heroGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.tealDark.withValues(alpha: 0.22),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppTheme.accentOrange,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _getStatusLabel(booking.status),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      bookingId,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  _headlineFor(booking.status),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  dateFormat.format(booking.scheduledAt),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    height: 132,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        const Positioned.fill(
                          child: CustomPaint(painter: _MiniRouteMapPainter()),
                        ),
                        Positioned(
                          left: 10,
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: AppTheme.cardShadow(context),
                            ),
                            child: Text(
                              _getEtaText(booking.status),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppTheme.primaryTeal,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Cleaner card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.dividerOf(context).withValues(alpha: 0.7),
              ),
              boxShadow: AppTheme.cardShadow(context),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  // Mode demo/offline tidak punya URL avatar: jangan bikin
                  // NetworkImage('') yang akan melempar error 400.
                  backgroundImage: booking.cleaner.avatarUrl.trim().isEmpty
                      ? null
                      : NetworkImage(booking.cleaner.avatarUrl.trim()),
                  backgroundColor: AppTheme.dividerOf(context),
                  child: booking.cleaner.avatarUrl.trim().isEmpty
                      ? Icon(
                          Icons.person,
                          size: 30,
                          color: AppTheme.textSecondaryOf(context),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            booking.cleaner.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            booking.cleaner.displayRating.toStringAsFixed(1),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '· ${booking.cleaner.totalReviews} ulasan',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondaryOf(context),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Petugas yang ditugaskan',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondaryOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chat_bubble_outline),
                  onPressed: () => context.push('/messages/$bookingId'),
                  tooltip: 'Kirim pesan ke petugas',
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Progress steps
          Text(
            'Progres pesanan',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          _buildProgressSteps(context, theme, booking.status),

          const SizedBox(height: 24),

          // Service checklist
          Text(
            'Daftar pekerjaan',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ...booking.checklist.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardOf(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.dividerOf(context).withValues(alpha: 0.7),
                ),
                boxShadow: AppTheme.cardShadow(context),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: item.isCompleted ? AppTheme.primaryGreen : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: item.isCompleted ? AppTheme.primaryGreen : AppTheme.dividerOf(context),
                        width: 2,
                      ),
                    ),
                    child: item.isCompleted
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      item.name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: item.isCompleted ? AppTheme.textSecondaryOf(context) : AppTheme.textPrimaryOf(context),
                        decoration: item.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                      ),
                    ),
                  ),
                  Text(
                    '${index + 1}/${booking.checklist.length}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondaryOf(context),
                    ),
                  ),
                ],
              ),
            );
          }),

          if (booking.status == const BookingStatus.completed()) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardOf(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.dividerOf(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star_outline,
                          color: AppTheme.primaryGreen, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Bagaimana hasil bersih-bersihnya?',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Beri penilaian untuk ${booking.cleaner.name} agar petugas '
                    'lainnya bisa memilih pekerjaan terbaik.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondaryOf(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => context.push('/rate/$bookingId'),
                      icon: const Icon(Icons.rate_review_outlined, size: 18),
                      label: const Text('Beri penilaian petugas'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _headlineFor(BookingStatus status) {
    return status.when(
      confirmed: () => 'Pesanan dikonfirmasi',
      cleanerOnWay: (_) => 'Petugas segera datang!',
      inProgress: (_) => 'Pembersihan sedang berjalan',
      completed: () => 'Pembersihan selesai',
    );
  }

  String _getStatusLabel(BookingStatus status) {
    return status.when(
      confirmed: () => 'DIKONFIRMASI',
      cleanerOnWay: (_) => 'DALAM PERJALANAN',
      inProgress: (_) => 'SEDANG DIKERJAKAN',
      completed: () => 'SELESAI',
    );
  }

  String _getEtaText(BookingStatus status) {
    return status.when(
      confirmed: () => 'Petugas sudah ditugaskan',
      cleanerOnWay: (etaMinutes) {
        final eta = DateTime.now().add(Duration(minutes: etaMinutes));
        final minute = eta.minute.toString().padLeft(2, '0');
        return 'Perkiraan tiba ${eta.hour}:$minute · $etaMinutes menit';
      },
      inProgress: (duration) => 'Perkiraan sisa $duration',
      completed: () => 'Pekerjaan selesai',
    );
  }

  Widget _buildProgressSteps(BuildContext context, ThemeData theme, BookingStatus status) {
    final steps = [
      {'label': 'Pesanan dikonfirmasi', 'icon': Icons.check_circle},
      {'label': 'Petugas dalam perjalanan', 'icon': Icons.directions_car},
      {'label': 'Pembersihan berlangsung', 'icon': Icons.cleaning_services},
      {'label': 'Selesai', 'icon': Icons.task_alt},
    ];

    int currentStep = status.when(
      confirmed: () => 0,
      cleanerOnWay: (_) => 1,
      inProgress: (_) => 2,
      completed: () => 3,
    );

    return Column(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isCompleted = index < currentStep;
        final isCurrent = index == currentStep;
        final isLast = index == steps.length - 1;

        // IntrinsicHeight memberi tinggi baris yang terbatas sehingga garis
        // penghubung (Expanded) bisa mengisi sisa tinggi di dalam ListView.
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isCompleted || isCurrent ? AppTheme.primaryGreen : AppTheme.dividerOf(context),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isCompleted || isCurrent ? AppTheme.primaryGreen : AppTheme.dividerOf(context),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      step['icon'] as IconData,
                      color: isCompleted || isCurrent ? Colors.white : AppTheme.dividerOf(context),
                      size: 14,
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: index < currentStep ? AppTheme.primaryGreen : AppTheme.dividerOf(context),
                        margin: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 24),
                  child: Text(
                    step['label'] as String,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isCompleted || isCurrent ? AppTheme.textPrimaryOf(context) : AppTheme.textSecondaryOf(context),
                      fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _MiniRouteMapPainter extends CustomPainter {
  const _MiniRouteMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFDFF0F2),
    );

    // Park blocks
    final parkPaint = Paint()..color = const Color(0xFFCBE8DE);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.08, w * 0.14, h * 0.19),
        const Radius.circular(8),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.72, h * 0.06, w * 0.24, h * 0.28),
        const Radius.circular(10),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.71, h * 0.50, w * 0.18, h * 0.38),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFFCBE8DE).withValues(alpha: 0.75),
    );

    // Roads (casing + inner)
    void drawRoads(Color color, double width) {
      final p = Paint()
        ..color = color
        ..strokeWidth = width
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(0, h * 0.32), Offset(w, h * 0.32), p);
      canvas.drawLine(Offset(0, h * 0.72), Offset(w, h * 0.72), p);
      canvas.drawLine(Offset(w * 0.20, 0), Offset(w * 0.20, h), p);
      canvas.drawLine(Offset(w * 0.45, 0), Offset(w * 0.45, h), p);
      canvas.drawLine(Offset(w * 0.67, 0), Offset(w * 0.67, h), p);
    }

    drawRoads(const Color(0xFFC3DFE2), 14);
    drawRoads(const Color(0xFFF8FCFC), 10);

    // Dashed route
    final routePath = Path()
      ..moveTo(w * 0.20, h * 0.32)
      ..lineTo(w * 0.67, h * 0.32)
      ..lineTo(w * 0.67, h * 0.72);
    final routePaint = Paint()
      ..color = const Color(0xFF0B929B)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final metric in routePath.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + 7),
          routePaint,
        );
        distance += 13;
      }
    }

    // Cleaner pin
    final start = Offset(w * 0.20, h * 0.32);
    canvas.drawCircle(start, 15, Paint()..color = const Color(0xFF0B929B).withValues(alpha: 0.20));
    canvas.drawCircle(start, 8, Paint()..color = const Color(0xFF0B929B));
    canvas.drawCircle(
      start,
      8,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );

    // Home pin
    final end = Offset(w * 0.67, h * 0.72);
    canvas.drawCircle(end, 15, Paint()..color = const Color(0xFF0E809E).withValues(alpha: 0.16));
    canvas.drawCircle(end, 8, Paint()..color = Colors.white);
    canvas.drawCircle(
      end,
      8,
      Paint()
        ..color = const Color(0xFF0B929B)
        ..strokeWidth = 3.2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}