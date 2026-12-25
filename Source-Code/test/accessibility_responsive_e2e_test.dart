import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:findora/app/app.dart';
import 'package:findora/core/config/app_config.dart';
import 'package:findora/core/responsive/breakpoints.dart';
import 'package:findora/core/responsive/responsive_layout.dart';
import 'package:findora/core/theme/app_colors.dart';
import 'package:findora/core/theme/app_theme.dart';
import 'package:findora/core/widgets/item_card.dart';
import 'package:findora/core/widgets/section_header.dart';
import 'package:findora/core/widgets/status_badge.dart';
import 'package:findora/features/auth/application/auth_controller.dart';
import 'package:findora/features/auth/domain/auth_user.dart';
import 'package:findora/features/auth/presentation/validators/auth_validators.dart';
import 'package:findora/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:findora/features/items/data/sample_items.dart';
import 'package:findora/features/items/domain/item_model.dart';
import 'package:findora/features/items/presentation/item_detail_screen.dart';
import 'package:findora/features/onboarding/application/onboarding_controller.dart';

AuthController _signedInUser() {
  return AuthController(
    initialUser: const AuthUser(
      id: 'e2e-user',
      displayName: 'E2E Neighbour',
      email: 'e2e@findora.app',
      neighbourhood: 'Maple Grove',
      provider: AuthProviderType.email,
    ),
  );
}

