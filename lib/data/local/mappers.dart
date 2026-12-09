import '../../domain/models/addon.dart';
import '../../domain/models/address.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/service.dart';
import 'models/addon_isar.dart';
import 'models/address_isar.dart';
import 'models/booking_isar.dart';
import 'models/payment_method_isar.dart';
import 'models/service_isar.dart';
import 'models/time_slot_isar.dart';
import 'models/user_isar.dart';

/// Pemetaan dua arah antara model Isar (baris database) dan model domain
/// (freezed) yang dipakai lapisan UI.
///
/// Semua konversi sengaja dikumpulkan di satu berkas agar skema Isar tidak
/// bocor ke presenter/repository lain, dan agar mudah diuji tanpa database.

// ---------------------------------------------------------------------------
// Service
// ---------------------------------------------------------------------------

extension ServiceIsarMapper on ServiceIsar {
  Service toDomain() => Service(
        id: remoteId,
        name: name,
        description: description,
        basePrice: basePrice,
        iconPath: iconPath,
        isPopular: isPopular,
        estimatedDuration: estimatedDuration,
        details: details,
      );
}

extension ServiceToIsar on Service {
  ServiceIsar toIsar({DateTime? updatedAt}) => ServiceIsar(
        remoteId: id,
        name: name,
        description: description,
        basePrice: basePrice,
        iconPath: iconPath,
        isPopular: isPopular,
        estimatedDuration: estimatedDuration,
        details: details,
        category: _categoryOf(id),
        updatedAt: updatedAt ?? DateTime.now(),
      );
}

/// Kategori belum ada di model domain; diturunkan dari id layanan.
String _categoryOf(String serviceId) {
  switch (serviceId) {
    case 'general_cleaning':
    case 'deep_cleaning':
      return 'cleaning';
    case 'bathroom_kitchen':
      return 'area';
    case 'ac_cleaning':
      return 'appliance';
    default:
      return 'lainnya';
  }
}

// ---------------------------------------------------------------------------
// Addon
// ---------------------------------------------------------------------------

extension AddonIsarMapper on AddonIsar {
  Addon toDomain() => Addon(
        id: remoteId,
        name: name,
        description: description,
        price: price,
        iconPath: iconPath,
      );
}

extension AddonToIsar on Addon {
  AddonIsar toIsar({DateTime? updatedAt}) => AddonIsar(
        remoteId: id,
        name: name,
        description: description,
        price: price,
        iconPath: iconPath,
        updatedAt: updatedAt ?? DateTime.now(),
      );
}

// ---------------------------------------------------------------------------
// TimeSlot
// ---------------------------------------------------------------------------

extension TimeSlotIsarMapper on TimeSlotIsar {
  TimeSlot toDomain() => TimeSlot(
        id: remoteId,
        dateTime: dateTime,
        isAvailable: isAvailable,
      );
}

extension TimeSlotToIsar on TimeSlot {
  TimeSlotIsar toIsar({DateTime? updatedAt}) => TimeSlotIsar(
        remoteId: id,
        dateTime: dateTime,
        isAvailable: isAvailable,
        updatedAt: updatedAt ?? DateTime.now(),
      );
}

// ---------------------------------------------------------------------------
// Address (embedded)
// ---------------------------------------------------------------------------

/// Konversi `Address` domain ke baris tertanam. Catatan: `notes` dan
/// `labelType` belum punya kolom di [AddressIsar], sehingga tidak ikut
/// dipersistensikan.
extension AddressToIsar on Address {
  AddressIsar toIsar() => AddressIsar(
        id: id,
        label: label,
        street: street,
        city: city,
        province: province,
        postalCode: postalCode,
        lat: latitude,
        lng: longitude,
        isDefault: isDefault,
      );
}

extension AddressIsarMapper on AddressIsar {
  Address toDomain() => Address(
        id: id,
        label: label,
        street: street,
        city: city,
        province: province,
        postalCode: postalCode,
        latitude: lat,
        longitude: lng,
        isDefault: isDefault,
      );
}

// ---------------------------------------------------------------------------
// PaymentMethod (embedded)
// ---------------------------------------------------------------------------

