import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/rating_repository.dart';
import '../../../domain/models/booking.dart';
import '../../../domain/models/rating.dart';
import '../../../domain/providers/booking_provider.dart';

/// Halaman penilaian cleaner setelah booking selesai.
///
/// Menerima [bookingId]; bila [activeBookingProvider] kosong (data demo) maka
/// dipakai fallback booking contoh supaya halaman tetap bisa dibuka.
class RateCleanerScreen extends ConsumerStatefulWidget {
  const RateCleanerScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<RateCleanerScreen> createState() => _RateCleanerScreenState();
}

class _RateCleanerScreenState extends ConsumerState<RateCleanerScreen> {
  final TextEditingController _commentController = TextEditingController();
  final Set<String> _selectedTags = {};
  int _stars = 0;
  bool _submitting = false;
  bool _alreadyRated = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_checkExistingRating);
  }

  Future<void> _checkExistingRating() async {
    final rated = await ref
        .read(ratingRepositoryProvider)
        .hasRated(widget.bookingId);
    if (!mounted) return;
    setState(() => _alreadyRated = rated);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Booking? get _booking => ref.read(activeBookingProvider);

  Future<void> _submit() async {
    if (_stars == 0) {
      _showMessage('Pilih jumlah bintang terlebih dahulu.');
      return;
    }

    final booking = _booking;
    final cleanerId = booking?.cleaner.id ?? 'cleaner_1';
    final cleanerName = booking?.cleaner.name ?? 'Cleaner';

    setState(() => _submitting = true);

    final success = await ref.read(ratingRepositoryProvider).submit(
          Rating(
            bookingId: widget.bookingId,
            cleanerId: cleanerId,
            cleanerName: cleanerName,
            stars: _stars,
            comment: _commentController.text.trim(),
            tags: _selectedTags.toList(),
            createdAt: DateTime.now(),
          ),
        );

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _alreadyRated = success;
    });

    if (!success) {
      _showMessage('Penilaian untuk booking ini sudah pernah dikirim.');
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Terima kasih!'),
        content: Text(
          'Penilaianmu untuk $cleanerName membantu cleaner kami memberikan '
          'layanan yang lebih baik.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final booking = _booking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beri Penilaian'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      body: _alreadyRated
          ? _AlreadyRatedView(
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/'),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                if (booking != null) _CleanerHeader(booking: booking),
                if (booking == null) _BookingIdNote(bookingId: widget.bookingId),
                const SizedBox(height: 24),
                Text(
                  'Bagaimana hasil bersihnya?',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ketuk bintang untuk memberi nilai',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final value = index + 1;
                    final filled = value <= _stars;
                    return IconButton(
                      key: ValueKey('star_$value'),
                      onPressed: () => setState(() => _stars = value),
                      iconSize: 40,
                      tooltip: '$value bintang',
                      icon: Icon(
                        filled ? Icons.star_rounded : Icons.star_border_rounded,
                        color: filled
                            ? const Color(0xFFFFC107)
                            : AppTheme.dividerOf(context),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 4),
                Text(
                  _stars == 0 ? 'Belum dinilai' : _labelForStars(_stars),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: _stars == 0
                        ? AppTheme.textSecondaryOf(context)
                        : AppTheme.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Apa yang paling berkesan?',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: kRatingTags.map((tag) {
                    final selected = _selectedTags.contains(tag);
                    return FilterChip(
                      label: Text(tag),
                      selected: selected,
                      onSelected: (value) => setState(() {
                        if (value) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      }),
                      selectedColor: AppTheme.primaryGreen.withValues(alpha: 0.15),
                      checkmarkColor: AppTheme.primaryGreen,
                      side: BorderSide(
                        color: selected
                            ? AppTheme.primaryGreen
                            : AppTheme.dividerOf(context),
                      ),
                      labelStyle: theme.textTheme.bodySmall?.copyWith(
                        color: selected
                            ? AppTheme.primaryGreen
                            : AppTheme.textSecondaryOf(context),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Text(
                  'Ulasan (opsional)',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _commentController,
                  maxLines: 4,
                  maxLength: 300,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Ceritakan pengalamanmu...',
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondaryOf(context),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppTheme.dividerOf(context)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppTheme.primaryGreen,
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: AppTheme.cardOf(context),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _submitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Kirim Penilaian',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
    );
  }

  String _labelForStars(int stars) {
    switch (stars) {
      case 1:
        return 'Sangat buruk';
      case 2:
        return 'Kurang';
      case 3:
        return 'Cukup';
      case 4:
        return 'Bagus';
      default:
        return 'Sangat bagus';
    }
  }
}

class _CleanerHeader extends StatelessWidget {
  const _CleanerHeader({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerOf(context)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppTheme.dividerOf(context),
            backgroundImage: NetworkImage(booking.cleaner.avatarUrl),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.cleaner.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${booking.serviceName} · ${booking.id}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryOf(context),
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

class _BookingIdNote extends StatelessWidget {
  const _BookingIdNote({required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Booking $bookingId',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textSecondaryOf(context),
          ),
    );
  }
}

class _AlreadyRatedView extends StatelessWidget {
  const _AlreadyRatedView({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.verified_rounded, size: 72, color: AppTheme.primaryGreen),
            const SizedBox(height: 16),
            Text(
              'Sudah dinilai',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimaryOf(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Terima kasih, penilaianmu untuk booking ini sudah kami terima.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondaryOf(context),
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.primaryGreen),
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Kembali',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.primaryGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
