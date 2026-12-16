import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/maps_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/address.dart';
import '../../../domain/providers/address_provider.dart';
import '../../../domain/providers/booking_provider.dart';

/// Layar pemilih alamat: cari tempat, pakai lokasi saat ini, lihat peta,
/// lalu simpan sebagai alamat berlabel (Rumah / Kantor / Lainnya).
///
/// Layar ini dipakai dari dua tempat:
/// * [extra] berupa [Address] -> mode ubah alamat tersimpan.
/// * [extra] bernilai `true` -> mode "pilih untuk pesanan" (hasil di-pop
///   sebagai [Address] dan otomatis dipakai [BookingFlowNotifier]).
class AddressPickerScreen extends ConsumerStatefulWidget {
  const AddressPickerScreen({super.key, this.existing, this.pickOnly = false});

  final Address? existing;
  final bool pickOnly;

  static const routeName = '/address-picker';

  @override
  ConsumerState<AddressPickerScreen> createState() => _AddressPickerScreenState();
}

class _AddressPickerScreenState extends ConsumerState<AddressPickerScreen> {
  final _searchController = TextEditingController();
  final _streetController = TextEditingController();
  final _labelController = TextEditingController();
  final _notesController = TextEditingController();
  GoogleMapController? _mapController;

  Timer? _debounce;
  bool _searching = false;
  bool _locating = false;
  String? _searchMessage;
  List<_PlaceSuggestion> _suggestions = const [];

