import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/categories.dart';
import '../../../core/theme/neo_palette.dart';
import '../../../core/utils/password_generator.dart';
import '../../../core/widgets/neobrutal.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/strength_meter.dart';
import '../domain/credential.dart';
import '../providers/vault_provider.dart';
import 'widgets/category_style.dart';

class CredentialEditScreen extends StatefulWidget {
  const CredentialEditScreen({super.key, this.credential});

  final Credential? credential;

  bool get isEditing => credential != null;

  @override
  State<CredentialEditScreen> createState() => _CredentialEditScreenState();
}

class _CredentialEditScreenState extends State<CredentialEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Credential _base;
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;
  late final TextEditingController _urlController;
  late final TextEditingController _tagsController;
  late final TextEditingController _notesController;
  late String _category;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _base = widget.credential ?? Credential.empty();
    _nameController = TextEditingController(text: _base.name);
    _usernameController = TextEditingController(text: _base.username);
    _passwordController = TextEditingController(text: _base.password);
    _urlController = TextEditingController(text: _base.url);
    _tagsController = TextEditingController(text: _base.tags.join(', '));
    _notesController = TextEditingController(text: _base.notes);
    _category = VaultCategories.values.contains(_base.category)
        ? _base.category
        : VaultCategories.other;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _urlController.dispose();
    _tagsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final tags = _tagsController.text
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toSet()
        .toList();

    final credential = _base.copyWith(
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      password: _passwordController.text,
      url: _urlController.text.trim(),
      category: _category,
      tags: tags,
      notes: _notesController.text.trim(),
    );

    setState(() => _saving = true);
    final error = await context.read<VaultProvider>().save(credential);
    if (!mounted) return;
    setState(() => _saving = false);

    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _openGenerator() async {
    final generated = await showDialog<String>(
      context: context,
      builder: (_) => const _GeneratorDialog(),
    );
    if (generated == null) return;
    setState(() => _passwordController.text = generated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NeoPalette.of(context);
    final password = _passwordController.text;
    final isStrong =
        password.isNotEmpty && PasswordGenerator.analyze(password).score >= 3;

    return Scaffold(
      body: PastelScreenBackdrop(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const PastelBackButton(),
                    Text(
                      widget.isEditing ? 'Edit Kredensial' : 'Kredensial Baru',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    PastelPillBadge(
                      label: _saving ? '...' : 'Simpan',
                      backgroundColor: palette.lavender,
                      onTap: _saving ? null : _save,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    children: <Widget>[
                      NeobrutalContainer(
                        borderRadius: 20,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              'INFORMASI AKUN',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _nameController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Nama Layanan / Aplikasi',
                                prefixIcon: Icon(Icons.apps_rounded, size: 20),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Nama layanan wajib diisi';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _usernameController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Username / Email',
                                prefixIcon: Icon(
                                  Icons.person_outline_rounded,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Kategori',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: VaultCategories.values.map((category) {
                                final selected = _category == category;
                                return InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () =>
                                      setState(() => _category = category),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    curve: Curves.easeOutCubic,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? palette.mintSoft
                                          : palette.card,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: selected
                                            ? palette.teal
                                            : palette.border,
                                        width: selected ? 1.8 : 1.3,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Icon(
                                          CategoryStyle.iconFor(category),
                                          size: 14,
                                          color: palette.textPrimary,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          category,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                fontWeight: selected
                                                    ? FontWeight.w700
                                                    : FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      NeobrutalContainer(
                        borderRadius: 20,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              'KEAMANAN & DETAIL LAINNYA',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 12),
                            PasswordField(
                              controller: _passwordController,
                              showVerifiedBadge: isStrong,
                              onChanged: (_) => setState(() {}),
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Password wajib diisi';
                                }
                                return null;
                              },
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              child: password.isNotEmpty
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: StrengthMeter(password: password),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            const SizedBox(height: 12),
                            NeobrutalButton(
                              height: 44,
                              onPressed: _openGenerator,
                              icon: Icons.auto_awesome_rounded,
                              backgroundColor: palette.lavenderSoft,
                              foregroundColor: palette.textPrimary,
                              label: 'Acak Password Kuat',
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _urlController,
                              keyboardType: TextInputType.url,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'URL / Situs Web',
                                hintText: 'https://contoh.com',
                                prefixIcon: Icon(Icons.link_rounded, size: 20),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _tagsController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Tag',
                                hintText: 'kerja, penting, pribadi',
                                helperText: 'Pisahkan beberapa tag dengan koma',
                                prefixIcon: Icon(Icons.sell_outlined, size: 20),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _notesController,
                              maxLines: 3,
                              decoration: InputDecoration(
                                labelText: 'Catatan tambahan',
                                alignLabelWithHint: true,
                                prefixIcon: const Icon(
                                  Icons.notes_rounded,
                                  size: 20,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: BorderSide(
                                    color: palette.border,
                                    width: 1.5,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: BorderSide(
                                    color: palette.border,
                                    width: 1.5,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: BorderSide(
                                    color: palette.teal,
                                    width: 2,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: BorderSide(
                                    color: palette.pink,
                                    width: 2,
                                  ),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: BorderSide(
                                    color: palette.pink,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      NeobrutalButton(
                        onPressed: _saving ? null : _save,
                        loading: _saving,
                        trailingIcon: Icons.arrow_forward_rounded,
                        label: _saving ? 'Menyimpan...' : 'Simpan Kredensial',
                      ),
                      if (widget.isEditing) ...<Widget>[
                        const SizedBox(height: 14),
                        Text(
                          'Riwayat password lama akan disimpan otomatis saat '
                          'password diubah (maksimal '
                          '${AppConstants.maxHistoryEntries} entri).',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GeneratorDialog extends StatefulWidget {
  const _GeneratorDialog();

  @override
  State<_GeneratorDialog> createState() => _GeneratorDialogState();
}

class _GeneratorDialogState extends State<_GeneratorDialog> {
  int _length = 20;
  bool _uppercase = true;
  bool _lowercase = true;
  bool _digits = true;
  bool _symbols = true;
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
    setState(() => _password = _generate());
  }

  int get _activePools {
    return <bool>[_uppercase, _lowercase, _digits, _symbols]
        .where((item) => item)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NeoPalette.of(context);

    return AlertDialog(
      title: const Text('Password Generator'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              NeobrutalContainer(
                backgroundColor: palette.lavenderSoft,
                padding: const EdgeInsets.all(14),
                shadowOffset: const Offset(0, 2),
                borderRadius: 16,
                child: SelectableText(
                  _password,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontFamily: 'JetBrainsMono',
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              StrengthMeter(password: _password),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text('Panjang'),
                  PastelPillBadge(
                    label: '$_length karakter',
                    backgroundColor: palette.pink,
                    elevated: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                  ),
                ],
              ),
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
              SwitchListTile(
                value: _uppercase,
                contentPadding: EdgeInsets.zero,
                title: const Text('Huruf kapital (A-Z)'),
                onChanged: _activePools == 1 && _uppercase
                    ? null
                    : (value) {
                        setState(() => _uppercase = value);
                        _regenerate();
                      },
              ),
              SwitchListTile(
                value: _lowercase,
                contentPadding: EdgeInsets.zero,
                title: const Text('Huruf kecil (a-z)'),
                onChanged: _activePools == 1 && _lowercase
                    ? null
                    : (value) {
                        setState(() => _lowercase = value);
                        _regenerate();
                      },
              ),
              SwitchListTile(
                value: _digits,
                contentPadding: EdgeInsets.zero,
                title: const Text('Angka (0-9)'),
                onChanged: _activePools == 1 && _digits
                    ? null
                    : (value) {
                        setState(() => _digits = value);
                        _regenerate();
                      },
              ),
              SwitchListTile(
                value: _symbols,
                contentPadding: EdgeInsets.zero,
                title: const Text('Simbol (!@#...)'),
                onChanged: _activePools == 1 && _symbols
                    ? null
                    : (value) {
                        setState(() => _symbols = value);
                        _regenerate();
                      },
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _regenerate,
          child: const Text('Acak Ulang'),
        ),
        NeobrutalButton(
          expand: false,
          height: 44,
          onPressed: () => Navigator.of(context).pop(_password),
          label: 'Gunakan',
        ),
      ],
    );
  }
}
