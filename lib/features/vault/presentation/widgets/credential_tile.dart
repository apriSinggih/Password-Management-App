import 'package:flutter/material.dart';

import '../../../../core/theme/neo_palette.dart';
import '../../../../core/widgets/neobrutal.dart';
import '../../domain/credential.dart';
import 'category_style.dart';

class CredentialTile extends StatelessWidget {
  const CredentialTile({
    super.key,
    required this.credential,
    required this.onTap,
    this.onCopyPassword,
  });

  final Credential credential;
  final VoidCallback onTap;
  final VoidCallback? onCopyPassword;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = NeoPalette.of(context);
    final color = CategoryStyle.colorOf(context, credential.category);
    final onColor = CategoryStyle.onColorOf(context);

    return NeobrutalContainer(
      onTap: onTap,
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: <Widget>[
          Hero(
            tag: 'cred-avatar-${credential.id}',
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: palette.border, width: 1.5),
                ),
                child: Text(
                  credential.primaryInitial,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: onColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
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
                const SizedBox(height: 2),
                Text(
                  credential.username.isEmpty
                      ? credential.category
                      : '${credential.username} • ${credential.category}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                if (credential.tags.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: credential.tags.take(3).map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: palette.muted,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: palette.border,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          tag,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (onCopyPassword != null)
            NeobrutalIconButton(
              icon: Icons.copy_outlined,
              tooltip: 'Salin password',
              backgroundColor: palette.mintSoft,
              foregroundColor: palette.textPrimary,
              size: 36,
              iconSize: 17,
              onPressed: onCopyPassword,
            )
          else
            Icon(
              Icons.chevron_right_rounded,
              color: palette.textPrimary,
              size: 22,
            ),
        ],
      ),
    );
  }
}
