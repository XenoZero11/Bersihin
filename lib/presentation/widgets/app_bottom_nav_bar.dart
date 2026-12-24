import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/providers/booking_provider.dart';

/// Booking id used by the demo chat entry point in the bottom navigation.
const String kDemoBookingId = 'BR-240518';

/// Shared 4-item bottom navigation (Home | Bookings | Chat | Profile).
///
/// The "new booking" entry lives on the Home screen as a centered FAB, so the
/// bar itself only switches between the four top-level destinations.
class AppBottomNavBar extends ConsumerWidget {
  final int currentIndex;

  const AppBottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeBooking = ref.watch(activeBookingProvider);
    final chatBookingId = activeBooking?.id ?? kDemoBookingId;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        border: Border(
          top: BorderSide(
            color: AppTheme.dividerOf(context),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E4A56).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          backgroundColor: Colors.transparent,
          onTap: (index) {
            if (index == currentIndex) return;
            switch (index) {
              case 0:
                context.go('/');
                break;
              case 1:
                context.go('/bookings');
                break;
              case 2:
                context.go('/messages/$chatBookingId');
                break;
              case 3:
                context.go('/profile');
                break;
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today_rounded),
              label: 'Pesanan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              activeIcon: Icon(Icons.chat_bubble_rounded),
              label: 'Pesan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
