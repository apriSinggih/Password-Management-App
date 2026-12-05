import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/neo_palette.dart';
import 'core/widgets/neobrutal.dart';
import 'core/widgets/pastel_motion.dart';
import 'features/auth/presentation/lock_screen.dart';
import 'features/auth/presentation/setup_screen.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/settings/providers/settings_provider.dart';
import 'features/vault/presentation/generator_screen.dart';
import 'features/vault/presentation/vault_home_screen.dart';

class SecureVaultApp extends StatelessWidget {
  const SecureVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<SettingsProvider, ThemeMode>(
      (settings) => settings.themeMode,
    );
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      themeAnimationDuration: const Duration(milliseconds: 280),
      themeAnimationCurve: Curves.easeOutCubic,
      home: const _AppGate(),
    );
  }
}

class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthProvider, AuthStatus>(
      (auth) => auth.status,
    );

    final Widget screen;
    switch (status) {
      case AuthStatus.initializing:
        final palette = NeoPalette.of(context);
        screen = Scaffold(
          key: const ValueKey<AuthStatus>(AuthStatus.initializing),
          body: PastelScreenBackdrop(
            child: Center(
              child: NeobrutalContainer(
                backgroundColor: palette.lavender,
                borderRadius: 999,
                padding: const EdgeInsets.all(22),
                child: const SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 3.5,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        );
      case AuthStatus.needsSetup:
        screen = const SetupScreen(
          key: ValueKey<AuthStatus>(AuthStatus.needsSetup),
        );
      case AuthStatus.locked:
        screen = const LockScreen(
          key: ValueKey<AuthStatus>(AuthStatus.locked),
        );
      case AuthStatus.unlocked:
        screen = const MainShell(
          key: ValueKey<AuthStatus>(AuthStatus.unlocked),
        );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.97, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
      child: screen,
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  int _index = 0;
  Timer? _inactivityTimer;
  DateTime? _backgroundedAt;
  late final AuthProvider _auth;
  late int _timeoutSeconds;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _auth = context.read<AuthProvider>();
    _timeoutSeconds = _auth.autoLockSeconds;
    _auth.addListener(_handleAuthChange);
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    _scheduleInactivityLock();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _auth.removeListener(_handleAuthChange);
    _inactivityTimer?.cancel();
    super.dispose();
  }

  void _handleAuthChange() {
    if (!mounted) return;
    if (_auth.autoLockSeconds != _timeoutSeconds) {
      _timeoutSeconds = _auth.autoLockSeconds;
      _scheduleInactivityLock();
    }
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) _onUserInteraction();
    return false;
  }

  void _scheduleInactivityLock() {
    _inactivityTimer?.cancel();
    if (!_auth.isUnlocked || _timeoutSeconds <= 0) return;
    _inactivityTimer = Timer(Duration(seconds: _timeoutSeconds), () {
      if (mounted && _auth.isUnlocked) _auth.lock();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgroundedAt ??= DateTime.now();
      return;
    }

    if (state == AppLifecycleState.resumed) {
      final backgroundedAt = _backgroundedAt;
      _backgroundedAt = null;
      if (backgroundedAt != null && _auth.isUnlocked) {
        final elapsed = DateTime.now().difference(backgroundedAt).inSeconds;
        if (_timeoutSeconds == 0 || elapsed >= _timeoutSeconds) {
          _auth.lock();
          return;
        }
      }
      _scheduleInactivityLock();
    }
  }

  void _onUserInteraction() {
    if (_auth.isUnlocked) _scheduleInactivityLock();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _onUserInteraction(),
        child: PastelAnimatedTabStack(
          index: _index,
          children: const <Widget>[
            VaultHomeScreen(),
            GeneratorScreen(),
            SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: PastelFloatingNavBar(
          currentIndex: _index,
          onChanged: (value) => setState(() => _index = value),
        ),
      ),
    );
  }
}
