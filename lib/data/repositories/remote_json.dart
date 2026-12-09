/// Pembacaan JSON dari backend yang bersifat defensif.
///
/// Backend proyek ini masih tiruan dan nama field bisa berbeda antar endpoint
/// (`basePrice` vs `base_price`). Helper di sini menerima beberapa kandidat
/// kunci sehingga perubahan kecil di server tidak membuat parsing gagal.
library;

/// Mengambil string dari [json] dengan kunci pertama yang terisi.
String readString(
  Map<dynamic, dynamic> json,
  List<String> keys, {
  String fallback = '',
}) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;
    final text = value.toString().trim();
    if (text.isNotEmpty) return text;
  }
  return fallback;
}

/// Mengambil angka bulat dari [json], termasuk bila dikirim sebagai string
/// atau `double`.
int readInt(Map<dynamic, dynamic> json, List<String> keys, {int fallback = 0}) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is num) return value.round();
    final parsed = int.tryParse(value.toString()) ??
        double.tryParse(value.toString())?.round();
    if (parsed != null) return parsed;
  }
  return fallback;
}

/// Mengambil angka desimal dari [json] (mis. koordinat); `0` bila tidak ada.
double readDouble(
  Map<dynamic, dynamic> json,
  List<String> keys, {
  double fallback = 0,
}) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;
    if (value is num) return value.toDouble();
    final parsed = double.tryParse(value.toString());
    if (parsed != null) return parsed;
  }
  return fallback;
}

/// Mengambil boolean dari [json]; angka dan string `"true"` diterima.
bool readBool(
  Map<dynamic, dynamic> json,
  List<String> keys, {
  bool fallback = false,
}) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = value.toString().toLowerCase();
    if (text == 'true' || text == '1' || text == 'yes') return true;
    if (text == 'false' || text == '0' || text == 'no') return false;
  }
  return fallback;
}

/// Mengambil daftar string dari [json].
List<String> readStringList(
  Map<dynamic, dynamic> json,
  List<String> keys, {
  List<String> fallback = const <String>[],
}) {
  for (final key in keys) {
    final value = json[key];
    if (value is List) {
      final items = value
          .map((item) => item?.toString().trim() ?? '')
          .where((item) => item.isNotEmpty)
          .toList();
      if (items.isNotEmpty) return items;
    }
  }
  return fallback;
}

/// Mengubah [data] respons menjadi daftar objek JSON.
///
/// Endpoint bisa membalas array langsung atau membungkusnya dalam `data`,
/// `items`, atau `results`.
List<Map<dynamic, dynamic>> readObjectList(Object? data) {
  if (data is List) {
    return data.whereType<Map>().map((item) => item).toList();
  }
  if (data is Map) {
    for (final key in const <String>['data', 'items', 'results', 'bookings']) {
      final nested = data[key];
      if (nested is List) {
        return nested.whereType<Map>().map((item) => item).toList();
      }
    }
    return <Map<dynamic, dynamic>>[data];
  }
  return const <Map<dynamic, dynamic>>[];
}

/// Mengubah [data] respons menjadi satu objek JSON (atau `null`).
Map<dynamic, dynamic>? readObject(Object? data) {
  if (data is Map) {
    final nested = data['data'];
    if (nested is Map) return nested;
    return data;
  }
  return null;
}

/// Membaca waktu ISO-8601; `null` bila tidak valid.
DateTime? readDateTime(
  Map<dynamic, dynamic> json,
  List<String> keys, {
  DateTime? fallback,
}) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;
    final parsed = DateTime.tryParse(value.toString());
    if (parsed != null) return parsed;
  }
  return fallback;
}
