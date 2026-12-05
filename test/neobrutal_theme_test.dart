import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:secure_vault/core/constants/app_constants.dart';
import 'package:secure_vault/core/constants/categories.dart';
import 'package:secure_vault/core/security/crypto_service.dart';
import 'package:secure_vault/core/security/secure_storage_service.dart';
import 'package:secure_vault/core/theme/app_theme.dart';
import 'package:secure_vault/core/theme/neo_palette.dart';
import 'package:secure_vault/core/widgets/neobrutal.dart';
import 'package:secure_vault/core/widgets/pastel_motion.dart';
import 'package:secure_vault/features/settings/providers/settings_provider.dart';
import 'package:secure_vault/features/vault/data/vault_repository.dart';
import 'package:secure_vault/features/vault/presentation/categories_grid_screen.dart';
import 'package:secure_vault/features/vault/presentation/widgets/category_style.dart';
import 'package:secure_vault/features/vault/providers/vault_provider.dart';

class _StubVaultRepository extends VaultRepository {
  _StubVaultRepository() : super(crypto: CryptoService());
}

class _MemoryStorageService extends SecureStorageService {
  final Map<String, String> _data = <String, String>{};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _data.remove(key);
  }

  @override
  Future<bool> containsKey(String key) async => _data.containsKey(key);
}

