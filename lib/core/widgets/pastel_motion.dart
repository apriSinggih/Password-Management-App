import 'package:flutter/material.dart';

class PastelPageRoute<T> extends PageRouteBuilder<T> {
  PastelPageRoute({
    required WidgetBuilder builder,
    super.settings,
  }) : super(
         transitionDuration: const Duration(milliseconds: 280),
         reverseTransitionDuration: const Duration(milliseconds: 220),
         pageBuilder: (context, animation, secondaryAnimation) =>
             builder(context),
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           return _buildPastelTransition(
             context,
             animation,
             secondaryAnimation,
             child,
           );
         },
       );
}

class PastelPageTransitionsBuilder extends PageTransitionsBuilder {
  const PastelPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _buildPastelTransition(
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

Widget _buildPastelTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
    return child;
  }

  final enter = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  final exit = CurvedAnimation(
    parent: secondaryAnimation,
    curve: Curves.easeOutCubic,
  );

  return SlideTransition(
    position: Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.04, 0),
    ).animate(exit),
    child: FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(enter),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.06, 0),
          end: Offset.zero,
        ).animate(enter),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.985, end: 1.0).animate(enter),
          child: child,
        ),
      ),
    ),
  );
}

class PastelStaggeredEntrance extends StatelessWidget {
  const PastelStaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.offsetY = 12,
  });

  final Widget child;
  final int index;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return child;
    }

    final clampedIndex = index.clamp(0, 6);
    final delayMs = clampedIndex * 40;
    final totalMs = 300 + delayMs;
    final startFraction = delayMs / totalMs;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(startFraction, 1.0, curve: Curves.easeOutCubic),
      builder: (context, value, widgetChild) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * offsetY),
            child: widgetChild,
          ),
        );
      },
      child: child,
    );
  }
}

class PastelAnimatedTabStack extends StatefulWidget {
  const PastelAnimatedTabStack({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<PastelAnimatedTabStack> createState() => _PastelAnimatedTabStackState();
}

class _PastelAnimatedTabStackState extends State<PastelAnimatedTabStack> {
  int _previousIndex = 0;

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.index;
  }

  @override
  void didUpdateWidget(covariant PastelAnimatedTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _previousIndex = oldWidget.index;
    }
  }

  @override
  Widget build(BuildContext context) {
    final movingForward = widget.index >= _previousIndex;

    return Stack(
      fit: StackFit.expand,
      children: List<Widget>.generate(widget.children.length, (i) {
        final active = i == widget.index;
        final inactiveOffset = movingForward
            ? const Offset(-0.03, 0)
            : const Offset(0.03, 0);

        return IgnorePointer(
          ignoring: !active,
          child: AnimatedOpacity(
            opacity: active ? 1 : 0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: AnimatedSlide(
              offset: active ? Offset.zero : inactiveOffset,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: TickerMode(
                enabled: active,
                child: widget.children[i],
              ),
            ),
          ),
        );
      }),
    );
  }
}
