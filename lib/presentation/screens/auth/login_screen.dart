import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/theme/app_theme.dart';
import 'auth_shared.dart';

/// Layar masuk dengan email/kata sandi atau akun Google.
///
/// Navigasi setelah berhasil tidak dilakukan di sini: `refreshListenable`
/// pada GoRouter akan menjalankan ulang [authGuardProvider] dan mengarahkan
/// pengguna ke halaman asal (`from`) atau beranda.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  bool _isGoogleSubmitting = false;
  String? _errorMessage;

  bool get _isBusy => _isSubmitting || _isGoogleSubmitting;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitEmailPassword() async {
    if (_isBusy) return;
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref.read(authRepositoryProvider).signInWithEmailPassword(
            _emailController.text.trim(),
            _passwordController.text,
          );
      // Redirect otomatis lewat refreshListenable.
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      setState(() => _errorMessage = failure.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorMessage = 'Terjadi kesalahan tak terduga. Coba lagi.',
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _submitGoogle() async {
    if (_isBusy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isGoogleSubmitting = true;
      _errorMessage = null;
    });

    try {
      final user = await ref.read(authRepositoryProvider).signInWithGoogle();
      if (!mounted) return;
      if (user == null) {
        setState(() => _errorMessage = 'Masuk dengan Google dibatalkan.');
      }
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      setState(() => _errorMessage = failure.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorMessage = 'Gagal masuk dengan Google. Coba lagi.',
      );
    } finally {
      if (mounted) setState(() => _isGoogleSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AuthHeader(
                      title: 'Masuk ke BersihIn',
                      subtitle:
                          'Kelola jadwal kebersihan rumah Anda dalam satu aplikasi.',
                      icon: Icons.lock_open_rounded,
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
                      textInputAction: TextInputAction.next,
                      validator: validateEmail,
                      enabled: !_isBusy,
                      autofillHints: const [AutofillHints.email],
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      controller: _passwordController,
                      label: 'Kata Sandi',
                      hint: 'Minimal 6 karakter',
                      icon: Icons.lock_outline_rounded,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      validator: validatePassword,
                      enabled: !_isBusy,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) => _submitEmailPassword(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 20,
                          color: AppTheme.textSecondaryOf(context),
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        tooltip: _obscurePassword
                            ? 'Tampilkan kata sandi'
                            : 'Sembunyikan kata sandi',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _isBusy
                            ? null
                            : () => context.push('/forgot-password'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.primaryGreen,
                          padding: EdgeInsets.zero,
                        ),
                        child: Text(
                          'Lupa kata sandi?',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.primaryGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AuthPrimaryButton(
                      label: 'Masuk',
                      isLoading: _isSubmitting,
                      onPressed: _isBusy ? null : _submitEmailPassword,
                    ),
                    const SizedBox(height: 24),
                    const AuthDivider(),
                    const SizedBox(height: 24),
                    GoogleSignInButton(
                      isLoading: _isGoogleSubmitting,
                      onPressed: _isBusy ? null : _submitGoogle,
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Belum punya akun?',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondaryOf(context),
                            ),
                          ),
                          TextButton(
                            onPressed: _isBusy
                                ? null
                                : () => context.push('/register'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.primaryGreen,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                            ),
                            child: Text(
                              'Daftar sekarang',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppTheme.primaryGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
