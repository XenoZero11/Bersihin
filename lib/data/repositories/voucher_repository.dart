import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/currency.dart';
import '../../domain/models/voucher.dart';

/// Sumber voucher aplikasi.
///
/// Saat ini daftar voucher berasal dari seed lokal ([kSeedVouchers]) karena
/// backend promo belum tersedia. Semua aturan validasi tetap ditegakkan di sini,
/// jadi ketika API promo siap hanya [_load] yang perlu diubah.
class VoucherRepository {
  const VoucherRepository();

  Future<List<Voucher>> _load() async {
    // TODO(promo-api): ganti dengan GET /vouchers saat backend tersedia.
    return kSeedVouchers;
  }

  /// Voucher yang masih bisa dipakai untuk layanan [serviceId], diurutkan dari
  /// diskon terbesar. Voucher dengan minimal transaksi lebih tinggi tetap ikut
  /// ditampilkan supaya pengguna tahu target belanjanya.
  Future<List<Voucher>> fetchAvailable({int subtotal = 0, String? serviceId}) async {
    final vouchers = await _load();
    final usable = vouchers
        .where((v) => v.isUsable && v.appliesToService(serviceId))
        .toList();

    usable.sort((a, b) {
      final subtotalA = subtotal < a.minOrder ? a.minOrder : subtotal;
      final subtotalB = subtotal < b.minOrder ? b.minOrder : subtotal;
      final da = a.discountFor(subtotalA, serviceId: serviceId);
      final db = b.discountFor(subtotalB, serviceId: serviceId);
      if (db != da) return db.compareTo(da);
      // Voucher tanpa kedaluwarsa dianggap paling longgar.
      final expiryA = a.expiry ?? DateTime(9999);
      final expiryB = b.expiry ?? DateTime(9999);
      return expiryA.compareTo(expiryB);
    });
    return usable;
  }

  /// Mencari voucher berdasarkan kode, tanpa memedulikan huruf besar/kecil.
  Future<Voucher?> findByCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return null;
    final vouchers = await _load();
    for (final voucher in vouchers) {
      if (voucher.code.toUpperCase() == normalized) return voucher;
    }
    return null;
  }

  /// Memvalidasi kode promo terhadap [subtotal] dan layanan yang dipilih.
  ///
  /// Hasilnya selalu membawa pesan berbahasa Indonesia yang siap ditampilkan,
  /// baik saat berhasil maupun gagal.
  Future<VoucherValidation> validate(
    String code, {
    required int subtotal,
    String? serviceId,
  }) async {
    return checkCode(code, subtotal: subtotal, serviceId: serviceId);
  }

  /// Versi sinkron dari [validate].
  ///
  /// Dipakai `BookingFlowNotifier.setPromoCode` yang tidak boleh menunggu
  /// jaringan: data voucher sudah ada di memori, jadi validasi bisa langsung.
  VoucherValidation checkCode(
    String code, {
    required int subtotal,
    String? serviceId,
  }) {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      return VoucherValidation.invalid('Masukkan kode voucher terlebih dahulu.');
    }

    Voucher? match;
    for (final voucher in kSeedVouchers) {
      if (voucher.code.toUpperCase() == normalized) {
        match = voucher;
        break;
      }
    }
    if (match == null) {
      return VoucherValidation.invalid('Kode voucher "$normalized" tidak ditemukan.');
    }
    return checkVoucher(match, subtotal: subtotal, serviceId: serviceId);
  }

  /// Validasi objek voucher yang sudah diketahui — dipakai halaman daftar
  /// voucher sebelum tombol "Pakai" ditekan.
  VoucherValidation checkVoucher(
    Voucher voucher, {
    required int subtotal,
    String? serviceId,
  }) {
    if (!voucher.isActive) {
      return VoucherValidation.invalid(
        'Voucher "${voucher.code}" sudah tidak aktif.',
        voucher: voucher,
      );
    }
    if (voucher.isExpired) {
      return VoucherValidation.invalid(
        'Voucher "${voucher.code}" sudah kedaluwarsa.',
        voucher: voucher,
      );
    }
    if (voucher.isQuotaExhausted) {
      return VoucherValidation.invalid(
        'Kuota voucher "${voucher.code}" sudah habis.',
        voucher: voucher,
      );
    }
    if (!voucher.appliesToService(serviceId)) {
      return VoucherValidation.invalid(
        'Voucher "${voucher.code}" tidak berlaku untuk layanan ini.',
        voucher: voucher,
      );
    }
    if (subtotal <= 0) {
      return VoucherValidation.invalid(
        'Pilih layanan terlebih dahulu sebelum memakai voucher.',
        voucher: voucher,
      );
    }
    if (subtotal < voucher.minOrder) {
      final kurang = voucher.minOrder - subtotal;
      return VoucherValidation.invalid(
        'Minimal transaksi ${formatCurrency(voucher.minOrder)}. '
        'Tambah ${formatCurrency(kurang)} lagi untuk memakai voucher ini.',
        voucher: voucher,
      );
    }

    final discount = voucher.discountFor(subtotal, serviceId: serviceId);
    if (discount <= 0) {
      return VoucherValidation.invalid(
        'Voucher "${voucher.code}" tidak dapat dipakai untuk pesanan ini.',
        voucher: voucher,
      );
    }

    return VoucherValidation(
      isValid: true,
      voucher: voucher,
      discount: discount,
      message: 'Voucher "${voucher.code}" berhasil dipakai. '
          'Kamu hemat ${formatCurrency(discount)}.',
    );
  }
}

final voucherRepositoryProvider = Provider<VoucherRepository>((ref) {
  return const VoucherRepository();
});
