import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Status konektivitas aplikasi.
enum ConnectionStatus {
  /// Perangkat sedang terhubung ke jaringan.
  online,

  /// Tidak ada jaringan sama sekali.
  offline,

  /// Belum diketahui (pemeriksaan pertama belum selesai).
  unknown,
}

/// Memantau konektivitas perangkat dan memberi tahu bagian aplikasi lain
/// (terutama `SyncService`) saat online/offline berubah.
///
/// `connectivity_plus` hanya melaporkan jenis jaringan, bukan benar-benar
/// apakah internet dapat dijangkau. Karena itu kegagalan request tetap harus
/// ditangani oleh lapisan repository; nilai di sini dipakai untuk memutuskan
/// kapan sinkronisasi dicoba, bukan sebagai jaminan server dapat dihubungi.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  StreamController<ConnectionStatus>? _controller =
      StreamController<ConnectionStatus>.broadcast();

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  ConnectionStatus _status = ConnectionStatus.unknown;

  /// Status terakhir yang diketahui.
  ConnectionStatus get status => _status;

  /// `true` bila perangkat sedang memiliki jaringan.
  bool get isOnline => _status == ConnectionStatus.online;

  /// Aliran perubahan status. Nilai awal tidak dikirim; ambil [status] untuk
  /// keadaan saat ini.
  Stream<ConnectionStatus> get onStatusChange =>
      _controller?.stream ?? const Stream<ConnectionStatus>.empty();

  /// Mulai memantau. Aman dipanggil lebih dari sekali.
  Future<void> start() async {
    if (_subscription != null) return;

    try {
      _emit(_fromResults(await _connectivity.checkConnectivity()));
    } catch (error) {
      debugPrint('ConnectivityService.start gagal: $error');
    }

    try {
      _subscription = _connectivity.onConnectivityChanged.listen(
        (results) => _emit(_fromResults(results)),
        onError: (Object error) =>
            debugPrint('ConnectivityService.stream gagal: $error'),
      );
    } catch (error) {
      debugPrint('ConnectivityService.listen gagal: $error');
    }
  }

  /// Berhenti memantau dan menutup aliran.
  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    await _controller?.close();
    _controller = null;
  }

  ConnectionStatus _fromResults(List<ConnectivityResult> results) {
    if (results.isEmpty) return ConnectionStatus.offline;
    final connected =
        results.any((result) => result != ConnectivityResult.none);
    return connected ? ConnectionStatus.online : ConnectionStatus.offline;
  }

  void _emit(ConnectionStatus status) {
    final previous = _status;
    _status = status;
    final controller = _controller;
    if (previous != status && controller != null && !controller.isClosed) {
      controller.add(status);
    }
  }
}

/// Provider tunggal [ConnectivityService].
///
/// Pembuatan bersifat malas: pemantauan baru dimulai ketika ada bagian
/// aplikasi yang benar-benar membutuhkannya.
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  ref.onDispose(service.dispose);
  return service;
});

/// Status konektivitas reaktif untuk widget.
final connectionStatusProvider = StreamProvider<ConnectionStatus>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  final controller = StreamController<ConnectionStatus>();

  service.start().then((_) {
    if (controller.isClosed) return;
    controller.add(service.status);
  });

  final subscription = service.onStatusChange.listen(
    controller.add,
    onError: (Object error) =>
        debugPrint('connectionStatusProvider gagal: $error'),
  );

  ref.onDispose(() {
    subscription.cancel();
    controller.close();
  });

  return controller.stream;
});
