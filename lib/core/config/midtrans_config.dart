/// Midtrans configuration (SANDBOX).
///
/// The values below are **placeholders**. Replace them with the keys from
/// <https://dashboard.sandbox.midtrans.com/settings/access-keys> before the
/// first real transaction; they can also be injected at build time without
/// touching the code:
///
/// ```sh
/// flutter run \
///   --dart-define=MIDTRANS_CLIENT_KEY=SB-Mid-client-xxxx \
///   --dart-define=MIDTRANS_MERCHANT_ID=G123456789 \
///   --dart-define=MIDTRANS_BASE_URL=https://api.sandbox.midtrans.com
/// ```
///
/// ## Where each key may live
///
/// | Key | Safe in the app? | Used by |
/// | --- | --- | --- |
/// | Client key (`SB-Mid-client-...`) | yes — it is public by design | Snap.js, mobile SDKs, `/snap/v1/transactions` |
/// | Merchant ID (`G...`, `M...`) | yes | Snap.js, receipts |
/// | **Server key** (`SB-Mid-server-...`) | **NO** | `/v2/*` API calls and webhook signature checks — must stay on the backend |
///
/// Anything the app calls directly (the Snap endpoint below) only needs the
/// client key. The `/v2/{orderId}/status` endpoint requires HTTP Basic auth
/// with the *server* key, so in production [MidtransConfig.enableDirectApi]
/// must stay `false` and the status must be read from
/// `GET {apiBaseUrl}/api/payments/{orderId}` (our backend proxy) instead.
/// See `docs/midtrans_webhook.md`.
class MidtransConfig {
  const MidtransConfig({
    required this.clientKey,
    required this.merchantId,
    required this.serverKey,
    required this.snapBaseUrl,
    required this.apiBaseUrl,
    this.proxyBaseUrl = defaultProxyBaseUrl,
    this.isProduction = false,
    this.enableDirectApi = false,
    this.snapScriptUrl = 'https://app.sandbox.midtrans.com/snap/snap.js',
  });

  /// SANDBOX client key. Public: ships inside the binary, like Stripe's
  /// publishable key.
  final String clientKey;

  /// SANDBOX merchant ID (`G` + digits for sandbox, `M` + digits in prod).
  final String merchantId;

  /// SANDBOX server key. **Never** use it from the Flutter app in
  /// production — it is only read here by the debug-only direct API path and
  /// by the webhook signature helper that documents the backend contract.
  final String serverKey;

  /// `https://api.sandbox.midtrans.com` (Snap: `POST /snap/v1/transactions`).
  final String snapBaseUrl;

  /// `https://api.sandbox.midtrans.com` (Core API: `GET /v2/{orderId}/status`).
  final String apiBaseUrl;

  /// Bersihin backend. Holds the server key and answers
  /// `GET {proxyBaseUrl}/payments/midtrans/{orderId}/status` with the
  /// Midtrans JSON shape. Used whenever [enableDirectApi] is `false`.
  final String proxyBaseUrl;

  final bool isProduction;

  /// Allows the app to call the Core API with the server key. Debug builds of
  /// a local prototype only; the production path goes through our backend.
  final bool enableDirectApi;

  /// Hosted Snap.js bundle, used when the payment page is rendered by the
  /// WebView instead of the native redirect URL.
  final String snapScriptUrl;

  /// The hosted Snap page for a token.
  String snapRedirectUrl(String token) =>
      'https://app.sandbox.midtrans.com/snap/v2/vtweb/$token';

  /// Default backend base URL; the same host as `API_BASE_URL`.
  static const String defaultProxyBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.bersihin.example.com/v1',
  );

  /// Default sandbox configuration. Replace the placeholder keys with the ones
  /// from the Midtrans sandbox dashboard, or pass them with `--dart-define`.
  static const MidtransConfig sandbox = MidtransConfig(
    clientKey: String.fromEnvironment(
      'MIDTRANS_CLIENT_KEY',
      defaultValue: 'SB-Mid-client-REPLACE_WITH_YOUR_SANDBOX_CLIENT_KEY',
    ),
    merchantId: String.fromEnvironment(
      'MIDTRANS_MERCHANT_ID',
      defaultValue: 'G000000000',
    ),
    serverKey: String.fromEnvironment(
      'MIDTRANS_SERVER_KEY',
      defaultValue: 'SB-Mid-server-REPLACE_WITH_YOUR_SANDBOX_SERVER_KEY',
    ),
    snapBaseUrl: String.fromEnvironment(
      'MIDTRANS_SNAP_URL',
      defaultValue: 'https://api.sandbox.midtrans.com',
    ),
    apiBaseUrl: String.fromEnvironment(
      'MIDTRANS_API_URL',
      defaultValue: 'https://api.sandbox.midtrans.com',
    ),
  );

  /// Whether the placeholder keys are still in place.
  bool get usesPlaceholderKeys =>
      clientKey.contains('REPLACE_WITH') ||
      serverKey.contains('REPLACE_WITH') ||
      merchantId == 'G000000000';

  /// Indonesian hint shown as a banner on the payment screen while the keys
  /// are placeholders, so a tester is never surprised by a 401.
  String? get configWarning => usesPlaceholderKeys
      ? 'Mode sandbox: kunci Midtrans belum diisi. Transaksi akan gagal sampai '
          'MIDTRANS_CLIENT_KEY dan MIDTRANS_MERCHANT_ID diisi.'
      : null;

  MidtransConfig copyWith({
    String? clientKey,
    String? merchantId,
    String? serverKey,
    String? snapBaseUrl,
    String? apiBaseUrl,
    String? proxyBaseUrl,
    bool? isProduction,
    bool? enableDirectApi,
    String? snapScriptUrl,
  }) {
    return MidtransConfig(
      clientKey: clientKey ?? this.clientKey,
      merchantId: merchantId ?? this.merchantId,
      serverKey: serverKey ?? this.serverKey,
      snapBaseUrl: snapBaseUrl ?? this.snapBaseUrl,
      apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
      proxyBaseUrl: proxyBaseUrl ?? this.proxyBaseUrl,
      isProduction: isProduction ?? this.isProduction,
      enableDirectApi: enableDirectApi ?? this.enableDirectApi,
      snapScriptUrl: snapScriptUrl ?? this.snapScriptUrl,
    );
  }
}
