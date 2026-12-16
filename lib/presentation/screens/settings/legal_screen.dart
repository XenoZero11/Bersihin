import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'legal_content.dart';
import 'settings_scaffold.dart';

/// Layar dokumen legal dengan konten lokal.
///
/// Konten diambil dari [legal_content.dart] sehingga tidak bergantung pada
/// website eksternal yang belum tersedia. Ketika alamat produksi sudah siap,
/// layar ini dapat diganti kembali dengan versi WebView.
class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SettingsScaffold(
      title: document.title,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            document.updatedAt,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondaryOf(context),
            ),
          ),
          const SizedBox(height: 16),
          for (final section in document.sections) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardOf(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.dividerOf(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.heading,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < section.paragraphs.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    Text(
                      section.paragraphs[i],
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textPrimaryOf(context),
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          Text(
            'Dokumen ini merupakan ringkasan ketentuan yang berlaku untuk '
            'pengguna aplikasi BersihIn di Indonesia.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondaryOf(context),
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
    return const LegalDocumentScreen(document: kTermsDocument);
  }
}

/// Layar "Kebijakan privasi".
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const String routeName = '/settings/privacy';

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentScreen(document: kPrivacyDocument);
  }
}
