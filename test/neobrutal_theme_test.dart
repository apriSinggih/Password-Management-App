import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:secure_vault/core/constants/categories.dart';
import 'package:secure_vault/core/security/crypto_service.dart';
import 'package:secure_vault/core/theme/app_theme.dart';
import 'package:secure_vault/core/theme/neo_palette.dart';
import 'package:secure_vault/core/widgets/neobrutal.dart';
import 'package:secure_vault/features/vault/data/vault_repository.dart';
import 'package:secure_vault/features/vault/presentation/categories_grid_screen.dart';
import 'package:secure_vault/features/vault/presentation/widgets/category_style.dart';
import 'package:secure_vault/features/vault/providers/vault_provider.dart';

class _StubVaultRepository extends VaultRepository {
  _StubVaultRepository() : super(crypto: CryptoService());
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

    expect(find.text('Brankas'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Generator'));
    await tester.pumpAndSettle();

    expect(selected, 1);
    expect(find.text('Generator'), findsOneWidget);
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
}