  AddressLabelType _labelType = AddressLabelType.home;
  double _latitude = 0;
  double _longitude = 0;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _labelType = existing.resolvedLabelType;
      _labelController.text = _labelType == AddressLabelType.custom
          ? existing.label
          : '';
      _streetController.text = existing.street;
      _notesController.text = existing.notes;
      _latitude = existing.latitude;
      _longitude = existing.longitude;
      _searchController.text = existing.label;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _streetController.dispose();
    _labelController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool get _hasCoordinate => _latitude != 0 || _longitude != 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.existing != null;

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        backgroundColor: AppTheme.cardOf(context),
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text(
          isEditing
              ? 'Ubah Alamat'
              : widget.pickOnly
                  ? 'Pilih Alamat'
                  : 'Tambah Alamat',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _buildSearchField(theme),
          const SizedBox(height: 8),
          _buildCurrentLocationButton(theme),
          if (_suggestions.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildSuggestions(theme),
          ],
          if (_searchMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _searchMessage!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondaryOf(context),
              ),
            ),
          ],
          const SizedBox(height: 20),
          _buildMapPreview(theme),
          const SizedBox(height: 20),
          Text(
            'Detail alamat',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _streetController,
            textInputAction: TextInputAction.next,
            maxLines: 2,
            minLines: 1,
            decoration: InputDecoration(
              hintText: 'Nama jalan, nomor rumah, kelurahan',
              prefixIcon: const Icon(Icons.map_outlined, size: 20),
              filled: true,
              fillColor: AppTheme.cardOf(context),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppTheme.dividerOf(context)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppTheme.dividerOf(context)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Simpan sebagai',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final type in AddressLabelType.values)
                ChoiceChip(
                  label: Text(type.displayName),
                  avatar: Icon(_iconFor(type), size: 18),
                  selected: _labelType == type,
                  onSelected: (_) => setState(() => _labelType = type),
                ),
            ],
          ),
          if (_labelType == AddressLabelType.custom) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _labelController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: 'Nama label, misal "Kos Kak Rina"',
                prefixIcon: const Icon(Icons.label_outline, size: 20),
                filled: true,
                fillColor: AppTheme.cardOf(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppTheme.dividerOf(context)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppTheme.dividerOf(context)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            maxLines: 3,
            minLines: 1,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: 'Catatan untuk mitra, misal "Pagar hijau, rumah ke-2"',
              prefixIcon: const Icon(Icons.sticky_note_2_outlined, size: 20),
              filled: true,
              fillColor: AppTheme.cardOf(context),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppTheme.dividerOf(context)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppTheme.dividerOf(context)),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      widget.pickOnly ? 'Pakai Alamat Ini' : 'Simpan Alamat',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  bool _saving = false;

  Widget _buildSearchField(ThemeData theme) {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onSubmitted: (value) => _search(value),
      onChanged: (value) {
        _debounce?.cancel();
        _debounce = Timer(
          const Duration(milliseconds: 600),
          () => _search(value),
        );
      },
      decoration: InputDecoration(
        hintText: 'Cari alamat, gedung, atau jalan',
        filled: true,
        fillColor: AppTheme.cardOf(context),
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searching
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _suggestions = const [];
                    _searchMessage = null;
                  });
                },
              ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppTheme.dividerOf(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppTheme.dividerOf(context)),
        ),
      ),
    );
  }

  Widget _buildCurrentLocationButton(ThemeData theme) {
    return InkWell(
      onTap: _locating ? null : _useCurrentLocation,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.primaryOf(context).withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              _locating ? Icons.autorenew : Icons.my_location,
              size: 20,
              color: AppTheme.primaryOf(context),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _locating
                    ? 'Mendeteksi lokasi Anda...'
                    : 'Gunakan lokasi saat ini',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.primaryOf(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (_hasCoordinate)
              Icon(
                Icons.check_circle,
                size: 18,
                color: AppTheme.primaryOf(context),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestions(ThemeData theme) {
    // Memakai `Material` (bukan `Container` berwarna) supaya ListTile bisa
    // melukis background & ripple pada ancestor Material yang sama; selain
    // rapi secara visual, Flutter juga melempar assertion bila ListTile
    // berada di dalam wadah berwarna non-Material.
    return Material(
      color: AppTheme.cardOf(context),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppTheme.dividerOf(context)),
      ),
      child: Column(
        children: [
          for (final suggestion in _suggestions)
            ListTile(
              dense: true,
              leading: Icon(
                Icons.place_outlined,
                size: 20,
                color: AppTheme.primaryOf(context),
              ),
              title: Text(
                suggestion.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: suggestion.subtitle.isEmpty
                  ? null
                  : Text(
                      suggestion.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryOf(context),
                      ),
                    ),
              onTap: () => _applySuggestion(suggestion),
            ),
        ],
      ),
    );
  }

  Widget _buildMapPreview(ThemeData theme) {
    // `GoogleMap` tidak boleh dibuat tanpa kunci API: SDK Maps melempar
    // IllegalStateException di thread native dan mematikan proses, sehingga
    // error-nya tidak bisa ditangkap Dart. Tanpa kunci, tampilkan placeholder.
    final canShowMap = _hasCoordinate && MapsConfig.isConfigured;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 200,
        child: canShowMap
            ? GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(_latitude, _longitude),
                  zoom: 16,
                ),
                onMapCreated: (controller) => _mapController = controller,
                markers: {
                  Marker(
                    markerId: const MarkerId('selected'),
                    position: LatLng(_latitude, _longitude),
                    infoWindow: const InfoWindow(title: 'Lokasi dipilih'),
                  ),
                },
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
              )
            : Container(
                color: AppTheme.cardOf(context),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.map_outlined,
                      size: 40,
                      color: AppTheme.textSecondaryOf(context),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _hasCoordinate
                          ? 'Koordinat tersimpan'
                          : 'Pilih lokasi untuk melihat peta',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryOf(context),
                      ),
                    ),
                    if (_hasCoordinate) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${_latitude.toStringAsFixed(5)}, '
                        '${_longitude.toStringAsFixed(5)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondaryOf(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  IconData _iconFor(AddressLabelType type) {
    switch (type) {
      case AddressLabelType.home:
        return Icons.home_outlined;
      case AddressLabelType.office:
        return Icons.work_outline;
      case AddressLabelType.custom:
        return Icons.place_outlined;
    }
  }

  // ---------------------------------------------------------------------------
  // Pencarian & lokasi
  // ---------------------------------------------------------------------------

  Future<void> _search(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.length < 3) {
      setState(() {
        _suggestions = const [];
        _searchMessage = 'Ketik minimal 3 karakter untuk mencari alamat.';
      });
      return;
    }

    setState(() {
      _searching = true;
      _searchMessage = null;
    });

    List<_PlaceSuggestion> results = const [];
    try {
      await setLocaleIdentifier('id_ID');
      final locations = await locationFromAddress(query);

      results = <_PlaceSuggestion>[];
      for (var index = 0; index < locations.length; index++) {
        final location = locations[index];
        final resolved = await _reverseGeocode(
          location.latitude,
          location.longitude,
        );
        final parts = (resolved ?? query)
            .split(',')
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty)
            .toList();
        final title = parts.isEmpty ? query : parts.first;
        final subtitle = parts.length > 1 ? parts.skip(1).join(', ') : '';

        results.add(
          _PlaceSuggestion(
            title: title,
            subtitle: subtitle,
            latitude: location.latitude,
            longitude: location.longitude,
          ),
        );
      }
    } on PlatformException {
      results = const [];
    } catch (_) {
      results = const [];
    }

    if (!mounted) return;
    setState(() {
      _searching = false;
      _suggestions = results.take(5).toList();
      _searchMessage = _suggestions.isEmpty
          ? 'Alamat tidak ditemukan. Coba kata kunci lain atau pakai lokasi saat ini.'
          : null;
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _snack('Aktifkan GPS/lokasi perangkat untuk memakai fitur ini.');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _snack('Izin lokasi diperlukan untuk mengambil alamat Anda.');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
      if (_hasCoordinate) {
        await _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(LatLng(_latitude, _longitude), 16),
        );
      }

      final street = await _reverseGeocode(position.latitude, position.longitude);
      if (!mounted) return;
      if (street != null && street.isNotEmpty) {
        setState(() {
          _streetController.text = street;
        });
      }
    } catch (_) {
      _snack('Gagal mendeteksi lokasi. Coba lagi atau cari alamat manual.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<String?> _reverseGeocode(double latitude, double longitude) async {
    try {
      await setLocaleIdentifier('id_ID');
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return null;
      final placemark = placemarks.first;
      final parts = [
        placemark.thoroughfare,
        placemark.subLocality,
        placemark.locality,
        placemark.subAdministrativeArea,
        placemark.administrativeArea,
      ]
          .whereType<String>()
          .where((part) => part.trim().isNotEmpty)
          .toList();
      return parts.join(', ');
    } catch (_) {
      return null;
    }
  }

  Future<void> _applySuggestion(_PlaceSuggestion suggestion) async {
    setState(() {
      _searchController.text = suggestion.title;
      _streetController.text = suggestion.subtitle.isEmpty
          ? suggestion.title
          : '${suggestion.title}, ${suggestion.subtitle}';
      _latitude = suggestion.latitude;
      _longitude = suggestion.longitude;
      _suggestions = const [];
      _searchMessage = null;
    });
    await _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(suggestion.latitude, suggestion.longitude),
        16,
      ),
    );
  }

  Future<void> _save() async {
    final street = _streetController.text.trim();
    if (street.isEmpty) {
      _snack('Alamat belum diisi. Cari alamat atau isi kolom detail.');
      return;
    }

    final defaultLabel = _labelType.displayName;
    final label = _labelType == AddressLabelType.custom
        ? (_labelController.text.trim().isEmpty
            ? defaultLabel
            : _labelController.text.trim())
        : defaultLabel;

    setState(() => _saving = true);

    final candidate = Address(
      id: widget.existing?.id ?? '',
      label: label,
      street: street,
      city: _cityFrom(street),
      latitude: _latitude,
      longitude: _longitude,
      notes: _notesController.text.trim(),
      isDefault: widget.existing?.isDefault ?? false,
      labelType: _labelType,
    );

    final saved = await ref.read(addressListProvider.notifier).save(candidate);

    if (widget.pickOnly) {
      ref.read(bookingFlowProvider.notifier).selectAddress(saved);
    }

    if (!mounted) return;
    setState(() => _saving = false);
    if (widget.pickOnly) {
      if (context.canPop()) {
        context.pop(saved);
      } else {
        context.go('/services');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.existing == null
                ? 'Alamat berhasil disimpan'
                : 'Alamat berhasil diperbarui',
          ),
        ),
      );
      context.pop();
    }
  }

  String _cityFrom(String street) {
    final segments = street.split(',');
    if (segments.length > 1) return segments[1].trim();
    return widget.existing?.city ?? 'Magelang';
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _PlaceSuggestion {
  const _PlaceSuggestion({
    required this.title,
    required this.subtitle,
    required this.latitude,
    required this.longitude,
  });

  final String title;
  final String subtitle;
  final double latitude;
  final double longitude;
}
