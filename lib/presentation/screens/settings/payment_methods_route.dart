/// Memilih implementasi `PaymentMethodsScreen` yang aman untuk Web.
/// Di Android/iOS/desktop tetap memakai Isar (`payment_methods_screen.dart`).
export 'payment_methods_screen.dart'
    if (dart.library.js_interop) 'payment_methods_screen_web.dart';
