import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/neo_palette.dart';
import '../../../core/utils/clipboard_helper.dart';
import '../../../core/widgets/neobrutal.dart';
import '../../../core/widgets/pastel_motion.dart';
import '../../settings/providers/settings_provider.dart';
import '../domain/credential.dart';
import '../providers/vault_provider.dart';
import 'credential_edit_screen.dart';
import 'widgets/category_style.dart';

class CredentialDetailScreen extends StatefulWidget {
  const CredentialDetailScreen({super.key, required this.credentialId});

  final String credentialId;

  @override
  State<CredentialDetailScreen> createState() =>
      _CredentialDetailScreenState();
}

class _CredentialDetailScreenState extends State<CredentialDetailScreen> {
  bool _revealPassword = false;
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy • HH:mm');

  Future<void> _copy(String label, String value) async {
    final seconds = context.read<SettingsProvider>().clipboardSeconds;
    await ClipboardHelper.copy(value, clearAfterSeconds: seconds);
    if (!mounted) return;
    final suffix = seconds > 0
        ? ' Dihapus otomatis dalam $seconds detik.'
        : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label disalin ke clipboard.$suffix')),
    );
  }

  Future<void> _openUrl(String rawUrl) async {
    var uri = Uri.tryParse(rawUrl.trim());
    if (uri == null) {
      _showMessage('URL tidak valid');
      return;
    }
    if (!uri.hasScheme) {
      uri = Uri.tryParse('https://${rawUrl.trim()}');
    }
    if (uri == null) {
      _showMessage('URL tidak valid');
      return;
    }
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) _showMessage('Tidak dapat membuka URL');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _edit(Credential credential) async {
    await Navigator.of(context).push<bool>(
      PastelPageRoute<bool>(
        builder: (_) => CredentialEditScreen(credential: credential),
      ),
    );
  }

  Future<void> _delete(Credential credential) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kredensial?'),
        content: Text(
          '${credential.name} akan dihapus permanen dari brankas.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: NeoPalette.of(context).pink,
              foregroundColor: Colors.black,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final error = await context.read<VaultProvider>().delete(credential.id);
    if (!mounted) return;
    if (error != null) {
      _showMessage(error);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final vault = context.watch<VaultProvider>();
    final settings = context.watch<SettingsProvider>();
    final palette = NeoPalette.of(context);
    final theme = Theme.of(context);
    final index = vault.credentials.indexWhere(
      (item) => item.id == widget.credentialId,
    );
    if (index < 0) {
      return Scaffold(
        body: PastelScreenBackdrop(
          child: SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                  child: Row(
                    children: const <Widget>[PastelBackButton()],
                  ),
                ),
                const Expanded(
                  child: Center(child: Text('Kredensial tidak ditemukan')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final credential = vault.credentials[index];
    final color = CategoryStyle.colorOf(context, credential.category);
    final onColor = CategoryStyle.onColorOf(context);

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
                      'Detail Akun',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Row(
                      children: <Widget>[
                        NeobrutalIconButton(
                          icon: Icons.edit_outlined,
                          tooltip: 'Edit',
                          size: 36,
                          iconSize: 18,
                          onPressed: () => _edit(credential),
                        ),
                        const SizedBox(width: 8),
                        NeobrutalIconButton(
                          icon: Icons.delete_outline_rounded,
                          tooltip: 'Hapus',
                          size: 36,
                          iconSize: 18,
                          backgroundColor: palette.pink,
                          onPressed: () => _delete(credential),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: <Widget>[
                    NeobrutalContainer(
                      backgroundColor: color,
                      padding: const EdgeInsets.all(16),
                      borderRadius: 20,
                      child: Row(
                        children: <Widget>[
                          Hero(
                            tag: 'cred-avatar-${credential.id}',
                            child: Material(
                              type: MaterialType.transparency,
                              child: NeobrutalContainer(
                                backgroundColor: palette.card,
                                padding: EdgeInsets.zero,
                                borderRadius: 16,
                                shadowOffset: const Offset(0, 2),
                                child: SizedBox(
                                  width: 54,
                                  height: 54,
                                  child: Center(
                                    child: Text(
                                      credential.primaryInitial,
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(
                                            color: palette.textPrimary,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  credential.name,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: onColor,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: <Widget>[
                                    PastelPillBadge(
                                      label: credential.category,
                                      backgroundColor: palette.card,
                                      textColor: palette.textPrimary,
                                      elevated: false,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      leading: Icon(
                                        CategoryStyle.iconFor(
                                          credential.category,
                                        ),
                                        size: 12,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                    for (var i = 0;
                                        i < credential.tags.take(3).length;
                                        i++)
                                      PastelPillBadge(
                                        label: credential.tags[i],
                                        backgroundColor: i.isEven
                                            ? palette.lavender
                                            : palette.yellow,
                                        textColor: Colors.black,
                                        elevated: false,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                      ),
                                  ],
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
                          _InfoRow(
                            icon: Icons.person_outline_rounded,
                            label: 'USERNAME / EMAIL',
                            value: credential.username.isEmpty
                                ? 'Belum diisi'
                                : credential.username,
                            trailing: credential.username.isEmpty
                                ? null
                                : NeobrutalIconButton(
                                    icon: Icons.copy_outlined,
                                    tooltip: 'Salin username',
                                    size: 34,
                                    iconSize: 16,
                                    onPressed: () =>
                                        _copy('Username', credential.username),
                                  ),
                          ),
                          const Divider(height: 1),
                          _InfoRow(
                            icon: Icons.key_outlined,
                            label: 'PASSWORD',
                            value: _revealPassword
                                ? credential.password
                                : List.filled(
                                    credential.password.length
                                        .clamp(8, 16)
                                        .toInt(),
                                    '•',
                                  ).join(),
                            monospace: true,
                            animateValue: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                NeobrutalIconButton(
                                  icon: _revealPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  tooltip: _revealPassword
                                      ? 'Sembunyikan'
                                      : 'Tampilkan',
                                  size: 34,
                                  iconSize: 16,
                                  onPressed: () => setState(
                                    () => _revealPassword = !_revealPassword,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                NeobrutalIconButton(
                                  icon: Icons.copy_outlined,
                                  tooltip: 'Salin password',
                                  size: 34,
                                  iconSize: 16,
                                  backgroundColor: palette.teal,
                                  onPressed: () =>
                                      _copy('Password', credential.password),
                                ),
                              ],
                            ),
                          ),
                          if (credential.url.isNotEmpty) ...<Widget>[
                            const Divider(height: 1),
                            _InfoRow(
                              icon: Icons.link_rounded,
                              label: 'URL / SITUS WEB',
                              value: credential.url,
                              onTap: () => _openUrl(credential.url),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  NeobrutalIconButton(
                                    icon: Icons.open_in_new_rounded,
                                    tooltip: 'Buka URL',
                                    size: 34,
                                    iconSize: 16,
                                    onPressed: () => _openUrl(credential.url),
                                  ),
                                  const SizedBox(width: 8),
                                  NeobrutalIconButton(
                                    icon: Icons.copy_outlined,
                                    tooltip: 'Salin URL',
                                    size: 34,
                                    iconSize: 16,
                                    onPressed: () =>
                                        _copy('URL', credential.url),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (settings.clipboardSeconds > 0) ...<Widget>[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: palette.mintSoft,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: palette.teal, width: 1.3),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              Icons.timer_outlined,
                              size: 15,
                              color: palette.textPrimary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Clipboard otomatis dibersihkan dalam '
                                '${settings.clipboardSeconds} detik',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: palette.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (credential.notes.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 14),
                      NeobrutalContainer(
                        borderRadius: 18,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'CATATAN TAMBAHAN',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: palette.textSecondary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              credential.notes,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Text(
                      'Riwayat Password (${credential.history.length})',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (credential.history.isEmpty)
                      NeobrutalContainer(
                        borderRadius: 18,
                        child: Text(
                          'Belum ada perubahan password yang tercatat.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      )
                    else
                      NeobrutalContainer(
                        padding: EdgeInsets.zero,
                        borderRadius: 18,
                        child: Column(
                          children: <Widget>[
                            for (var i = 0; i < credential.history.length; i++)
                              ...<Widget>[
                                _HistoryTile(
                                  entry: credential.history[i],
                                  dateFormat: _dateFormat,
                                  onCopy: () => _copy(
                                    'Password lama',
                                    credential.history[i].password,
                                  ),
                                ),
                                if (i != credential.history.length - 1)
                                  const Divider(height: 1),
                              ],
                          ],
                        ),
                      ),
                    const SizedBox(height: 18),
                    Text(
                      'Terakhir diperbarui '
                      '${_dateFormat.format(credential.updatedAt.toLocal())}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
    this.monospace = false,
    this.animateValue = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;
  final bool monospace;
  final bool animateValue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NeoPalette.of(context);
    final valueText = Text(
      value,
      key: animateValue ? ValueKey<String>(value) : null,
      style: theme.textTheme.bodyMedium?.copyWith(
        fontFamily: monospace ? 'JetBrainsMono' : null,
        fontWeight: monospace ? FontWeight.w700 : FontWeight.w600,
        letterSpacing: monospace ? 1.2 : null,
      ),
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 19, color: palette.teal),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: palette.textSecondary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 3),
                  if (animateValue)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      layoutBuilder: (currentChild, previousChildren) {
                        return Stack(
                          alignment: Alignment.centerLeft,
                          children: <Widget>[
                            ...previousChildren,
                            ?currentChild,
                          ],
                        );
                      },
                      child: valueText,
                    )
                  else
                    valueText,
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatefulWidget {
  const _HistoryTile({
    required this.entry,
    required this.dateFormat,
    required this.onCopy,
  });

  final PasswordHistoryEntry entry;
  final DateFormat dateFormat;
  final VoidCallback onCopy;

  @override
  State<_HistoryTile> createState() => _HistoryTileState();
}

class _HistoryTileState extends State<_HistoryTile> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NeoPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
      child: Row(
        children: <Widget>[
          Icon(Icons.history_rounded, color: palette.teal, size: 19),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.centerLeft,
                      children: <Widget>[
                        ...previousChildren,
                        ?currentChild,
                      ],
                    );
                  },
                  child: Text(
                    _revealed
                        ? widget.entry.password
                        : List.filled(
                            widget.entry.password.length
                                .clamp(8, 16)
                                .toInt(),
                            '•',
                          ).join(),
                    key: ValueKey<bool>(_revealed),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontFamily: 'JetBrainsMono',
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.dateFormat.format(
                    widget.entry.changedAt.toLocal(),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          NeobrutalIconButton(
            icon: _revealed
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            tooltip: _revealed ? 'Sembunyikan' : 'Tampilkan',
            size: 32,
            iconSize: 15,
            onPressed: () => setState(() => _revealed = !_revealed),
          ),
          const SizedBox(width: 6),
          NeobrutalIconButton(
            icon: Icons.copy_outlined,
            tooltip: 'Salin password lama',
            size: 32,
            iconSize: 15,
            onPressed: widget.onCopy,
          ),
        ],
      ),
    );
  }
}
