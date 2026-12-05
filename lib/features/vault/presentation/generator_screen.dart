import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/neo_palette.dart';
import '../../../core/utils/clipboard_helper.dart';
import '../../../core/utils/password_generator.dart';
import '../../../core/widgets/neobrutal.dart';
import '../../settings/providers/settings_provider.dart';

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  int _length = 20;
  bool _uppercase = true;
  bool _lowercase = true;
  bool _digits = true;
  bool _symbols = true;
  double _refreshTurns = 0;
  late String _password;

  @override
  void initState() {
    super.initState();
    _password = _generate();
  }

  String _generate() {
    return PasswordGenerator.generate(
      length: _length,
      useUppercase: _uppercase,
      useLowercase: _lowercase,
      useDigits: _digits,
      useSymbols: _symbols,
    );
  }

  void _regenerate() {
    setState(() {
      _password = _generate();
      _refreshTurns += 1;
    });
  }

  int get _activePools {
    return <bool>[_uppercase, _lowercase, _digits, _symbols]
        .where((item) => item)
        .length;
  }

  Future<void> _copy() async {
    final seconds = context.read<SettingsProvider>().clipboardSeconds;
    await ClipboardHelper.copy(_password, clearAfterSeconds: seconds);
    if (!mounted) return;
    final suffix = seconds > 0
        ? ' Dihapus otomatis dalam $seconds detik.'
        : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Password disalin ke clipboard.$suffix')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NeoPalette.of(context);
    final strength = PasswordGenerator.analyze(_password);

    return Scaffold(
      body: PastelScreenBackdrop(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 116),
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Generator',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  PastelPillBadge(
                    label: 'CSPRNG Lokal',
                    backgroundColor: palette.card,
                    leading: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: palette.teal,
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.border, width: 1),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              NeobrutalContainer(
                backgroundColor: palette.lavenderSoft,
                padding: const EdgeInsets.all(16),
                borderRadius: 22,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        PastelPillBadge(
                          label:
                              '${strength.label.toUpperCase()} • '
                              '${strength.entropyBits.toStringAsFixed(0)} BIT',
                          backgroundColor: strength.score >= 3
                              ? palette.mint
                              : strength.score == 2
                              ? palette.yellow
                              : palette.pink,
                          elevated: false,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                        ),
                        Text(
                          '$_length karakter',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: palette.inputFill,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: palette.border, width: 1.5),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.14),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: SelectableText(
                          _password,
                          key: ValueKey<String>(_password),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontFamily: 'JetBrainsMono',
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: NeobrutalButton(
                            onPressed: _copy,
                            backgroundColor: palette.teal,
                            icon: Icons.copy_outlined,
                            height: 46,
                            label: 'Salin Password',
                          ),
                        ),
                        const SizedBox(width: 10),
                        NeobrutalSurface(
                          onTap: _regenerate,
                          backgroundColor: palette.card,
                          borderColor: palette.border,
                          borderWidth: 1.5,
                          shadowOffset: const Offset(0, 2),
                          borderRadius: 999,
                          width: 46,
                          height: 46,
                          padding: EdgeInsets.zero,
                          child: AnimatedRotation(
                            turns: _refreshTurns,
                            duration: const Duration(milliseconds: 360),
                            curve: Curves.easeOutBack,
                            child: Icon(
                              Icons.refresh_rounded,
                              size: 22,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              NeobrutalContainer(
                borderRadius: 20,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'Panjang Password',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        PastelPillBadge(
                          label: '$_length Karakter',
                          backgroundColor: palette.pink,
                          elevated: false,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Slider(
                      value: _length.toDouble(),
                      min: 8,
                      max: 64,
                      divisions: 56,
                      label: '$_length',
                      onChanged: (value) =>
                          setState(() => _length = value.round()),
                      onChangeEnd: (_) => _regenerate(),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            '8',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontFamily: 'JetBrainsMono',
                              color: palette.textSecondary,
                            ),
                          ),
                          Text(
                            '32',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontFamily: 'JetBrainsMono',
                              color: palette.textSecondary,
                            ),
                          ),
                          Text(
                            '64',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontFamily: 'JetBrainsMono',
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              NeobrutalContainer(
                padding: EdgeInsets.zero,
                borderRadius: 20,
                child: Column(
                  children: <Widget>[
                    _OptionTile(
                      value: _uppercase,
                      title: 'Huruf Kapital (A-Z)',
                      subtitle: '26 karakter',
                      codeBadge: 'AZ',
                      chipColor: palette.mintSoft,
                      onChange: _activePools == 1 && _uppercase
                          ? null
                          : (value) {
                              setState(() => _uppercase = value);
                              _regenerate();
                            },
                    ),
                    const Divider(height: 1),
                    _OptionTile(
                      value: _lowercase,
                      title: 'Huruf Kecil (a-z)',
                      subtitle: '26 karakter',
                      codeBadge: 'az',
                      chipColor: palette.lavenderSoft,
                      onChange: _activePools == 1 && _lowercase
                          ? null
                          : (value) {
                              setState(() => _lowercase = value);
                              _regenerate();
                            },
                    ),
                    const Divider(height: 1),
                    _OptionTile(
                      value: _digits,
                      title: 'Angka (0-9)',
                      subtitle: '10 karakter',
                      codeBadge: '09',
                      chipColor: palette.yellowSoft,
                      onChange: _activePools == 1 && _digits
                          ? null
                          : (value) {
                              setState(() => _digits = value);
                              _regenerate();
                            },
                    ),
                    const Divider(height: 1),
                    _OptionTile(
                      value: _symbols,
                      title: 'Simbol (!@#\$)',
                      subtitle: 'Karakter khusus',
                      codeBadge: '!#',
                      chipColor: palette.pinkSoft,
                      onChange: _activePools == 1 && _symbols
                          ? null
                          : (value) {
                              setState(() => _symbols = value);
                              _regenerate();
                            },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Dibuat 100% lokal di perangkat tanpa mengirim data ke server.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.value,
    required this.title,
    required this.subtitle,
    required this.codeBadge,
    required this.chipColor,
    required this.onChange,
  });

  final bool value;
  final String title;
  final String subtitle;
  final String codeBadge;
  final Color chipColor;
  final ValueChanged<bool>? onChange;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    return SwitchListTile(
      value: value,
      onChanged: onChange,
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 11,
          color: palette.textSecondary,
        ),
      ),
      secondary: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: chipColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: palette.border, width: 1.3),
        ),
        child: Text(
          codeBadge,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontFamily: 'JetBrainsMono',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