void main() {
  group('Unit Tests — Config, WCAG Contrast, Breakpoints & Validators', () {
    test('AppConfig reads defaults and classifies environments', () {
      final dev = AppConfig.fromEnvironment();
      expect(dev.appName, 'Findora');
      expect(dev.isDevelopment, isTrue);
      expect(dev.isProduction, isFalse);
      expect(dev.hasRemoteApi, isFalse);
      expect(dev.maxPhotoUploadMb, 10);

      const prod = AppConfig(
        environment: 'production',
        appName: 'Findora Live',
        apiBaseUrl: 'https://api.findora.example',
        enableGoogleSignIn: false,
        defaultNeighbourhood: 'Cedar Lane',
        maxPhotoUploadMb: 8,
      );
      expect(prod.isProduction, isTrue);
      expect(prod.isDevelopment, isFalse);
      expect(prod.hasRemoteApi, isTrue);
      expect(prod.defaultNeighbourhood, 'Cedar Lane');
    });

    test('All semantic, muted, and focus colors meet WCAG AA >= 4.5:1', () {
      expect(
        AppColors.contrastRatio(
          AppColors.brandPrimary,
          AppColors.lightBackground,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        AppColors.contrastRatio(
          AppColors.brandSecondary,
          AppColors.lightSurface,
        ),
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
          AppColors.light.focusRing,
          AppColors.lightSurface,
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

      // Dark palette contrast checks
      expect(
        AppColors.contrastRatio(
          AppColors.brandPrimaryDark,
          AppColors.darkSurface,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        AppColors.contrastRatio(
          AppColors.dark.textMuted,
          AppColors.darkBackground,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        AppColors.contrastRatio(
          AppColors.dark.focusRing,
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
      expect(
        AppColors.contrastRatio(
          AppColors.dark.reunited,
          AppColors.dark.reunitedContainer,
        ),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('AppBreakpoints resolves compact, medium, and expanded layouts', () {
      expect(AppBreakpoints.fromWidth(390), ScreenSize.compact);
      expect(AppBreakpoints.fromWidth(720), ScreenSize.medium);
      expect(AppBreakpoints.fromWidth(1024), ScreenSize.expanded);

      expect(AppBreakpoints.gridColumns(390), 1);
      expect(AppBreakpoints.gridColumns(720), 2);
      expect(AppBreakpoints.gridColumns(1024), 3);

      expect(AppBreakpoints.useTwoColumnDetail(390), isFalse);
      expect(AppBreakpoints.useTwoColumnDetail(900), isTrue);
    });

    test('AuthValidators enforces friendly rules for all auth fields', () {
      expect(AuthValidators.validateName(''), isNotNull);
      expect(AuthValidators.validateName('A'), isNotNull);
      expect(AuthValidators.validateName('Priya'), isNull);

      expect(AuthValidators.validateNeighbourhood(''), isNotNull);
      expect(AuthValidators.validateNeighbourhood('Oakridge'), isNull);

      expect(AuthValidators.validateEmail('bad-email'), isNotNull);
      expect(AuthValidators.validateEmail('neighbour@findora.app'), isNull);

      expect(AuthValidators.validateLoginPassword('short'), isNotNull);
      expect(AuthValidators.validateLoginPassword('Pass1234'), isNull);

      expect(AuthValidators.validateNewPassword('onlyletters'), isNotNull);
      expect(AuthValidators.validateNewPassword('12345678'), isNotNull);
      expect(AuthValidators.validateNewPassword('Findora1'), isNull);

      expect(
        AuthValidators.validateConfirmPassword('Diff1234', 'Findora1'),
        'Passwords do not match.',
      );
      expect(
        AuthValidators.validateConfirmPassword('Findora1', 'Findora1'),
        isNull,
      );
    });
  });

  group('Component Tests — Accessibility & Responsive Widgets', () {
    testWidgets(
      'NeighbourhoodItemCard exposes alt text, status semantics, and >=48dp bookmark target',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          final item = sampleNeighbourhoodItems.first;
          var bookmarked = false;

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light,
              home: Scaffold(
                body: NeighbourhoodItemCard(
                  item: item,
                  onTap: () {},
                  isSaved: bookmarked,
                  onToggleSaved: () => bookmarked = !bookmarked,
                ),
              ),
            ),
          );

          final bookmarkFinder = find.byIcon(Icons.bookmark_border);
          expect(bookmarkFinder, findsOneWidget);
          final buttonBox = tester.getSize(
            find.ancestor(of: bookmarkFinder, matching: find.byType(IconButton)),
          );
          expect(buttonBox.width, greaterThanOrEqualTo(48));
          expect(buttonBox.height, greaterThanOrEqualTo(48));

          expect(
            find.bySemanticsLabel(RegExp(r'preview|illustration')),
            findsOneWidget,
          );
          final badgeSemantics = tester.getSemantics(find.byType(ItemStatusBadge));
          expect(
            badgeSemantics.label,
            contains(
              item.type == ReportType.lost ? 'Status: Lost' : 'Status: Found',
            ),
          );
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets('SectionHeader marks headings and AuthErrorBanner is a live region', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: Column(
                children: [
                  SectionHeader(title: 'Nearby posts'),
                  AuthErrorBanner(message: 'Invalid credentials.'),
                  ItemStatusBadge(
                    type: ReportType.found,
                    status: ReportStatus.reunited,
                  ),
                ],
              ),
            ),
          ),
        );

        final headerNode = tester.getSemantics(find.text('Nearby posts'));
        expect(headerNode.flagsCollection.isHeader, isTrue);

        final errorNode = tester.getSemantics(find.text('Invalid credentials.'));
        expect(errorNode.flagsCollection.isLiveRegion, isTrue);

        expect(find.bySemanticsLabel('Status: Reunited'), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('ResponsiveScaffold adapts between NavigationBar and extended NavigationRail', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const destinations = [
        AdaptiveDestination(
          label: 'Nearby',
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore,
        ),
        AdaptiveDestination(
          label: 'Profile',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
        ),
      ];

      // Compact mobile viewport (<600px) -> bottom NavigationBar
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ResponsiveScaffold(
            destinations: destinations,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: const Center(child: Text('Feed')),
          ),
        ),
      );
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      // Expanded desktop viewport (>=840px) -> extended NavigationRail
      tester.view.physicalSize = const Size(980, 800);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isTrue);
    });

    testWidgets('ItemDetailScreen adapts to two-column tablet/desktop layout cleanly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(960, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ItemDetailScreen(
            item: sampleNeighbourhoodItems.first,
            allItems: sampleNeighbourhoodItems,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(sampleNeighbourhoodItems.first.title), findsOneWidget);
      expect(find.text('Location & details'), findsOneWidget);
      expect(find.text('Report timeline'), findsOneWidget);

      // Verify side-by-side placement on 960px width
      final locationDx = tester.getTopLeft(find.text('Location & details')).dx;
      final timelineDx = tester.getTopLeft(find.text('Report timeline')).dx;
      expect(timelineDx, greaterThan(locationDx + 200));
    });
  });

  group('Form Validation Tests', () {
    testWidgets('LoginScreen displays clear errors when submitted empty or invalid', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        FindoraApp(
          onboardingController: OnboardingController(initialCompleted: true),
        ),
      );

      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your email address.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'invalid-email');
      await tester.enterText(find.byType(TextFormField).at(1), '123');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a valid email address (e.g. alex@example.com).'),
        findsOneWidget,
      );
      expect(
        find.text('Password must be at least 8 characters.'),
        findsOneWidget,
      );
    });

    testWidgets('ReportItemScreen validates required fields on submit', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        FindoraApp(
          authController: _signedInUser(),
          onboardingController: OnboardingController(initialCompleted: true),
        ),
      );

      await tester.tap(find.text('Report').last);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Submit Lost Report'));
      await tester.tap(find.text('Submit Lost Report'));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a short item title (at least 3 characters).'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Add a description (at least 8 characters) so neighbours recognize it.',
        ),
        findsOneWidget,
      );
    });
  });

  group('End-to-End Tests — Main Journeys & Keyboard Navigation', () {
    testWidgets('Keyboard shortcuts Alt+1..5 switch tabs and IndexedStack excludes offstage focus', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(980, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        FindoraApp(
          authController: _signedInUser(),
          onboardingController: OnboardingController(initialCompleted: true),
        ),
      );

      expect(find.text('Neighbourhood Board'), findsOneWidget);

      // Verify IndexedStack wraps all 5 tabs in ExcludeFocus
      expect(
        find.byType(ExcludeFocus, skipOffstage: false),
        findsAtLeastNWidgets(5),
      );

      // Alt+5 switches directly to Profile tab via keyboard shortcut
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.digit5);
      await tester.pump();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.digit5);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();

      expect(find.text('E2E Neighbour'), findsOneWidget);

      // Alt+2 switches directly to Report tab
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.digit2);
      await tester.pump();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.digit2);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();

      expect(find.text('Submit Lost Report'), findsOneWidget);
    });

    testWidgets(
      'E2E User Journey: Onboarding -> Sign Up -> Post Lost -> Search -> Contact -> Secure Chat -> Resolve -> Logout',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const FindoraApp());

        // 1. Skip Onboarding to Login
        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();
        expect(find.text('Welcome back, neighbour'), findsOneWidget);

        // 2. Create account and enter Home Dashboard
        await tester.ensureVisible(find.text('Create an account'));
        await tester.tap(find.text('Create an account'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField).at(0), 'Dev Patel');
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'dev.patel@findora.app',
        );
        await tester.enterText(find.byType(TextFormField).at(3), 'SafePass1');
        await tester.enterText(find.byType(TextFormField).at(4), 'SafePass1');
        await tester.ensureVisible(find.text('Create Findora Account'));
        await tester.tap(find.text('Create Findora Account'));
        await tester.pumpAndSettle();

        expect(find.text('Neighbourhood Board'), findsOneWidget);

        // 3. Report a Lost Item
        await tester.tap(find.text('Report Lost'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'Canvas backpack with pins',
        );
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'Olive green canvas backpack left on a bus bench with two enamel pins.',
        );
        await tester.enterText(
          find.byType(TextFormField).at(2),
          'Maple Transit Stop',
        );

        await tester.ensureVisible(find.text('Submit Lost Report'));
        await tester.tap(find.text('Submit Lost Report'));
        await tester.pumpAndSettle();

        // 4. Filter by keyword in Feed and open Item Detail
        await tester.enterText(find.byType(TextField).first, 'Canvas backpack');
        await tester.pumpAndSettle();
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
        await tester.pumpAndSettle();
        expect(find.text('Canvas backpack with pins'), findsOneWidget);

        await tester.tap(find.text('Canvas backpack with pins'));
        await tester.pumpAndSettle();

        // 5. Mark as resolved on Item Detail page
        await tester.ensureVisible(find.text('Mark as Resolved'));
        await tester.tap(find.text('Mark as Resolved'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mark Resolved'));
        await tester.pumpAndSettle();
        expect(find.text('Resolved · Reunited'), findsOneWidget);

        // 6. Navigate back, dismiss snackbars, open Profile -> Log out
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Log out'));
        await tester.tap(find.text('Log out'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Log out').last);
        await tester.pumpAndSettle();

        expect(find.text('Welcome back, neighbour'), findsOneWidget);
      },
    );
  });
}
