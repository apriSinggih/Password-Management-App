import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/categories.dart';
import '../../../core/theme/neo_palette.dart';
import '../../../core/utils/clipboard_helper.dart';
import '../../../core/utils/password_generator.dart';
import '../../../core/widgets/neobrutal.dart';
import '../../../core/widgets/pastel_motion.dart';
import '../../auth/providers/auth_provider.dart';
import '../../settings/providers/settings_provider.dart';
import '../domain/credential.dart';
import '../providers/vault_provider.dart';
import 'categories_grid_screen.dart';
import 'credential_detail_screen.dart';
import 'credential_edit_screen.dart';
import 'widgets/category_style.dart';
import 'widgets/credential_tile.dart';

class VaultHomeScreen extends StatefulWidget {
  const VaultHomeScreen({super.key});

  @override
  State<VaultHomeScreen> createState() => _VaultHomeScreenState();
}

class _VaultHomeScreenState extends State<VaultHomeScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<VaultProvider>().search,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor([Credential? credential]) async {
    final saved = await Navigator.of(context).push<bool>(
      PastelPageRoute<bool>(
        builder: (_) => CredentialEditScreen(credential: credential),
      ),
    );
    if (!mounted || saved != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          credential == null
              ? 'Kredensial berhasil ditambahkan'
              : 'Perubahan berhasil disimpan',
        ),
      ),
    );
  }

  void _openDetail(Credential credential) {
    Navigator.of(context).push(
      PastelPageRoute<void>(
        builder: (_) => CredentialDetailScreen(credentialId: credential.id),
      ),
    );
  }

  void _openCategoriesGrid() {
    Navigator.of(context).push(
      PastelPageRoute<void>(
        builder: (_) => const CategoriesGridScreen(),
      ),
    );
  }

  Future<void> _copyPassword(Credential credential) async {
    final seconds = context.read<SettingsProvider>().clipboardSeconds;
    await ClipboardHelper.copy(
      credential.password,
      clearAfterSeconds: seconds,
    );
    if (!mounted) return;
    final suffix = seconds > 0
        ? ' Dihapus otomatis dalam $seconds detik.'
        : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Password ${credential.name} disalin.$suffix')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vault = context.watch<VaultProvider>();
    final auth = context.read<AuthProvider>();
    final theme = Theme.of(context);
    final palette = NeoPalette.of(context);

    return Scaffold(
      body: PastelScreenBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        NeobrutalContainer(
                          backgroundColor: palette.lavender,
                          borderRadius: 999,
                          shadowOffset: const Offset(0, 2),
                          padding: const EdgeInsets.all(8),
                          child: const Icon(
                            Icons.shield_outlined,
                            size: 18,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'SecureVault',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: <Widget>[
                        PastelPillBadge(
                          label: 'Tambah',
                          backgroundColor: palette.pink,
                          leading: const Icon(
                            Icons.add_rounded,
                            size: 16,
                            color: Colors.black,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          onTap: () => _openEditor(),
                        ),
                        const SizedBox(width: 8),
                        NeobrutalIconButton(
                          icon: palette.isDark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          tooltip: palette.isDark
                              ? 'Ganti ke mode terang'
                              : 'Ganti ke mode gelap',
                          backgroundColor: palette.isDark
                              ? palette.yellowSoft
                              : palette.card,
                          size: 36,
                          iconSize: 18,
                          onPressed: () => context
                              .read<SettingsProvider>()
                              .toggleLightDark(Theme.of(context).brightness),
                        ),
                        const SizedBox(width: 8),
                        NeobrutalIconButton(
                          icon: Icons.lock_outline_rounded,
                          tooltip: 'Kunci brankas',
                          size: 36,
                          iconSize: 18,
                          onPressed: auth.lock,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: NeobrutalContainer(
                  borderRadius: 999,
                  shadowColor: palette.teal,
                  shadowOffset: const Offset(0, 3),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: SizedBox(
                    height: 44,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: palette.textPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: vault.setSearch,
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: 'Cari layanan, email, atau tag...',
                              filled: false,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              errorBorder: InputBorder.none,
                              focusedErrorBorder: InputBorder.none,
                              suffixIcon: vault.search.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Hapus pencarian',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        vault.setSearch('');
                                      },
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: vault.categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = vault.categories[index];
                    final selected = vault.selectedCategory == category;
                    final count = vault.countForCategory(category);
                    final label = category == VaultCategories.all
                        ? '$category ($count)'
                        : count > 0
                        ? '$category ($count)'
                        : category;
                    return Center(
                      child: PastelPillBadge(
                        label: label,
                        backgroundColor: selected
                            ? palette.lavender
                            : palette.card,
                        leading: category == VaultCategories.all
                            ? null
                            : Icon(
                                CategoryStyle.iconFor(category),
                                size: 15,
                                color: selected
                                    ? Colors.black
                                    : palette.textPrimary,
                              ),
                        onTap: () => vault.setCategory(category),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: _buildBody(vault, theme, palette),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    VaultProvider vault,
    ThemeData theme,
    NeoPalette palette,
  ) {
    if (vault.isLoading && vault.credentials.isEmpty) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 3));
    }

    if (vault.error != null && vault.credentials.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: NeobrutalContainer(
            backgroundColor: palette.pinkSoft,
            child: Text(
              vault.error!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
    }

    final items = vault.filteredCredentials;

    if (items.isEmpty) {
      final hasAny = vault.credentials.isNotEmpty;
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 116),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              NeobrutalContainer(
                backgroundColor: palette.lavender,
                padding: const EdgeInsets.all(22),
                borderRadius: 24,
                child: Icon(
                  hasAny ? Icons.search_off_rounded : Icons.shield_outlined,
                  size: 48,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                hasAny ? 'Tidak ada hasil' : 'Brankas masih kosong',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                hasAny
                    ? 'Coba kata kunci atau kategori lain, atau jelajahi semua kategori.'
                    : 'Tambahkan akun pertama Anda dan mulai simpan '
                          'kredensial secara aman dan offline.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              if (!hasAny)
                NeobrutalButton(
                  expand: false,
                  onPressed: () => _openEditor(),
                  icon: Icons.add_rounded,
                  label: 'Tambah Kredensial',
                )
              else
                NeobrutalButton(
                  expand: false,
                  backgroundColor: palette.card,
                  onPressed: _openCategoriesGrid,
                  icon: Icons.grid_view_rounded,
                  label: 'Lihat Semua Kategori',
                ),
            ],
          ),
        ),
      );
    }

    final showHighlights =
        vault.search.trim().isEmpty &&
        vault.selectedCategory == VaultCategories.all;
    final featuredItems = items.take(4).toList();
    final quickGridItems = items.length >= 2 ? items.take(2).toList() : null;

    return RefreshIndicator(
      onRefresh: vault.load,
      color: palette.teal,
      backgroundColor: palette.card,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 6, 0, 116),
        children: <Widget>[
          if (showHighlights) ...<Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Akses Cepat',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _openCategoriesGrid,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Text(
                        'Lihat Semua',
                        style: theme.textTheme.labelMedium?.copyWith(
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 162,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: featuredItems.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final cred = featuredItems[index];
                  return _FeaturedCredentialCard(
                    credential: cred,
                    onTap: () => _openDetail(cred),
                    onCopy: () => _copyPassword(cred),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  showHighlights ? 'Kredensial Terbaru' : 'Hasil Brankas',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                PastelPillBadge(
                  label: '${items.length} Tersimpan',
                  backgroundColor: palette.card,
                  onTap: _openCategoriesGrid,
                  leading: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: palette.yellow,
                      shape: BoxShape.circle,
                      border: Border.all(color: palette.border, width: 1),
                    ),
                    child: const Icon(
                      Icons.shield_outlined,
                      size: 9,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (showHighlights && quickGridItems != null) ...<Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _QuickSquareCard(
                      credential: quickGridItems[0],
                      onTap: () => _openDetail(quickGridItems[0]),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickSquareCard(
                      credential: quickGridItems[1],
                      onTap: () => _openDetail(quickGridItems[1]),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: <Widget>[
                for (var i = 0; i < items.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == items.length - 1 ? 0 : 12,
                    ),
                    child: PastelStaggeredEntrance(
                      index: i.clamp(0, 5),
                      offsetY: 10,
                      child: CredentialTile(
                        credential: items[i],
                        onTap: () => _openDetail(items[i]),
                        onCopyPassword: () => _copyPassword(items[i]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedCredentialCard extends StatelessWidget {
  const _FeaturedCredentialCard({
    required this.credential,
    required this.onTap,
    required this.onCopy,
  });

  final Credential credential;
  final VoidCallback onTap;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    final theme = Theme.of(context);
    final bannerColor = CategoryStyle.colorOf(context, credential.category);
    final strength = PasswordGenerator.analyze(credential.password);

    return SizedBox(
      width: 248,
      child: NeobrutalSurface(
        onTap: onTap,
        borderRadius: 18,
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              height: 76,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bannerColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.border, width: 1.2),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: strength.score >= 3
                          ? palette.mint
                          : palette.yellow,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: palette.border, width: 1.2),
                    ),
                    child: Text(
                      strength.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  PastelPillBadge(
                    label: 'Salin',
                    backgroundColor: palette.card,
                    elevated: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    leading: Icon(
                      Icons.copy_outlined,
                      size: 12,
                      color: palette.textPrimary,
                    ),
                    onTap: onCopy,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.lavender,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: palette.border, width: 1.5),
                  ),
                  child: Text(
                    credential.primaryInitial,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        credential.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        credential.username.isEmpty
                            ? credential.category
                            : credential.username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickSquareCard extends StatelessWidget {
  const _QuickSquareCard({
    required this.credential,
    required this.onTap,
  });

  final Credential credential;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    final theme = Theme.of(context);

    return NeobrutalSurface(
      onTap: onTap,
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: CategoryStyle.colorOf(context, credential.category),
              shape: BoxShape.circle,
              border: Border.all(color: palette.border, width: 1.3),
            ),
            child: Icon(
              CategoryStyle.iconFor(credential.category),
              size: 18,
              color: CategoryStyle.onColorOf(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            credential.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            credential.category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