extension PaymentMethodToIsar on PaymentMethod {
  PaymentMethodIsar toIsar() => when(
        ewallet: (id, name, description, iconPath, providers) => PaymentMethodIsar(
          id: id,
          name: name,
          description: description,
          iconPath: iconPath,
          type: ewalletType,
          providers: providers,
        ),
        virtualAccount: (id, name, description, iconPath, banks) => PaymentMethodIsar(
          id: id,
          name: name,
          description: description,
          iconPath: iconPath,
          type: virtualAccountType,
          banks: banks,
        ),
        qris: (id, name, description, iconPath) => PaymentMethodIsar(
          id: id,
          name: name,
          description: description,
          iconPath: iconPath,
          type: qrisType,
        ),
      );
}

extension PaymentMethodIsarMapper on PaymentMethodIsar {
  /// Mengembalikan `PaymentMethod` domain, atau `null` bila tipenya tidak
  /// dikenali (mis. data lama setelah perubahan skema).
  PaymentMethod? toDomain() {
    switch (type) {
      case ewalletType:
        return PaymentMethod.ewallet(
          id: id,
          name: name,
          description: description,
          iconPath: iconPath,
          providers: providers,
        );
      case virtualAccountType:
        return PaymentMethod.virtualAccount(
          id: id,
          name: name,
          description: description,
          iconPath: iconPath,
          banks: banks,
        );
      case qrisType:
        return PaymentMethod.qris(
          id: id,
          name: name,
          description: description,
          iconPath: iconPath,
        );
      default:
        return null;
    }
  }
}

// ---------------------------------------------------------------------------
// Booking
// ---------------------------------------------------------------------------

/// Pemetaan status booking antara string Isar dan sealed class domain.
abstract final class BookingStatusMapper {
  static const String draft = draftStatus;
  static const String confirmed = 'confirmed';
  static const String cleanerOnWay = 'cleaner_on_way';
  static const String inProgress = 'in_progress';
  static const String completed = 'completed';

  /// Status yang belum pernah dikonfirmasi server — draf lokal.
  static bool isDraft(String status) => status == draft;

  static String fromDomain(BookingStatus status) => status.when(
        confirmed: () => confirmed,
        cleanerOnWay: (_) => cleanerOnWay,
        inProgress: (_) => inProgress,
        completed: () => completed,
      );

  /// Status domain; draf lokal dipetakan ke `confirmed` agar UI tetap bisa
  /// menampilkan booking tanpa menunggu server.
  static BookingStatus toDomain(String status) {
    switch (status) {
      case cleanerOnWay:
        return const BookingStatus.cleanerOnWay(etaMinutes: 0);
      case inProgress:
        return const BookingStatus.inProgress(estimatedDuration: '');
      case completed:
        return const BookingStatus.completed();
      case confirmed:
      case draft:
      default:
        return const BookingStatus.confirmed();
    }
  }
}

extension BookingIsarMapper on BookingIsar {
  Booking toDomain({Cleaner? cleaner, List<Addon> addons = const <Addon>[]}) =>
      Booking(
        id: remoteId,
        serviceName: serviceName,
        placeType: placeType,
        placeSize: placeSize,
        scheduledAt: scheduledAt,
        totalPrice: totalPrice,
        status: BookingStatusMapper.toDomain(status),
        cleaner: cleaner ?? placeholderCleaner,
        checklist: const <ChecklistItem>[],
        addons: addons,
      );
}

/// Cleaner pengganti bila server belum mengirim data cleaner (draf lokal).
const Cleaner placeholderCleaner = Cleaner(
  id: '',
  name: '',
  rating: 0,
  jobsCompleted: 0,
  avatarUrl: '',
  isOnline: false,
);

extension BookingToIsar on Booking {
  BookingIsar toIsar({
    required List<int> addonIds,
    bool isSynced = true,
    DateTime? createdAt,
  }) =>
      BookingIsar(
        remoteId: id,
        serviceName: serviceName,
        placeType: placeType,
        placeSize: placeSize,
        scheduledAt: scheduledAt,
        totalPrice: totalPrice,
        status: BookingStatusMapper.fromDomain(status),
        cleanerName: cleaner.name,
        addonIds: addonIds,
        isSynced: isSynced,
        createdAt: createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );
}

// ---------------------------------------------------------------------------
// User
// ---------------------------------------------------------------------------

extension UserIsarMapper on UserIsar {
  /// Profil domain tanpa field yang tidak dipersistensikan (`location`,
  /// `rating`, `vouchers`) — nilai tersebut diisi pemanggil dari cache lain.
  List<Address> get domainAddresses =>
      addresses.map((address) => address.toDomain()).toList();

  List<PaymentMethod> get domainPaymentMethods => paymentMethods
      .map((method) => method.toDomain())
      .whereType<PaymentMethod>()
      .toList();
}
