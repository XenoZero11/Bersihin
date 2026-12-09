import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/theme/app_theme.dart';
import 'auth_shared.dart';

/// Layar lupa kata sandi: kirim tautan reset ke email pengguna.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _isSubmitting = false;
  bool _emailSent = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .sendPasswordResetEmail(_emailController.text.trim());
      if (!mounted) return;
      setState(() => _emailSent = true);
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      setState(() => _errorMessage = failure.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorMessage =
            'Gagal mengirim email reset. Periksa koneksi lalu coba lagi.',
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundOf(context),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/login'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: _emailSent
                  ? _buildSuccessView(theme)
                  : _buildFormView(theme),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormView(ThemeData theme) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthHeader(
            title: 'Lupa Kata Sandi',
            subtitle:
                'Masukkan email akun Anda, kami akan mengirim tautan untuk membuat kata sandi baru.',
            icon: Icons.mark_email_read_outlined,
          ),
          const SizedBox(height: 28),
          if (_errorMessage != null) ...[
            AuthErrorBanner(message: _errorMessage!),
            const SizedBox(height: 20),
          ],
          AuthTextField(
            controller: _emailController,
            label: 'Email',
            hint: 'nama@email.com',
            icon: Icons.alternate_email_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            validator: validateEmail,
            enabled: !_isSubmitting,
            autofillHints: const [AutofillHints.email],
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 24),
          AuthPrimaryButton(
            label: 'Kirim Tautan Reset',
            isLoading: _isSubmitting,
            onPressed: _isSubmitting ? null : _submit,
          ),
          const SizedBox(height: 20),
          Center(
            child: TextButton(
              onPressed: _isSubmitting
                  ? null
                  : () => context.canPop() ? context.pop() : context.go('/login'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primaryGreen,
              ),
              child: Text(
                'Kembali ke halaman masuk',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.primaryGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_read_rounded,
            size: 34,
            color: AppTheme.primaryGreen,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Email Terkirim',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimaryOf(context),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Tautan reset kata sandi telah dikirim ke '
          '${_emailController.text.trim()}. Periksa kotak masuk (dan folder '
          'spam) Anda, lalu ikuti petunjuk di dalamnya.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.textSecondaryOf(context),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 32),
        AuthPrimaryButton(
          label: 'Kembali ke Halaman Masuk',
          onPressed: () => context.canPop() ? context.pop() : context.go('/login'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _isSubmitting
              ? null
              : () => setState(() {
                    _emailSent = false;
                    _errorMessage = null;
                  }),
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primaryGreen,
          ),
          child: Text(
            'Kirim ulang ke email lain',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTheme.primaryGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
