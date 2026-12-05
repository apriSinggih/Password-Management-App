import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/neo_palette.dart';
import '../../../core/utils/password_generator.dart';
import '../../../core/widgets/neobrutal.dart';
import '../../../core/widgets/pastel_motion.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/strength_meter.dart';
import '../providers/auth_provider.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _loading = false;
  bool _acknowledged = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acknowledged) {
      _showMessage(
        'Centang pernyataan bahwa master password tidak dapat dipulihkan',
      );
      return;
    }

    final password = _passwordController.text;
    if (password != _confirmController.text) {
      _showMessage('Konfirmasi master password tidak sama');
      return;
    }
    if (PasswordGenerator.analyze(password).score < 2) {
      _showMessage('Gunakan master password yang lebih kuat');
      return;
    }

    setState(() => _loading = true);
    final error = await context
        .read<AuthProvider>()
        .setupMasterPassword(password);
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      _showMessage(error);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showSecurityInfo({
    required String title,
    required String body,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: <Widget>[
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NeoPalette.of(context);
    final password = _passwordController.text;
    final isStrong =
        password.length >= AppConstants.minMasterPasswordLength &&
        PasswordGenerator.analyze(password).score >= 2;

    return Scaffold(
      body: PastelScreenBackdrop(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: <Widget>[
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: (constraints.maxHeight * 0.28).clamp(180.0, 260.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.sheetBg,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      border: Border(
                        top: BorderSide(color: palette.border, width: 1.5),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                PastelPillBadge(
                                  label: 'AES-256 • Offline',
                                  backgroundColor: palette.pink,
                                ),
                                PastelPillBadge(
                                  label: 'Zero-Knowledge',
                                  backgroundColor: palette.card,
                                  leading: Container(
                                    width: 16,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      color: palette.yellow,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: palette.border,
                                        width: 1,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.shield_outlined,
                                      size: 10,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            PastelStaggeredEntrance(
                              index: 0,
                              child: NeobrutalContainer(
                                borderRadius: 24,
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  22,
                                  20,
                                  20,
                                ),
                                child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    Text(
                                      'Selamat datang,',
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w400,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Buat Brankas Anda',
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Satu master password melindungi seluruh '
                                      'kredensial Anda secara offline di perangkat.',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: palette.textSecondary,
                                          ),
                                    ),
                                    const SizedBox(height: 18),
                                    PasswordField(
                                      controller: _passwordController,
                                      label: 'Master Password',
                                      hint: 'Minimal 8 karakter',
                                      autofocus: true,
                                      showVerifiedBadge: isStrong,
                                      textInputAction: TextInputAction.next,
                                      onChanged: (_) => setState(() {}),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Master password wajib diisi';
                                        }
                                        if (value.length <
                                            AppConstants
                                                .minMasterPasswordLength) {
                                          return 'Minimal '
                                              '${AppConstants.minMasterPasswordLength} '
                                              'karakter';
                                        }
                                        return null;
                                      },
                                    ),
                                    AnimatedSize(
                                      duration: const Duration(
                                        milliseconds: 220,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      child: password.isNotEmpty
                                          ? Padding(
                                              padding: const EdgeInsets.only(
                                                top: 12,
                                              ),
                                              child: StrengthMeter(
                                                password: password,
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                    const SizedBox(height: 14),
                                    PasswordField(
                                      controller: _confirmController,
                                      label: 'Konfirmasi Master Password',
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) => _submit(),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Konfirmasi wajib diisi';
                                        }
                                        if (value != _passwordController.text) {
                                          return 'Password tidak sama';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: palette.pinkSoft,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: palette.border,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: <Widget>[
                                          Container(
                                            width: 28,
                                            height: 28,
                                            decoration: BoxDecoration(
                                              color: palette.pink,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: palette.border,
                                                width: 1.2,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.warning_amber_rounded,
                                              size: 16,
                                              color: Colors.black,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              'Master password tidak dapat '
                                              'dipulihkan jika lupa. Tidak ada '
                                              'server yang menyimpannya.',
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: palette.textPrimary,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () => setState(
                                        () => _acknowledged = !_acknowledged,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 4,
                                        ),
                                        child: Row(
                                          children: <Widget>[
                                            SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: Checkbox(
                                                value: _acknowledged,
                                                onChanged: (value) => setState(
                                                  () => _acknowledged =
                                                      value ?? false,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                'Saya memahami dan menyimpan '
                                                'master password dengan aman.',
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                      color:
                                                          palette.textPrimary,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    NeobrutalButton(
                                      onPressed: _submit,
                                      loading: _loading,
                                      trailingIcon: Icons.arrow_forward_rounded,
                                      label: _loading
                                          ? 'Membuat...'
                                          : 'Buat Brankas',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ),
                            const SizedBox(height: 18),
                            PastelStaggeredEntrance(
                              index: 1,
                              child: Row(
                                children: <Widget>[
                                Expanded(
                                  child: NeobrutalButton(
                                    height: 46,
                                    backgroundColor: palette.card,
                                    icon: Icons.shield_outlined,
                                    label: '100% Offline',
                                    onPressed: () => _showSecurityInfo(
                                      title: 'Arsitektur 100% Offline',
                                      body:
                                          'SecureVault menyimpan seluruh data '
                                          'secara lokal di perangkat tanpa '
                                          'internet, cloud sync, ataupun pelacakan.',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: NeobrutalButton(
                                    height: 46,
                                    backgroundColor: palette.pink,
                                    icon: Icons.enhanced_encryption_outlined,
                                    label: 'AES-256-GCM',
                                    onPressed: () => _showSecurityInfo(
                                      title: 'Enkripsi Lokal Kuat',
                                      body:
                                          'Kunci diturunkan memakai '
                                          'PBKDF2-HMAC-SHA256 (${AppConstants.pbkdf2Iterations} '
                                          'iterasi) dan setiap entri dienkripsi '
                                          'dengan AES-256-GCM.',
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
              ],
            );
          },
        ),
      ),
    );
  }
}
