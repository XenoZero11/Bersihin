import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/token_storage.dart';
import 'api_exception.dart';

/// Basis URL API. Ganti saat backend sungguhan tersedia (atau lewat
/// `--dart-define=API_BASE_URL=...`).
const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://api.bersihin.example.com/v1',
);

/// Path endpoint refresh token pada backend.
const String refreshTokenPath = '/auth/refresh';

/// Klien HTTP tunggal untuk seluruh aplikasi.
///
/// Tanggung jawab:
/// * menyisipkan `Authorization: Bearer <access_token>` dari secure storage,
/// * menyegarkan token otomatis saat server membalas 401 lalu mengulang
///   permintaan satu kali,
/// * menormalkan [DioException] menjadi [ApiException].
class ApiClient {
  ApiClient({
    required TokenStorage tokenStorage,
    Dio? dio,
    Dio? refreshDio,
    this.onUnauthorized,
  })  : _tokenStorage = tokenStorage,
        _dio = dio ?? Dio(),
        _refreshDio = refreshDio ?? Dio() {
    _dio.options = _dio.options.copyWith(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      // 4xx/5xx ditangani sendiri agar pesan error dari server bisa dibaca.
      validateStatus: (status) => status != null && status < 400,
    );
    _dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: _attachAccessToken,
        onError: _refreshAndRetry,
      ),
    );
    _refreshDio.options = _refreshDio.options.copyWith(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      validateStatus: (status) => status != null && status < 400,
    );
  }

  final Dio _dio;
  final Dio _refreshDio;
  final TokenStorage _tokenStorage;

  /// Dipanggil ketika refresh token gagal / tidak tersedia sehingga sesi
  /// dianggap berakhir.
  final Future<void> Function()? onUnauthorized;

  /// Dipakai untuk memastikan hanya satu proses refresh berjalan sekaligus.
  Future<String?>? _refreshInFlight;

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _send<T>(
        () => _dio.get<T>(
          path,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        ),
      );

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _send<T>(
        () => _dio.post<T>(
          path,
          data: data,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        ),
      );

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _send<T>(
        () => _dio.put<T>(
          path,
          data: data,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        ),
      );

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _send<T>(
        () => _dio.patch<T>(
          path,
          data: data,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        ),
      );

  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _send<T>(
        () => _dio.delete<T>(
          path,
          data: data,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        ),
      );

  /// Menjalankan permintaan dan menerjemahkan kegagalan menjadi
  /// [ApiException].
  Future<Response<T>> _send<T>(Future<Response<T>> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> _attachAccessToken(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final accessToken = await _tokenStorage.readAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  Future<void> _refreshAndRetry(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final request = error.requestOptions;
    final alreadyRetried = request.extra[retryFlagKey] == true;
    final isUnauthorized = error.response?.statusCode == 401;

    if (!isUnauthorized || alreadyRetried || request.path == refreshTokenPath) {
      handler.next(error);
      return;
    }

    final newToken = await _refreshAccessToken();
    if (newToken == null) {
      handler.next(error);
      return;
    }

    try {
      final retried = await _retryRequest(request, newToken);
      handler.resolve(retried);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// Menukar refresh token dengan access token baru.
  ///
  /// Mengembalikan `null` bila tidak ada refresh token atau server menolak.
  Future<String?> _refreshAccessToken() {
    return _refreshInFlight ??= _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  Future<String?> _performRefresh() async {
    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _handleUnauthorized();
      return null;
    }

    try {
      final response = await _refreshDio.post<dynamic>(
        refreshTokenPath,
        data: {'refresh_token': refreshToken},
      );
      final data = _asMap(response.data);
      final accessToken = data?['access_token']?.toString();
      if (accessToken == null || accessToken.isEmpty) {
        await _handleUnauthorized();
        return null;
      }
      await _tokenStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: data?['refresh_token']?.toString(),
      );
      return accessToken;
    } on DioException catch (error) {
      debugPrint('Refresh token gagal: ${error.type} ${error.response?.statusCode}');
      await _handleUnauthorized();
      return null;
    }
  }

  Future<Response<dynamic>> _retryRequest(
    RequestOptions request,
    String accessToken,
  ) {
    final headers = Map<String, dynamic>.from(request.headers)
      ..['Authorization'] = 'Bearer $accessToken'
      ..remove('content-length');
    return _dio.fetch<dynamic>(
      request.copyWith(
        headers: headers,
        extra: {...request.extra, retryFlagKey: true},
      ),
    );
  }

  Future<void> _handleUnauthorized() async {
    await _tokenStorage.clear();
    final callback = onUnauthorized;
    if (callback != null) {
      await callback();
    }
  }

  static Map<String, dynamic>? _asMap(Object? body) {
    if (body is Map) {
      return body.map((key, value) => MapEntry(key.toString(), value));
    }
    return null;
  }
}

/// Penanda pada [RequestOptions.extra] bahwa permintaan sudah diulang sekali
/// setelah refresh token.
const String retryFlagKey = 'retried_after_refresh';

/// Provider untuk [ApiClient] tunggal.
///
/// `signOut` di [onUnauthorized] dipasang lewat dependensi terpisah agar tidak
/// terjadi siklus impor antara lapisan api dan auth.
final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(tokenStorage: ref.watch(tokenStorageProvider));
  ref.onDispose(client.dio.close);
  return client;
});
