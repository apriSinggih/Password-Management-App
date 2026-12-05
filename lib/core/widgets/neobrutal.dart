import 'package:flutter/material.dart';

import '../theme/neo_palette.dart';

class NeobrutalSurface extends StatefulWidget {
  const NeobrutalSurface({
    super.key,
    required this.child,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.shadowColor,
    this.borderWidth = 1.5,
    this.shadowOffset = const Offset(0, 3),
    this.borderRadius = 20,
    this.padding = const EdgeInsets.all(16),
    this.width,
    this.height,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? shadowColor;
  final double borderWidth;
  final Offset shadowOffset;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? height;

  @override
  State<NeobrutalSurface> createState() => _NeobrutalSurfaceState();
}

class _NeobrutalSurfaceState extends State<NeobrutalSurface> {
  bool _pressed = false;

  bool get _enabled => widget.onTap != null;

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    final background = widget.backgroundColor ?? palette.card;
    final border = widget.borderColor ?? palette.border;
    final shadow = widget.shadowColor ?? palette.shadow;
    final offset = widget.shadowOffset;
    final radius = BorderRadius.circular(widget.borderRadius);

    final foreground = AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(
        _pressed ? offset.dx : 0,
        _pressed ? offset.dy : 0,
        0,
      ),
      margin: EdgeInsets.only(right: offset.dx, bottom: offset.dy),
      padding: widget.padding,
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: background,
        borderRadius: radius,
        border: Border.all(color: border, width: widget.borderWidth),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: widget.child,
      ),
    );

    final content = Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: <Widget>[
        Positioned.fill(
          child: Container(
            margin: EdgeInsets.only(left: offset.dx, top: offset.dy),
            decoration: BoxDecoration(color: shadow, borderRadius: radius),
          ),
        ),
        foreground,
      ],
    );

    if (!_enabled) return content;

    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: content,
      ),
    );
  }
}

class NeobrutalContainer extends StatelessWidget {
  const NeobrutalContainer({
    super.key,
    required this.child,
    this.backgroundColor,
    this.borderColor,
    this.shadowColor,
    this.borderWidth = 1.5,
    this.shadowOffset = const Offset(0, 3),
    this.borderRadius = 20,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? shadowColor;
  final double borderWidth;
  final Offset shadowOffset;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return NeobrutalSurface(
      onTap: onTap,
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      shadowColor: shadowColor,
      borderWidth: borderWidth,
      shadowOffset: shadowOffset,
      borderRadius: borderRadius,
      padding: padding,
      child: child,
    );
  }
}

class NeobrutalButton extends StatelessWidget {
  const NeobrutalButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.backgroundColor,
    this.foregroundColor,
    this.loading = false,
    this.expand = true,
    this.height = 50,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool loading;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    final enabled = onPressed != null && !loading;
    final background = enabled
        ? (backgroundColor ?? palette.lavender)
        : palette.muted;
    final foreground = enabled
        ? (foregroundColor ?? palette.foregroundFor(background))
        : palette.textSecondary;

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (loading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: foreground,
            ),
          )
        else if (icon != null)
          Icon(icon, size: 19, color: foreground),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (!loading && trailingIcon != null) ...<Widget>[
          const SizedBox(width: 8),
          Icon(trailingIcon, size: 19, color: foreground),
        ],
      ],
    );

    return NeobrutalSurface(
      onTap: enabled ? onPressed : null,
      backgroundColor: background,
      borderColor: palette.border,
      borderWidth: 1.5,
      shadowOffset: const Offset(0, 3),
      borderRadius: 999,
      width: expand ? double.infinity : null,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: child,
    );
  }
}

class NeobrutalIconButton extends StatelessWidget {
  const NeobrutalIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.size = 40,
    this.iconSize = 19,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    final enabled = onPressed != null;
    final background = enabled
        ? (backgroundColor ?? palette.card)
        : palette.muted;
    final foreground = enabled
        ? (foregroundColor ?? palette.foregroundFor(background))
        : palette.textSecondary;

    final button = NeobrutalSurface(
      onTap: enabled ? onPressed : null,
      backgroundColor: background,
      borderColor: palette.border,
      borderWidth: 1.5,
      shadowOffset: const Offset(0, 2),
      borderRadius: 999,
      width: size,
      height: size,
      padding: EdgeInsets.zero,
      child: Icon(icon, size: iconSize, color: foreground),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class PastelScreenBackdrop extends StatelessWidget {
  const PastelScreenBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    return Stack(
      children: <Widget>[
        Positioned.fill(child: ColoredBox(color: palette.canvas)),
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: 104,
          child: ColoredBox(color: palette.subtleStrip),
        ),
        child,
      ],
    );
  }
}

class PastelPillBadge extends StatelessWidget {
  const PastelPillBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
    this.leading,
    this.trailing,
    this.elevated = true,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  });

  final String label;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;
  final Widget? leading;
  final Widget? trailing;
  final bool elevated;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    final bg = backgroundColor ?? palette.card;
    final fg = textColor ?? palette.foregroundFor(bg);

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (leading != null) ...<Widget>[
          leading!,
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: 4),
          trailing!,
        ],
      ],
    );

    if (!elevated && onTap == null) {
      return Container(
        padding: padding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: borderColor ?? palette.border,
            width: 1.5,
          ),
        ),
        child: row,
      );
    }

    return NeobrutalSurface(
      onTap: onTap,
      backgroundColor: bg,
      borderColor: borderColor ?? palette.border,
      borderWidth: 1.5,
      shadowOffset: elevated ? const Offset(0, 2) : Offset.zero,
      borderRadius: 999,
      padding: padding,
      child: row,
    );
  }
}

class PastelBackButton extends StatelessWidget {
  const PastelBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    return NeobrutalIconButton(
      icon: Icons.arrow_back_rounded,
      tooltip: 'Kembali',
      backgroundColor: palette.lavender,
      foregroundColor: Colors.black,
      size: 40,
      iconSize: 20,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
    );
  }
}

class PastelFloatingNavBar extends StatelessWidget {
  const PastelFloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    const items = <({String label, IconData icon, IconData activeIcon})>[
      (
        label: 'Brankas',
        icon: Icons.shield_outlined,
        activeIcon: Icons.shield,
      ),
      (
        label: 'Generator',
        icon: Icons.auto_awesome_outlined,
        activeIcon: Icons.auto_awesome,
      ),
      (
        label: 'Pengaturan',
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings,
      ),
    ];

    final activeBorderColor =
        palette.isDark ? const Color(0xFF14131A) : palette.border;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: NeobrutalSurface(
        backgroundColor: palette.navBarBg,
        borderColor: palette.navBarBorder,
        borderWidth: 1.5,
        shadowOffset: const Offset(0, 3),
        borderRadius: 999,
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List<Widget>.generate(items.length, (index) {
            final item = items[index];
            final selected = index == currentIndex;
            if (selected) {
              return NeobrutalSurface(
                onTap: () => onChanged(index),
                backgroundColor: palette.lavender,
                borderColor: activeBorderColor,
                borderWidth: 1.5,
                shadowOffset: const Offset(0, 2),
                borderRadius: 999,
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(item.activeIcon, size: 19, color: Colors.black),
                    const SizedBox(width: 8),
                    Text(
                      item.label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Semantics(
              button: true,
              label: item.label,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => onChanged(index),
                child: SizedBox(
                  width: 64,
                  height: 44,
                  child: Icon(
                    item.icon,
                    size: 22,
                    color: palette.navBarInactiveIcon,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
