import 'package:flutter/material.dart';

import '../../../../core/constants/categories.dart';
import '../../../../core/theme/neo_palette.dart';

class CategoryStyle {
  static IconData iconFor(String category) {
    switch (category) {
      case VaultCategories.social:
        return Icons.groups_outlined;
      case VaultCategories.banking:
        return Icons.account_balance_outlined;
      case VaultCategories.work:
        return Icons.work_outline;
      case VaultCategories.entertainment:
        return Icons.movie_outlined;
      case VaultCategories.shopping:
        return Icons.shopping_bag_outlined;
      case VaultCategories.email:
        return Icons.alternate_email;
      default:
        return Icons.vpn_key_outlined;
    }
  }

  static Color colorFor(
    String category, {
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      switch (category) {
        case VaultCategories.banking:
          return const Color(0xFF1F4544);
        case VaultCategories.social:
          return const Color(0xFF4A2B30);
        case VaultCategories.work:
          return const Color(0xFF35274D);
        case VaultCategories.email:
          return const Color(0xFF463C1E);
        case VaultCategories.entertainment:
          return const Color(0xFF203F41);
        case VaultCategories.shopping:
          return const Color(0xFF45282E);
        default:
          return const Color(0xFF2B2A38);
      }
    }

    switch (category) {
      case VaultCategories.banking:
        return const Color(0xFF8EDBD4);
      case VaultCategories.social:
        return const Color(0xFFFBC6C4);
      case VaultCategories.work:
        return const Color(0xFFDFC8FA);
      case VaultCategories.email:
        return const Color(0xFFFDEBA2);
      case VaultCategories.entertainment:
        return const Color(0xFFB4EAE5);
      case VaultCategories.shopping:
        return const Color(0xFFF9B9B7);
      default:
        return const Color(0xFFE5F7F5);
    }
  }

  static Color softTintFor(
    String category, {
    Brightness brightness = Brightness.light,
  }) {
    if (brightness == Brightness.dark) {
      switch (category) {
        case VaultCategories.banking:
          return const Color(0xFF1A3435);
        case VaultCategories.social:
          return const Color(0xFF3B2228);
        case VaultCategories.work:
          return const Color(0xFF2B213D);
        case VaultCategories.email:
          return const Color(0xFF38301B);
        case VaultCategories.entertainment:
          return const Color(0xFF1A3234);
        case VaultCategories.shopping:
          return const Color(0xFF3A2228);
        default:
          return const Color(0xFF262534);
      }
    }

    switch (category) {
      case VaultCategories.banking:
        return const Color(0xFFE5F7F5);
      case VaultCategories.social:
        return const Color(0xFFFEECEB);
      case VaultCategories.work:
        return const Color(0xFFF2E8FE);
      case VaultCategories.email:
        return const Color(0xFFFEF7D6);
      case VaultCategories.entertainment:
        return const Color(0xFFE5F7F5);
      case VaultCategories.shopping:
        return const Color(0xFFFEECEB);
      default:
        return const Color(0xFFF4F3F8);
    }
  }

  static Color colorOf(BuildContext context, String category) {
    return colorFor(category, brightness: Theme.of(context).brightness);
  }

  static Color softTintOf(BuildContext context, String category) {
    return softTintFor(category, brightness: Theme.of(context).brightness);
  }

  static Color onColorOf(BuildContext context) {
    final palette = NeoPalette.of(context);
    return palette.isDark ? palette.textPrimary : Colors.black;
  }

  static String defaultTagFor(String category) {
    switch (category) {
      case VaultCategories.banking:
        return 'AES-256';
      case VaultCategories.social:
        return 'Populer';
      case VaultCategories.work:
        return '2FA Aktif';
      case VaultCategories.email:
        return 'Terverifikasi';
      case VaultCategories.entertainment:
        return 'Streaming';
      case VaultCategories.shopping:
        return 'Belanja';
      default:
        return 'Terenkripsi';
    }
  }
}
