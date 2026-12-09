import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/providers/user_provider.dart';
import 'settings_scaffold.dart';

/// Layar "Informasi pribadi": ubah nama, email, nomor HP, dan avatar.
///
/// Perubahan disimpan ke [currentUserProvider] (state lokal) karena backend
/// profil belum tersedia — lihat catatan di `user_provider.dart`.
class PersonalInfoScreen extends ConsumerStatefulWidget {
  const PersonalInfoScreen({super.key});

  static const String routeName = '/settings/personal-info';

  @override
  ConsumerState<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends ConsumerState<PersonalInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  String _avatarUrl = '';
  bool _saving = false;

  /// Avatar bawaan yang bisa dipilih tanpa upload foto.
  static const List<String> _avatarPresets = <String>[
    'preset:green',
    'preset:teal',
    'preset:orange',
    'preset:blue',
  ];

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _nameController = TextEditingController(text: user.name);
    _emailController = TextEditingController(text: user.email);
    _phoneController = TextEditingController(text: user.phone);
    _avatarUrl = user.avatarUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 200));

    ref.read(currentUserProvider.notifier).updateProfile(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          avatarUrl: _avatarUrl,
        );

    if (!mounted) return;
    setState(() => _saving = false);
    showSettingsInfo(context, 'Perubahan profil berhasil disimpan');
  }

  Future<void> _pickAvatar() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppTheme.cardOf(context),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Pilih avatar',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: _avatarPresets
                  .map(
                    (preset) => InkWell(
                      borderRadius: BorderRadius.circular(40),
                      onTap: () => Navigator.of(sheetContext).pop(preset),
                      child: _AvatarCircle(
                        name: _nameController.text,
                        avatarUrl: preset,
                        radius: 28,
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Hapus foto profil'),
              onTap: () => Navigator.of(sheetContext).pop(''),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (selected != null && mounted) {
      setState(() => _avatarUrl = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SettingsScaffold(
      title: 'Informasi pribadi',
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(
                children: [
                  _AvatarCircle(
                    name: _nameController.text,
                    avatarUrl: _avatarUrl,
                    radius: 44,
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _pickAvatar,
                    icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    label: const Text('Ganti avatar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SettingsCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              children: [
                _SettingsField(
                  controller: _nameController,
                  label: 'Nama lengkap',
                  hint: 'Masukkan nama lengkap',
                  icon: Icons.person_outline,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama tidak boleh kosong';
                    }
                    if (value.trim().length < 3) {
                      return 'Nama minimal 3 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _SettingsField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'nama@email.com',
                  icon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) return 'Email tidak boleh kosong';
                    final pattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
                    if (!pattern.hasMatch(text)) return 'Format email tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _SettingsField(
                  controller: _phoneController,
                  label: 'Nomor HP',
                  hint: '08xxxxxxxxxx',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                    LengthLimitingTextInputFormatter(16),
                  ],
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) return 'Nomor HP tidak boleh kosong';
                    if (text.length < 9) return 'Nomor HP terlalu pendek';
                    return null;
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 14,
                  color: AppTheme.textSecondaryOf(context),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Email dan nomor HP dipakai untuk mengirim detail pesanan '
                    'dan konfirmasi pembayaran.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondaryOf(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Simpan Perubahan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SettingsField extends StatelessWidget {
  const _SettingsField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: AppTheme.textSecondaryOf(context),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          validator: validator,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20),
            filled: true,
            fillColor: AppTheme.backgroundOf(context),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppTheme.dividerOf(context)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppTheme.dividerOf(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

/// Avatar bundar: memuat [avatarUrl] bila berupa URL http, memakai warna
/// preset bila berupa `preset:<nama>`, selain itu menampilkan inisial nama.
class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({
    required this.name,
    required this.avatarUrl,
    required this.radius,
  });

  final String name;
  final String avatarUrl;
  final double radius;

  static const Map<String, Color> _presetColors = <String, Color>{
    'preset:green': Color(0xFF2E7D32),
    'preset:teal': Color(0xFF00796B),
    'preset:orange': Color(0xFFEF6C00),
    'preset:blue': Color(0xFF1565C0),
  };

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial =
        trimmed.isEmpty ? '?' : trimmed.substring(0, 1).toUpperCase();
    final isPreset = _presetColors.containsKey(avatarUrl);
    final isRemote = avatarUrl.startsWith('http');

    return CircleAvatar(
      radius: radius,
      backgroundColor:
          isPreset ? _presetColors[avatarUrl] : AppTheme.dividerOf(context),
      backgroundImage: isRemote ? NetworkImage(avatarUrl) : null,
      child: isRemote
          ? null
          : Text(
              initial,
              style: TextStyle(
                color: isPreset ? Colors.white : AppTheme.textSecondaryOf(context),
                fontSize: radius * 0.8,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}
