import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:findora/app/app.dart';
import 'package:findora/core/theme/app_colors.dart';
import 'package:findora/core/theme/app_spacing.dart';
import 'package:findora/core/theme/app_theme.dart';
import 'package:findora/core/widgets/brand_logo.dart';

void main() {
  test('Brand colors meet WCAG AA contrast (>= 4.5:1) in light and dark', () {
    final lightScheme = AppTheme.light.colorScheme;
    final darkScheme = AppTheme.dark.colorScheme;

    expect(
      AppColors.contrastRatio(lightScheme.primary, lightScheme.surface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      AppColors.contrastRatio(lightScheme.onPrimary, lightScheme.primary),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      AppColors.contrastRatio(
        AppColors.light.textMuted,
        AppColors.lightBackground,
      ),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      AppColors.contrastRatio(
        AppColors.light.lost,
        AppColors.light.lostContainer,
      ),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      AppColors.contrastRatio(
        AppColors.light.found,
        AppColors.light.foundContainer,
      ),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      AppColors.contrastRatio(
        AppColors.light.reunited,
        AppColors.light.reunitedContainer,
      ),
      greaterThanOrEqualTo(4.5),
    );

    expect(
      AppColors.contrastRatio(darkScheme.primary, darkScheme.surface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      AppColors.contrastRatio(
        AppColors.dark.textMuted,
        AppColors.darkSurface,
      ),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      AppColors.contrastRatio(
        AppColors.dark.lost,
        AppColors.dark.lostContainer,
      ),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      AppColors.contrastRatio(
        AppColors.dark.found,
        AppColors.dark.foundContainer,
      ),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('Cards use friendly rounded corners', () {
    final shape = AppTheme.light.cardTheme.shape as RoundedRectangleBorder;
    expect(
      shape.borderRadius,
      BorderRadius.circular(AppRadius.lg),
    );
  });

  testWidgets('Mobile viewport renders Findora brand identity and filters', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FindoraApp());

    expect(find.byType(FindoraWordmark), findsOneWidget);
    expect(find.byType(FindoraMark), findsOneWidget);
    expect(find.text('Findora'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    expect(find.text('Silver keyring with green lanyard'), findsOneWidget);
    expect(find.text('Orange tabby cat wearing blue collar'), findsOneWidget);

    await tester.tap(find.text('Lost').first);
    await tester.pumpAndSettle();

    expect(find.text('Silver keyring with green lanyard'), findsNothing);
    expect(find.text('Orange tabby cat wearing blue collar'), findsOneWidget);
  });

  testWidgets('Wide viewport adapts to NavigationRail', (tester) async {
    tester.view.physicalSize = const Size(900, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FindoraApp());

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('Tapping an item card navigates to ItemDetailScreen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FindoraApp());

    await tester.tap(find.text('Silver keyring with green lanyard'));
    await tester.pumpAndSettle();

    expect(find.text('Report Details'), findsOneWidget);
    expect(find.text('Maple Grove · Maple Park North Gate'), findsOneWidget);
  });

  testWidgets('Submitting a report adds item to Nearby feed', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FindoraApp());

    await tester.tap(find.text('Report').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Red insulated water bottle',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Community tennis court',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Left on the bench with a green sticker.',
    );

    await tester.ensureVisible(find.text('Publish to Neighbourhood'));
    await tester.tap(find.text('Publish to Neighbourhood'));
    await tester.pumpAndSettle();

    expect(find.text('Red insulated water bottle'), findsOneWidget);
  });

  testWidgets('Dark theme toggle updates appearance cleanly', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FindoraApp());

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
  });
}
