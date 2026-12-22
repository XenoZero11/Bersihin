import 'package:freezed_annotation/freezed_annotation.dart';

part 'service.freezed.dart';

@freezed
abstract class Service with _$Service {
  const factory Service({
    required String id,
    required String name,
    required String description,
    required int basePrice, // in rupiah
    required String iconPath,
    required bool isPopular,
    required String estimatedDuration, // e.g., "2–3 hours"
    required String details, // full description
  }) = _Service;
}

const List<Service> kServices = [
  Service(
    id: 'general_cleaning',
    name: 'General Cleaning',
    description: 'Beres-beres harian',
    basePrice: 90000,
    iconPath: 'assets/icons/general_cleaning.svg',
    isPopular: true,
    estimatedDuration: '2–3 jam',
    details:
        'Cocok untuk perawatan rutin. Meliputi menyapu, mengepel, membersihkan debu, membuang sampah, dan mengelap kamar mandi.',
  ),
  Service(
    id: 'deep_cleaning',
    name: 'Deep Cleaning',
    description: 'Bersih menyeluruh & detail',
    basePrice: 180000,
    iconPath: 'assets/icons/deep_cleaning.svg',
    isPopular: true,
    estimatedDuration: '4–5 jam',
    details:
        'Pembersihan menyeluruh dari atas ke bawah. Mencakup semua tugas General Cleaning ditambah bagian dalam lemari, kulkas, oven, jendela, lis dinding, dan sikat ekstra.',
  ),
  Service(
    id: 'bathroom_kitchen',
    name: 'Bathroom & Kitchen',
    description: 'Area yang sering dipakai',
    basePrice: 90000,
    iconPath: 'assets/icons/bathroom_kitchen.svg',
    isPopular: true,
    estimatedDuration: '1,5–2 jam',
    details:
        'Pembersihan mendalam untuk area yang sering digunakan. Sikat keramik, bersihkan noda nat, poles perkakas, hilangkan lemak di dapur, dan bersihkan bagian luar peralatan.',
  ),
  Service(
    id: 'ac_cleaning',
    name: 'AC Cleaning',
    description: 'Udara segar dan sejuk',
    basePrice: 75000,
    iconPath: 'assets/icons/ac_cleaning.svg',
    isPopular: true,
    estimatedDuration: '1–1,5 jam per unit',
    details:
        'Membersihkan filter, kumparan pendingin, memeriksa saluran air, dan uji performa. Per unit indoor.',
  ),
];