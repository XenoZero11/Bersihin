import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/haptics.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../../../domain/models/index.dart';
import '../../../../domain/providers/booking_provider.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  late PageController _pageController;
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 1); // Start at current month
    _currentMonth = DateTime.now();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<DateTime> _getDaysInMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final days = <DateTime>[];

    // Add leading days from previous month
    for (int i = firstDay.weekday - 1; i > 0; i--) {
      days.add(firstDay.subtract(Duration(days: i)));
    }

    // Add days of current month
    for (int i = 1; i <= lastDay.day; i++) {
      days.add(DateTime(month.year, month.month, i));
    }

    // Add trailing days to fill grid
    while (days.length % 7 != 0) {
      days.add(days.last.add(const Duration(days: 1)));
    }

    return days;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isPast(DateTime day) {
    final now = DateTime.now();
    return day.year < now.year ||
        (day.year == now.year && day.month < now.month) ||
        (day.year == now.year && day.month == now.month && day.day < now.day);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bookingFlow = ref.watch(bookingFlowProvider);
    final notifier = ref.read(bookingFlowProvider.notifier);

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text('Pilih Jadwal', style: theme.textTheme.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Kapan jadwal pembersihannya?',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Pilih tanggal dan jam',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondaryOf(context)),
          ),
          const SizedBox(height: 24),

          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  setState(() {
                    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  });
                },
              ),
              Text(
                DateFormat('MMMM yyyy', 'id_ID').format(_currentMonth),
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {
                  setState(() {
                    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Calendar grid
          SizedBox(
            height: 280,
            child: PageView.builder(
              controller: _pageController,
              itemBuilder: (context, pageIndex) {
                final month = DateTime(_currentMonth.year, _currentMonth.month + pageIndex - 1);
                final days = _getDaysInMonth(month);

                return Column(
                  children: [
                    // Weekday headers
                    Row(
                      children: ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab']
                          .map((d) => Expanded(
                                child: Center(
                                  child: Text(
                                    d,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textSecondaryOf(context),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    // Days grid
                    Expanded(
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          childAspectRatio: 1,
                        ),
                        itemCount: days.length,
                        itemBuilder: (context, index) {
                          final day = days[index];
                          final isCurrentMonth = day.month == month.month;
                          final isSelected = bookingFlow.selectedDate != null &&
                              _isSameDay(bookingFlow.selectedDate!, day);
                          final isPastDay = _isPast(day);
                          final isToday = _isSameDay(day, DateTime.now());

                          return InkWell(
                            onTap: isPastDay || !isCurrentMonth
                                ? null
                                : () => notifier.selectDate(day),
                            child: Container(
                              margin: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primaryGreen
                                    : (isToday && !isSelected
                                        ? AppTheme.primaryGreen.withValues(alpha: 0.1)
                                        : Colors.transparent),
                                borderRadius: BorderRadius.circular(8),
                                border: isToday && !isSelected
                                    ? Border.all(color: AppTheme.primaryGreen, width: 2)
                                    : null,
                              ),
                              child: Center(
                                child: Text(
                                  '${day.day}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: isSelected
                                        ? Colors.white
                                        : (isPastDay || !isCurrentMonth
                                            ? AppTheme.textSecondaryOf(context).withValues(alpha: 0.3)
                                            : (isToday ? AppTheme.primaryGreen : null)),
                                    fontWeight: isSelected || isToday ? FontWeight.w600 : FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // Time slots
          Text(
            'Jam tersedia',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kTimeSlots.map((slot) {
              final isSelected = bookingFlow.selectedTimeSlot == slot;
              final isAvailable = slot.isAvailable;

              return FilterChip(
                label: Text(slot.displayTime, style: theme.textTheme.bodyMedium),
                selected: isSelected,
                onSelected: isAvailable
                    ? (_) => notifier.selectTimeSlot(slot)
                    : null,
                backgroundColor: AppTheme.cardOf(context),
                selectedColor: AppTheme.primaryGreen.withValues(alpha: 0.1),
                checkmarkColor: AppTheme.primaryGreen,
                side: BorderSide(
                  color: isSelected
                      ? AppTheme.primaryGreen
                      : (isAvailable ? AppTheme.dividerOf(context) : AppTheme.dividerOf(context).withValues(alpha: 0.3)),
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                disabledColor: AppTheme.backgroundOf(context),
                labelStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: isAvailable ? null : AppTheme.textSecondaryOf(context).withValues(alpha: 0.4),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Access notes
          Text(
            'Catatan akses (opsional)',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: notifier.setAccessNotes,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Contoh: kode pagar, info parkir, instruksi khusus...',
              hintStyle: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondaryOf(context)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.dividerOf(context)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.primaryGreen, width: 2),
              ),
              filled: true,
              fillColor: AppTheme.cardOf(context),
            ),
          ),

          const SizedBox(height: 32),

          // Continue button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: bookingFlow.selectedDate != null && bookingFlow.selectedTimeSlot != null
                  ? () {
                      Haptics.medium();
                      context.push('/checkout');
                    }
                  : null,
              child: const Text('Lanjut'),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(currentIndex: 0),
    );
  }
}
