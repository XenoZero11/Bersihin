import 'package:dio/dio.dart';

/// Kesalahan API yang sudah dinormalisasi, siap ditampilkan ke pengguna.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.code = ApiErrorCode.unknown,
    this.statusCode,
    this.isNetworkError = false,
    this.cause,
  });

  /// Pesan siap tampil (bahasa Indonesia bila memungkinkan).
  final String message;

  /// Kode kesalahan yang stabil untuk dipakai di layer UI/logic.
  final ApiErrorCode code;

  /// Status HTTP bila ada.
  final int? statusCode;

  final bool isNetworkError;

  /// Exception asli (mis. [DioException]) untuk kebutuhan logging.
  final Object? cause;

  bool get isUnauthorized => statusCode == 401 || code == ApiErrorCode.unauthorized;

  /// Menerjemahkan [DioException] menjadi [ApiException].
  factory ApiException.fromDio(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final body = response?.data;

    String? serverMessage;
    String? serverCode;
    if (body is Map) {
      final map = body.cast<Object?, Object?>();
      final errorPayload = map['error'];
      if (errorPayload is Map) {
        final errorMap = errorPayload.cast<Object?, Object?>();
        serverMessage = _asString(errorMap['message']);
        serverCode = _asString(errorMap['code']);
      }
      serverMessage ??= _asString(map['message']);
      serverCode ??= _asString(map['code']);
    } else if (body is String && body.isNotEmpty) {
      serverMessage = body;
    }

    final type = error.type;
    final isNetwork = type == DioExceptionType.connectionError ||
        type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.transformTimeout;

    return ApiException(
      message: serverMessage ?? _fallbackMessage(type, statusCode),
      code: _codeFromStatus(statusCode, serverCode),
      statusCode: statusCode,
      isNetworkError: isNetwork || statusCode == null,
      cause: error,
    );
  }

  static String? _asString(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static ApiErrorCode _codeFromStatus(int? statusCode, String? serverCode) {
    switch (statusCode) {
      case 400:
      case 422:
        return ApiErrorCode.badRequest;
      case 401:
        return ApiErrorCode.unauthorized;
      case 403:
        return ApiErrorCode.forbidden;
      case 404:
        return ApiErrorCode.notFound;
      case 409:
        return ApiErrorCode.conflict;
      case 429:
        return ApiErrorCode.tooManyRequests;
      default:
        if (statusCode != null && statusCode >= 500) {
          return ApiErrorCode.server;
        }
        if (serverCode != null && serverCode.toLowerCase().contains('token')) {
          return ApiErrorCode.unauthorized;
        }
        return ApiErrorCode.unknown;
    }
  }

  static String _fallbackMessage(DioExceptionType type, int? statusCode) {
    switch (type) {
      case DioExceptionType.cancel:
        return 'Permintaan dibatalkan.';
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'Koneksi ke server terlalu lama. Coba lagi.';
      case DioExceptionType.connectionError:
        return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
      case DioExceptionType.badCertificate:
        return 'Sertifikat server tidak valid.';
      case DioExceptionType.badResponse:
        return statusCode == 401
            ? 'Sesi Anda telah berakhir. Silakan masuk kembali.'
            : 'Permintaan gagal diproses (kode $statusCode).';
      case DioExceptionType.unknown:
        return 'Terjadi kesalahan tak terduga. Coba lagi.';
    }
  }

  @override
  String toString() => 'ApiException($code, $statusCode): $message';
}

enum ApiErrorCode {
  unknown,
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  tooManyRequests,
  server,
  parsing,
}
