import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/neo_palette.dart';
import '../../../core/widgets/neobrutal.dart';
import '../../../core/widgets/pastel_motion.dart';
import '../../../core/widgets/password_field.dart';
import '../providers/auth_provider.dart';

enum _UnlockMethod { password, biometric, totp }

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _passwordController = TextEditingController();
  final _totpController = TextEditingController();
  bool _loading = false;
  bool _biometricLoading = false;
  _UnlockMethod _selectedMethod = _UnlockMethod.password;

  @override
  void dispose() {
    _passwordController.dispose();
    _totpController.dispose();
    super.dispose();
  }

  Future<void> _unlockWithPassword() async {
    final password = _passwordController.text;
    if (password.isEmpty) {
      _message('Masukkan master password');
      return;
    }

    setState(() => _loading = true);
    await context.read<AuthProvider>().unlockWithPassword(password);
    if (!mounted) return;
    setState(() => _loading = false);
    _passwordController.clear();
  }

  Future<void> _submitTotp() async {
    final code = _totpController.text.trim();
    if (code.length != 6) {
      _message('Kode 2FA terdiri dari 6 digit');
      return;
    }

    setState(() => _loading = true);
    final success = await context.read<AuthProvider>().submitTotpCode(code);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!success) {
      _totpController.clear();
    }
  }

  Future<void> _unlockWithBiometrics() async {
    setState(() {
      _biometricLoading = true;
      _selectedMethod = _UnlockMethod.biometric;
    });
    final success = await context
        .read<AuthProvider>()
        .unlockWithBiometrics();
    if (!mounted) return;
    setState(() => _biometricLoading = false);
    if (!success) {
      _message('Autentikasi biometrik gagal atau dibatalkan');
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _autoLockLabel(int seconds) {
    if (seconds <= 0) return 'Manual';
    if (seconds < 60) return 'Auto-Lock ${seconds}d';
    return 'Auto-Lock ${seconds ~/ 60}m';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    final palette = NeoPalette.of(context);
    final waitingTotp = auth.awaitingTotp;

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
                                  label: waitingTotp
                                      ? 'Verifikasi 2FA'
                                      : 'Brankas Terkunci',
                                  backgroundColor: palette.pink,
                                ),
                                PastelPillBadge(
                                  label: _autoLockLabel(auth.autoLockSeconds),
                                  backgroundColor: palette.card,
                                  leading: Icon(
                                    Icons.timer_outlined,
                                    size: 14,
                                    color: palette.textPrimary,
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
                                child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      NeobrutalContainer(
                                        backgroundColor: waitingTotp
                                            ? palette.teal
                                            : palette.yellow,
                                        borderRadius: 999,
                                        shadowOffset: const Offset(0, 2),
                                        padding: const EdgeInsets.all(14),
                                        child: Icon(
                                          waitingTotp
                                              ? Icons.security_rounded
                                              : Icons.lock_outline_rounded,
                                          size: 24,
                                          color: palette.foregroundFor(
                                            waitingTotp
                                                ? palette.teal
                                                : palette.yellow,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              'SECUREVAULT',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color:
                                                        palette.textSecondary,
                                                    letterSpacing: 1.6,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              waitingTotp
                                                  ? 'Autentikasi dua faktor aktif'
                                                  : 'Brankas lokal terenkripsi',
                                              style: theme.textTheme.titleSmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    waitingTotp
                                        ? 'Langkah terakhir,'
                                        : 'Halo kembali,',
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w400,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    waitingTotp
                                        ? 'Masukkan Kode 2FA'
                                        : 'Buka Brankas Anda',
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    waitingTotp
                                        ? 'Masukkan 6 digit kode dari aplikasi '
                                              'authenticator Anda.'
                                        : 'Masukkan master password atau pilih '
                                              'metode buka cepat di bawah ini.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 260),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeInCubic,
                                    transitionBuilder: (child, animation) {
                                      return FadeTransition(
                                        opacity: animation,
                                        child: SlideTransition(
                                          position: Tween<Offset>(
                                            begin: const Offset(0, 0.04),
                                            end: Offset.zero,
                                          ).animate(animation),
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: waitingTotp
                                        ? KeyedSubtree(
                                            key: const ValueKey<String>('totp'),
                                            child: _buildTotpForm(
                                              auth,
                                              theme,
                                              palette,
                                            ),
                                          )
                                        : KeyedSubtree(
                                            key: const ValueKey<String>(
                                              'password',
                                            ),
                                            child: _buildPasswordForm(
                                              auth,
                                              theme,
                                              palette,
                                            ),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                            ),
                            const SizedBox(height: 18),
                            if (!waitingTotp)
                              PastelStaggeredEntrance(
                                index: 1,
                                child: Row(
                                  children: <Widget>[
                                  Expanded(
                                    child: NeobrutalButton(
                                      height: 46,
                                      backgroundColor: palette.card,
                                      icon: Icons.fingerprint_rounded,
                                      loading: _biometricLoading,
                                      label: 'Sidik Jari',
                                      onPressed:
                                          auth.biometricEnabled &&
                                              auth.biometricAvailable
                                          ? _unlockWithBiometrics
                                          : () => _message(
                                              'Biometrik belum diaktifkan '
                                              'di Pengaturan',
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: NeobrutalButton(
                                      height: 46,
                                      backgroundColor: palette.pink,
                                      icon: Icons.shield_outlined,
                                      label: 'Status 2FA',
                                      onPressed: () => _message(
                                        auth.totpEnabled
                                            ? '2FA aktif — diminta setelah '
                                                  'master password valid'
                                            : '2FA belum aktif (atur di '
                                                  'Pengaturan)',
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

  Widget _buildPasswordForm(
    AuthProvider auth,
    ThemeData theme,
    NeoPalette palette,
  ) {
    final canBiometric = auth.biometricEnabled && auth.biometricAvailable;
    final activeMethod = canBiometric &&
            _selectedMethod == _UnlockMethod.biometric
        ? _UnlockMethod.biometric
        : _selectedMethod;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PasswordField(
          controller: _passwordController,
          label: 'Master Password',
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _unlockWithPassword(),
        ),
        const SizedBox(height: 16),
        Text(
          'Metode Buka Cepat',
          style: theme.textTheme.labelSmall?.copyWith(
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              child: _MethodOptionCard(
                label: 'Password',
                icon: Icons.key_rounded,
                badgeColor: palette.yellowSoft,
                selected: activeMethod == _UnlockMethod.password,
                onTap: () =>
                    setState(() => _selectedMethod = _UnlockMethod.password),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MethodOptionCard(
                label: 'Biometrik',
                icon: Icons.fingerprint_rounded,
                badgeColor: palette.mintBanner,
                selected: activeMethod == _UnlockMethod.biometric,
                enabled: canBiometric,
                onTap: canBiometric
                    ? _unlockWithBiometrics
                    : () => _message(
                        'Aktifkan biometrik terlebih dahulu di Pengaturan',
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MethodOptionCard(
                label: 'Kode 2FA',
                icon: Icons.shield_outlined,
                badgeColor: palette.pinkSoft,
                selected: activeMethod == _UnlockMethod.totp,
                enabled: auth.totpEnabled,
                onTap: () {
                  setState(() => _selectedMethod = _UnlockMethod.totp);
                  _message(
                    auth.totpEnabled
                        ? 'Masukkan master password dahulu untuk lanjut ke 2FA'
                        : '2FA belum diaktifkan di Pengaturan',
                  );
                },
              ),
            ),
          ],
        ),
        if (auth.errorMessage != null) ...<Widget>[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.pinkSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.border, width: 1.5),
            ),
            child: Text(
              auth.errorMessage!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        NeobrutalButton(
          onPressed: _unlockWithPassword,
          loading: _loading,
          trailingIcon: Icons.arrow_forward_rounded,
          label: _loading ? 'Membuka...' : 'Buka Brankas',
        ),
      ],
    );
  }

  Widget _buildTotpForm(
    AuthProvider auth,
    ThemeData theme,
    NeoPalette palette,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          controller: _totpController,
          autofocus: true,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 6,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          style: theme.textTheme.headlineSmall?.copyWith(
            letterSpacing: 10,
            fontWeight: FontWeight.w800,
            fontFamily: 'JetBrainsMono',
          ),
          decoration: const InputDecoration(
            labelText: 'Kode 2FA',
            counterText: '',
            hintText: '000000',
          ),
          onSubmitted: (_) => _submitTotp(),
        ),
        if (auth.errorMessage != null) ...<Widget>[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.pinkSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.border, width: 1.5),
            ),
            child: Text(
              auth.errorMessage!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        NeobrutalButton(
          onPressed: _submitTotp,
          loading: _loading,
          trailingIcon: Icons.arrow_forward_rounded,
          label: _loading ? 'Memverifikasi...' : 'Verifikasi & Buka',
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _loading
              ? null
              : () {
                  context.read<AuthProvider>().cancelTotp();
                  _totpController.clear();
                },
          child: const Text('Kembali ke master password'),
        ),
      ],
    );
  }
}

class _MethodOptionCard extends StatefulWidget {
  const _MethodOptionCard({
    required this.label,
    required this.icon,
    required this.badgeColor,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final IconData icon;
  final Color badgeColor;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<_MethodOptionCard> createState() => _MethodOptionCardState();
}

class _MethodOptionCardState extends State<_MethodOptionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: Opacity(
          opacity: widget.enabled ? 1.0 : 0.6,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            height: 92,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              color: widget.selected ? palette.mintSoft : palette.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: widget.selected ? palette.teal : palette.border,
                width: widget.selected ? 2 : 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: widget.badgeColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.border, width: 1.2),
                  ),
                  child: Icon(
                    widget.icon,
                    size: 18,
                    color: palette.foregroundFor(widget.badgeColor),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: palette.textPrimary,
                    fontWeight: widget.selected
                        ? FontWeight.w700
                        : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
