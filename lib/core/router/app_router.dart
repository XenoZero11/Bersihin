import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/addons/addons_screen.dart';
import '../../presentation/screens/address/address_list_screen.dart';
import '../../presentation/screens/address/address_picker_screen.dart';
import '../../presentation/screens/auth/forgot_password_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/bookings/bookings_screen.dart';
import '../../presentation/screens/checkout/checkout_screen.dart';
import '../../presentation/screens/choose_place/choose_place_screen.dart';
import '../../presentation/screens/customize/customize_screen.dart';
import '../../presentation/screens/favorites/favorites_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/messages/messages_screen.dart';
import '../../presentation/screens/checkout/payment_screen.dart';
import '../../presentation/screens/payment/payment_result_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/ratings/rate_cleaner_screen.dart';
import '../../presentation/screens/schedule/schedule_screen.dart';
import '../../presentation/screens/services/services_screen.dart';
import '../../presentation/screens/settings/help_support_screen.dart';
import '../../presentation/screens/settings/legal_screen.dart';
import '../../presentation/screens/settings/payment_methods_screen.dart';
import '../../presentation/screens/settings/personal_info_screen.dart';
import '../../presentation/screens/settings/saved_addresses_screen.dart';
import '../../presentation/screens/settings/theme_screen.dart';
import '../../presentation/screens/track/track_screen.dart';
import '../../presentation/screens/vouchers/voucher_screen.dart';
import '../../domain/models/address.dart';
import '../auth/auth_guard.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final guard = ref.watch(authGuardProvider);
  final refreshNotifier = ref.watch(authRefreshListenableProvider);

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    refreshListenable: refreshNotifier,
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      // --- Autentikasi (publik) ---
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      // --- Alur pemesanan (wajib login) ---
      GoRoute(
        path: '/choose-place',
        name: 'choose-place',
        builder: (context, state) => const ChoosePlaceScreen(),
      ),
      GoRoute(
        path: '/services',
        name: 'services',
        builder: (context, state) => const ServicesScreen(),
      ),
      GoRoute(
        path: '/customize',
        name: 'customize',
        builder: (context, state) => const CustomizeScreen(),
      ),
      GoRoute(
        path: '/addons',
        name: 'addons',
        builder: (context, state) => const AddonsScreen(),
      ),
      GoRoute(
        path: '/schedule',
        name: 'schedule',
        builder: (context, state) => const ScheduleScreen(),
      ),
      GoRoute(
        path: '/checkout',
        name: 'checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/track/:bookingId',
        name: 'track',
        builder: (context, state) =>
            TrackScreen(bookingId: state.pathParameters['bookingId']!),
      ),
      // --- Pembayaran Midtrans ---
      GoRoute(
        path: '/payment',
        name: 'payment',
        builder: (context, state) => const PaymentScreen(),
      ),
      GoRoute(
        path: '/payment/result',
        name: 'payment-result',
        builder: (context, state) =>
            PaymentResultScreen.fromExtra(state.extra),
      ),
      GoRoute(
        path: '/messages/:bookingId',
        name: 'messages',
        builder: (context, state) =>
            MessagesScreen(bookingId: state.pathParameters['bookingId']!),
      ),
      GoRoute(
        path: '/bookings',
        name: 'bookings',
        builder: (context, state) => const BookingsScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      // --- Alamat ---
      GoRoute(
        path: '/addresses',
        name: 'addresses',
        builder: (context, state) => const AddressListScreen(),
      ),
      GoRoute(
        path: '/address-picker',
        name: 'address-picker',
        builder: (context, state) => AddressPickerScreen(
          existing: state.extra is Address ? state.extra as Address : null,
          pickOnly: state.uri.queryParameters['pick'] == '1',
        ),
      ),
      // --- Voucher & favorit ---
      GoRoute(
        path: '/vouchers',
        name: 'vouchers',
        builder: (context, state) => const VoucherScreen(),
      ),
      GoRoute(
        path: '/favorites',
        name: 'favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      // --- Ulasan ---
      GoRoute(
        path: '/rate/:bookingId',
        name: 'rate',
        builder: (context, state) =>
            RateCleanerScreen(bookingId: state.pathParameters['bookingId']!),
      ),
      // --- Pengaturan ---
      GoRoute(
        path: '/settings/theme',
        name: 'settings-theme',
        builder: (context, state) => const ThemeScreen(),
      ),
      GoRoute(
        path: '/settings/personal-info',
        name: 'settings-personal-info',
        builder: (context, state) => const PersonalInfoScreen(),
      ),
      GoRoute(
        path: '/settings/addresses',
        name: 'settings-addresses',
        builder: (context, state) => const SavedAddressesScreen(),
      ),
      GoRoute(
        path: '/settings/payment-methods',
        name: 'settings-payment-methods',
        builder: (context, state) => const PaymentMethodsScreen(),
      ),
      GoRoute(
        path: '/settings/help-support',
        name: 'settings-help-support',
        builder: (context, state) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: '/settings/terms',
        name: 'settings-terms',
        builder: (context, state) => const TermsScreen(),
      ),
      GoRoute(
        path: '/settings/privacy',
        name: 'settings-privacy',
        builder: (context, state) => const PrivacyScreen(),
      ),
    ],
    redirect: (context, state) => guard.call(state),
  );
});
