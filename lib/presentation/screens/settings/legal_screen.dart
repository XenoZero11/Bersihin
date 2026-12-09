import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../core/theme/app_theme.dart';
import 'settings_scaffold.dart';

/// URL halaman syarat & ketentuan. Ganti ke alamat produksi saat tersedia.
const String kTermsUrl = 'https://bersihin.id/syarat-ketentuan';

/// URL halaman kebijakan privasi.
const String kPrivacyUrl = 'https://bersihin.id/kebijakan-privasi';

/// Kerangka layar dokumen legal berbasis WebView.
class LegalWebViewScreen extends StatefulWidget {
  const LegalWebViewScreen({
    super.key,
    required this.title,
    required this.url,
  });

  final String title;
  final String url;

  @override
  State<LegalWebViewScreen> createState() => _LegalWebViewScreenState();
}

class _LegalWebViewScreenState extends State<LegalWebViewScreen> {
  WebViewController? _controller;
  String? _error;
  bool _loading = true;
  int _progress = 0;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppTheme.cardOf(context))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (!mounted) return;
            setState(() => _progress = progress);
          },
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _loading = true;
              _error = null;
            });
          },
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (!mounted) return;
            setState(() {
              _loading = false;
              _error = 'Gagal memuat halaman. Periksa koneksi internetmu.';
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));

    setState(() => _controller = controller);
  }

  Future<void> _openExternally() async {
    if (!mounted) return;
    showSettingsInfo(
      context,
      'Buka ${widget.url} melalui browser perangkat.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return SettingsScaffold(
      title: widget.title,
      body: controller == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                WebViewWidget(controller: controller),
                if (_loading && _error == null)
                  LinearProgressIndicator(
                    value: _progress <= 0 || _progress >= 100
                        ? null
                        : _progress / 100,
                    minHeight: 2,
                  ),
                if (_error != null)
                  Container(
                    color: AppTheme.backgroundOf(context),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.cloud_off_outlined,
                          size: 56,
                          color: AppTheme.textSecondaryOf(context),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: AppTheme.textSecondaryOf(context),
                              ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () {
                            setState(() {
                              _error = null;
                              _loading = true;
                            });
                            controller.reload();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba lagi'),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _openExternally,
                          child: const Text('Buka alamat tautan'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Layar "Syarat & ketentuan".
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  static const String routeName = '/settings/terms';

  @override
  Widget build(BuildContext context) {
    return const LegalWebViewScreen(
      title: 'Syarat & ketentuan',
      url: kTermsUrl,
    );
  }
}

/// Layar "Kebijakan privasi".
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const String routeName = '/settings/privacy';

  @override
  Widget build(BuildContext context) {
    return const LegalWebViewScreen(
      title: 'Kebijakan privasi',
      url: kPrivacyUrl,
    );
  }
}