void main() {
  testWidgets('neobrutal controls use readable colors on dark surfaces', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Column(
            children: <Widget>[
              NeobrutalIconButton(icon: Icons.settings, onPressed: () {}),
              NeobrutalButton(
                icon: Icons.fingerprint,
                label: 'Biometrik',
                backgroundColor: NeoPalette.dark.card,
                onPressed: () {},
              ),
              NeobrutalIconButton(
                icon: Icons.delete,
                backgroundColor: NeoPalette.dark.coral,
                onPressed: () {},
              ),
              NeobrutalButton(
                icon: Icons.auto_awesome,
                label: 'Acak',
                backgroundColor: NeoPalette.dark.lavenderSoft,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.widget<Icon>(find.byIcon(Icons.settings)).color,
      NeoPalette.dark.textPrimary,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.fingerprint)).color,
      NeoPalette.dark.textPrimary,
    );
    expect(tester.widget<Icon>(find.byIcon(Icons.delete)).color, Colors.black);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.auto_awesome)).color,
      NeoPalette.dark.textPrimary,
    );
  });

  test('NeoPalette.dark foregroundFor picks readable ink on dark vs bright', () {
    const dark = NeoPalette.dark;
    expect(dark.foregroundFor(dark.card), dark.textPrimary);
    expect(dark.foregroundFor(dark.mintSoft), dark.textPrimary);
    expect(dark.foregroundFor(dark.lavenderSoft), dark.textPrimary);
    expect(dark.foregroundFor(dark.pinkSoft), dark.textPrimary);
    expect(dark.foregroundFor(dark.yellowSoft), dark.textPrimary);
    expect(dark.foregroundFor(dark.mintBanner), dark.textPrimary);
    expect(dark.foregroundFor(dark.lavender), Colors.black);
    expect(dark.foregroundFor(dark.pink), Colors.black);
    expect(dark.foregroundFor(dark.teal), Colors.black);
    expect(dark.foregroundFor(dark.yellow), Colors.black);
  });

  test('CategoryStyle adapts banner and soft tint colors in dark mode', () {
    for (final category in VaultCategories.values) {
      final lightColor = CategoryStyle.colorFor(category);
      final darkColor = CategoryStyle.colorFor(
        category,
        brightness: Brightness.dark,
      );
      expect(darkColor, isNot(equals(lightColor)));
      expect(
        ThemeData.estimateBrightnessForColor(darkColor),
        Brightness.dark,
      );
    }
  });

  testWidgets('PastelFloatingNavBar switches active tab in light and dark', (
    tester,
  ) async {
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              bottomNavigationBar: PastelFloatingNavBar(
                currentIndex: selected,
                onChanged: (value) => setState(() => selected = value),
              ),
            );
          },
        ),
      ),
    );

    AlignmentGeometry indicatorAlignment() {
      final alignFinder = find.descendant(
        of: find.byType(PastelFloatingNavBar),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is AnimatedAlign && widget.child is FractionallySizedBox,
        ),
      );
      return tester.widget<AnimatedAlign>(alignFinder).alignment;
    }

    expect(indicatorAlignment(), const Alignment(-1.0, 0.0));

    await tester.tap(find.bySemanticsLabel('Generator'));
    await tester.pumpAndSettle();
    expect(selected, 1);
    expect(indicatorAlignment(), const Alignment(0.0, 0.0));

    await tester.tap(find.bySemanticsLabel('Pengaturan'));
    await tester.pumpAndSettle();
    expect(selected, 2);
    expect(indicatorAlignment(), const Alignment(1.0, 0.0));

    await tester.tap(find.bySemanticsLabel('Brankas'));
    await tester.pumpAndSettle();
    expect(selected, 0);
    expect(indicatorAlignment(), const Alignment(-1.0, 0.0));
  });

  testWidgets('CategoriesGridScreen renders cleanly in dark mode', (
    tester,
  ) async {
    final vault = VaultProvider(repository: _StubVaultRepository());
    await tester.pumpWidget(
      ChangeNotifierProvider<VaultProvider>.value(
        value: vault,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const CategoriesGridScreen(),
        ),
      ),
    );

    expect(find.text('Semua Kategori'), findsOneWidget);
    expect(find.text('Perbankan'), findsOneWidget);
    expect(find.text('Media Sosial'), findsOneWidget);
  });

  test('SettingsProvider persists ThemeMode and toggles light/dark', () async {
    final storage = _MemoryStorageService();
    final settings = SettingsProvider(storage: storage);
    await settings.init();
    expect(settings.themeMode, ThemeMode.system);

    await settings.toggleLightDark(Brightness.light);
    expect(settings.themeMode, ThemeMode.dark);
    expect(await storage.read(AppConstants.keyThemeMode), 'dark');

    await settings.toggleLightDark(Brightness.dark);
    expect(settings.themeMode, ThemeMode.light);
    expect(await storage.read(AppConstants.keyThemeMode), 'light');

    final reloaded = SettingsProvider(storage: storage);
    await reloaded.init();
    expect(reloaded.themeMode, ThemeMode.light);
  });

  testWidgets('Theme toggle button updates MaterialApp brightness', (
    tester,
  ) async {
    final settings = SettingsProvider(storage: _MemoryStorageService());
    await settings.setThemeMode(ThemeMode.light);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsProvider>.value(
        value: settings,
        child: Builder(
          builder: (context) {
            final mode = context.watch<SettingsProvider>().themeMode;
            return MaterialApp(
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: mode,
              home: Builder(
                builder: (innerContext) {
                  final palette = NeoPalette.of(innerContext);
                  return Scaffold(
                    body: NeobrutalIconButton(
                      icon: palette.isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      onPressed: () => innerContext
                          .read<SettingsProvider>()
                          .toggleLightDark(Theme.of(innerContext).brightness),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );

    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();

    expect(settings.themeMode, ThemeMode.dark);
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
  });

  testWidgets('PastelPageRoute pushes and pops smoothly', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: NeobrutalButton(
              label: 'Buka',
              onPressed: () {
                Navigator.of(context).push<void>(
                  PastelPageRoute<void>(
                    builder: (_) => Scaffold(
                      body: Center(
                        child: PastelBackButton(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    final gesture = await tester.press(find.text('Buka'));
    await tester.pump(const Duration(milliseconds: 60));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(PastelBackButton), findsOneWidget);
    await tester.tap(find.byType(PastelBackButton));
    await tester.pumpAndSettle();

    expect(find.text('Buka'), findsOneWidget);
  });

  testWidgets('PastelAnimatedTabStack switches tabs without losing state', (
    tester,
  ) async {
    var currentIndex = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: PastelAnimatedTabStack(
                index: currentIndex,
                children: const <Widget>[
                  Center(child: Text('Tab 0')),
                  Center(child: Text('Tab 1')),
                  Center(child: Text('Tab 2')),
                ],
              ),
              bottomNavigationBar: PastelFloatingNavBar(
                currentIndex: currentIndex,
                onChanged: (value) => setState(() => currentIndex = value),
              ),
            );
          },
        ),
      ),
    );

    double opacityOf(String text) {
      final ancestor = find.ancestor(
        of: find.text(text),
        matching: find.byType(AnimatedOpacity),
      );
      return tester.widget<AnimatedOpacity>(ancestor.first).opacity;
    }

    await tester.tap(find.bySemanticsLabel('Pengaturan'));
    await tester.pumpAndSettle();
    expect(currentIndex, 2);
    expect(opacityOf('Tab 2'), 1.0);
    expect(opacityOf('Tab 0'), 0.0);

    await tester.tap(find.bySemanticsLabel('Brankas'));
    await tester.pumpAndSettle();
    expect(currentIndex, 0);
    expect(opacityOf('Tab 0'), 1.0);
    expect(opacityOf('Tab 2'), 0.0);

    await tester.tap(find.bySemanticsLabel('Generator'));
    await tester.pumpAndSettle();
    expect(currentIndex, 1);
    expect(opacityOf('Tab 1'), 1.0);
    expect(opacityOf('Tab 2'), 0.0);
  });
}
