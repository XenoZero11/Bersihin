/// Alamat tersimpan milik pengguna.
///
/// Sengaja ditulis sebagai kelas immutable biasa (tanpa freezed / codegen)
/// supaya dapat diimpor oleh `booking_provider.dart`, repository, maupun
/// layer Isar tanpa ikut campur dalam satu pass `build_runner`.
///
/// Catatan lapisan: `AddressIsar` (milik layer data) adalah baris persistensi
/// dengan kolom `id, label, street, city, province, postalCode, lat, lng,
/// isDefault`. Konversi antara keduanya dilakukan di layer data/presentation,
/// bukan di dalam kelas ini.
library;

/// Jenis label alamat yang dikenali UI.
enum AddressLabelType {
  home('Rumah'),
  office('Kantor'),
  custom('Lainnya');

  const AddressLabelType(this.displayName);

  /// Label bahasa Indonesia untuk ditampilkan di UI.
  final String displayName;

  /// Parsing toleran dari label bebas ("Home", "Kantor", "Office", ...).
  static AddressLabelType fromLabel(String? raw) {
    final value = (raw ?? '').trim().toLowerCase();
    if (value == 'home' || value == 'rumah') return AddressLabelType.home;
    if (value == 'office' || value == 'kantor' || value == 'work') {
      return AddressLabelType.office;
    }
    return AddressLabelType.custom;
  }
}

/// Titik koordinat sederhana (pengganti LatLng dari google_maps_flutter agar
/// model domain tidak bergantung pada paket peta).
class AddressCoordinate {
  const AddressCoordinate(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  bool get isValid =>
      latitude >= -90 && latitude <= 90 && longitude >= -180 && longitude <= 180;

  @override
  String toString() =>
      'AddressCoordinate(${latitude.toStringAsFixed(5)}, '
      '${longitude.toStringAsFixed(5)})';

  @override
  bool operator ==(Object other) =>
      other is AddressCoordinate &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  Map<String, dynamic> toJson() => {'lat': latitude, 'lng': longitude};

  static AddressCoordinate fromJson(Map<String, dynamic> json) =>
      AddressCoordinate(
        (json['lat'] as num?)?.toDouble() ?? 0,
        (json['lng'] as num?)?.toDouble() ?? 0,
      );
}

/// Alamat lengkap yang bisa dipilih pada alur booking.
class Address {
  const Address({
    required this.id,
    required this.label,
    required this.street,
    required this.city,
    this.province = '',
    this.postalCode = '',
    this.latitude = 0,
    this.longitude = 0,
    this.notes = '',
    this.isDefault = false,
    this.labelType,
  });

  /// Alamat kosong untuk dipakai sebagai nilai awal form.
  const Address.empty()
      : id = '',
        label = '',
        street = '',
        city = '',
        province = '',
        postalCode = '',
        latitude = 0,
        longitude = 0,
        notes = '',
        isDefault = false,
        labelType = AddressLabelType.custom;

  final String id;

  /// Label pendek: "Rumah", "Kantor", atau nama custom.
  final String label;

  final String street;
  final String city;
  final String province;
  final String postalCode;

  final double latitude;
  final double longitude;

  /// Patokan tambahan untuk cleaner, mis. "Pagar hijau sebelah warung".
  final String notes;

  final bool isDefault;

  final AddressLabelType? labelType;

  /// Alias koordinat dipakai saat berinteraksi dengan API peta.
  double get lat => latitude;
  double get lng => longitude;

  bool get hasCoordinate => latitude != 0 || longitude != 0;

  AddressCoordinate? get coordinate =>
      hasCoordinate ? AddressCoordinate(latitude, longitude) : null;

  /// Alamat satu baris untuk ringkasan di kartu/checkout.
  String get fullAddress {
    final parts = <String>[
      street,
      city,
      province,
      postalCode,
    ].where((part) => part.trim().isNotEmpty).toList();
    return parts.join(', ');
  }

  /// Inisial label untuk avatar bulat ("R" untuk Rumah).
  String get initial => label.trim().isEmpty ? '?' : label.trim()[0].toUpperCase();

  AddressLabelType get resolvedLabelType =>
      labelType ?? AddressLabelType.fromLabel(label);

  Address copyWith({
    String? id,
    String? label,
    String? street,
    String? city,
    String? province,
    String? postalCode,
    double? latitude,
    double? longitude,
    String? notes,
    bool? isDefault,
    AddressLabelType? labelType,
  }) {
    return Address(
      id: id ?? this.id,
      label: label ?? this.label,
      street: street ?? this.street,
      city: city ?? this.city,
      province: province ?? this.province,
      postalCode: postalCode ?? this.postalCode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      notes: notes ?? this.notes,
      isDefault: isDefault ?? this.isDefault,
      labelType: labelType ?? this.labelType,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'street': street,
        'city': city,
        'province': province,
        'postalCode': postalCode,
        'lat': latitude,
        'lng': longitude,
        'notes': notes,
        'isDefault': isDefault,
        'labelType': resolvedLabelType.name,
      };

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      street: json['street'] as String? ?? '',
      city: json['city'] as String? ?? '',
      province: json['province'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
      latitude: (json['lat'] as num?)?.toDouble() ?? 0,
      longitude: (json['lng'] as num?)?.toDouble() ?? 0,
      notes: json['notes'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
      labelType: AddressLabelType.values.firstWhere(
        (type) => type.name == json['labelType'],
        orElse: () => AddressLabelType.fromLabel(json['label'] as String?),
      ),
    );
  }

  @override
  String toString() => 'Address($id, $label, $fullAddress)';

  @override
  bool operator ==(Object other) =>
      other is Address &&
      other.id == id &&
      other.label == label &&
      other.street == street &&
      other.city == city &&
      other.province == province &&
      other.postalCode == postalCode &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.notes == notes &&
      other.isDefault == isDefault;

  @override
  int get hashCode => Object.hash(
        id,
        label,
        street,
        city,
        province,
        postalCode,
        latitude,
        longitude,
        notes,
        isDefault,
      );
}

/// Data awal alamat (dipakai repository in-memory sebelum Isar siap).
const List<Address> kSeedAddresses = [
  Address(
    id: 'addr_home',
    label: 'Rumah',
    street: 'Jl. Bandongan No. 12',
    city: 'Magelang',
    province: 'Jawa Tengah',
    postalCode: '56151',
    latitude: -7.4708,
    longitude: 110.2181,
    notes: 'Pagar hijau, sebelah warung Bu Sri',
    isDefault: true,
    labelType: AddressLabelType.home,
  ),
  Address(
    id: 'addr_office',
    label: 'Kantor',
    street: 'Jl. Jenderal Sudirman No. 45, Lantai 3',
    city: 'Magelang',
    province: 'Jawa Tengah',
    postalCode: '56113',
    latitude: -7.4797,
    longitude: 110.2177,
    labelType: AddressLabelType.office,
  ),
];
