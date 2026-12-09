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
    description: 'Everyday tidy-up',
    basePrice: 90000,
    iconPath: 'assets/icons/general_cleaning.svg',
    isPopular: true,
    estimatedDuration: '2–3 hours',
    details: 'Perfect for regular maintenance. Includes sweeping, mopping, dusting, trash removal, and bathroom wipe-down.',
  ),
  Service(
    id: 'deep_cleaning',
    name: 'Deep Cleaning',
    description: 'Thorough & detailed',
    basePrice: 180000,
    iconPath: 'assets/icons/deep_cleaning.svg',
    isPopular: true,
    estimatedDuration: '4–5 hours',
    details: 'Comprehensive top-to-bottom clean. Includes all General Cleaning tasks plus inside cabinets, fridge, oven, windows, baseboards, and deep scrubbing.',
  ),
  Service(
    id: 'bathroom_kitchen',
    name: 'Bathroom & Kitchen',
    description: 'Extra care areas',
    basePrice: 90000,
    iconPath: 'assets/icons/bathroom_kitchen.svg',
    isPopular: true,
    estimatedDuration: '1.5–2 hours',
    details: 'Focused deep clean for high-use areas. Tile scrubbing, grout cleaning, fixture polishing, degreasing kitchen surfaces, appliance exterior cleaning.',
  ),
  Service(
    id: 'ac_cleaning',
    name: 'AC Cleaning',
    description: 'Fresh, cool air',
    basePrice: 75000,
    iconPath: 'assets/icons/ac_cleaning.svg',
    isPopular: true,
    estimatedDuration: '1–1.5 hours per unit',
    details: 'Filter cleaning, coil cleaning, drainage check, and performance test. Per indoor unit.',
  ),
];