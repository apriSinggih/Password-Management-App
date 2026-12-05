import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/categories.dart';
import '../../../core/theme/neo_palette.dart';
import '../../../core/utils/password_generator.dart';
import '../../../core/widgets/neobrutal.dart';
import '../../../core/widgets/pastel_motion.dart';
import '../domain/credential.dart';
import '../providers/vault_provider.dart';
import 'widgets/category_style.dart';

class CategoriesGridScreen extends StatelessWidget {
  const CategoriesGridScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vault = context.watch<VaultProvider>();
    final palette = NeoPalette.of(context);
    final theme = Theme.of(context);

    final total = vault.credentials.length;
    final strongCount = vault.credentials
        .where((item) => PasswordGenerator.analyze(item.password).score >= 3)
        .length;

    final categories = VaultCategories.values;
    final leftCategories = <String>[];
    final rightCategories = <String>[];
    for (var i = 0; i < categories.length; i++) {
      if (i.isEven) {
        leftCategories.add(categories[i]);
      } else {
        rightCategories.add(categories[i]);
      }
    }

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
                    PastelPillBadge(
                      label: total == 0
                          ? 'Brankas Kosong'
                          : '$strongCount/$total Kuat',
                      backgroundColor: palette.card,
                      leading: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: palette.mint,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: palette.border,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Semua Kategori',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: palette.textPrimary,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          children: <Widget>[
                            for (var i = 0; i < leftCategories.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: PastelStaggeredEntrance(
                                  index: i * 2,
                                  child: _CategoryGridCard(
                                    category: leftCategories[i],
                                    items: _itemsFor(
                                      vault.credentials,
                                      leftCategories[i],
                                    ),
                                    bannerHeight: i == 0 ? 96 : 86,
                                    onTap: () {
                                      vault.setCategory(leftCategories[i]);
                                      Navigator.of(context).pop();
                                    },
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          children: <Widget>[
                            for (var i = 0; i < rightCategories.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: PastelStaggeredEntrance(
                                  index: i * 2 + 1,
                                  child: _CategoryGridCard(
                                    category: rightCategories[i],
                                    items: _itemsFor(
                                      vault.credentials,
                                      rightCategories[i],
                                    ),
                                    bannerHeight: i == 0 ? 78 : 88,
                                    onTap: () {
                                      vault.setCategory(rightCategories[i]);
                                      Navigator.of(context).pop();
                                    },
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
            ],
          ),
        ),
      ),
    );
  }

  List<Credential> _itemsFor(List<Credential> all, String category) {
    return all.where((item) => item.category == category).toList();
  }
}

class _CategoryGridCard extends StatelessWidget {
  const _CategoryGridCard({
    required this.category,
    required this.items,
    required this.bannerHeight,
    required this.onTap,
  });

  final String category;
  final List<Credential> items;
  final double bannerHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    final theme = Theme.of(context);
    final bannerColor = CategoryStyle.colorOf(context, category);
    final softTint = CategoryStyle.softTintOf(context, category);
    final blobAlpha = palette.isDark ? 0.08 : 0.35;
    final previewText = items.isEmpty
        ? 'Belum ada kredensial tersimpan'
        : items.take(3).map((item) => item.name).join(', ');

    return NeobrutalSurface(
      onTap: onTap,
      borderRadius: 18,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Container(
                  height: bannerHeight,
                  decoration: BoxDecoration(
                    color: bannerColor,
                    border: Border(
                      bottom: BorderSide(color: palette.border, width: 1.2),
                    ),
                  ),
                  child: Stack(
                    children: <Widget>[
                      Positioned(
                        right: -12,
                        top: -12,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: blobAlpha),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 26,
                        bottom: 12,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: blobAlpha),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  bottom: -20,
                  child: NeobrutalContainer(
                    backgroundColor: palette.card,
                    borderRadius: 999,
                    shadowOffset: const Offset(0, 2),
                    padding: const EdgeInsets.all(10),
                    child: Icon(
                      CategoryStyle.iconFor(category),
                      size: 18,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 28, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: softTint,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: palette.border, width: 1),
                    ),
                    child: Text(
                      CategoryStyle.defaultTagFor(category),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: palette.foregroundFor(softTint),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    previewText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${items.length} Akun Tersimpan',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
