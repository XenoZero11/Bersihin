import 'package:flutter/services.dart';

/// Pembungkus tipis [HapticFeedback] agar getaran konsisten di seluruh app
/// dan mudah diganti/dites bila perlu.
class Haptics {
  const Haptics._();

  /// Getaran halus untuk ketukan/select (mis. memilih opsi).
  static Future<void> tap() => HapticFeedback.selectionClick();

  /// Getaran ringan untuk aksi sekunder.
  static Future<void> light() => HapticFeedback.lightImpact();

  /// Getaran lebih terasa untuk aksi utama (lanjut, bayar).
  static Future<void> medium() => HapticFeedback.mediumImpact();
}
