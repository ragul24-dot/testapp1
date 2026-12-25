import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:findora/app/app.dart';
import 'package:findora/core/theme/app_colors.dart';
import 'package:findora/core/theme/app_spacing.dart';
import 'package:findora/core/theme/app_theme.dart';
import 'package:findora/core/widgets/brand_logo.dart';
import 'package:findora/core/widgets/item_card.dart';
import 'package:findora/features/admin/application/admin_controller.dart';
import 'package:findora/features/admin/domain/admin_models.dart';
import 'package:findora/features/auth/application/auth_controller.dart';
import 'package:findora/features/auth/domain/auth_user.dart';
import 'package:findora/features/items/data/sample_items.dart';
import 'package:findora/features/items/domain/feed_filter.dart';
import 'package:findora/features/items/domain/item_model.dart';
import 'package:findora/features/location/application/location_service.dart';
import 'package:findora/features/location/domain/neighbourhood_location.dart';
import 'package:findora/features/matching/application/item_matcher.dart';
import 'package:findora/features/matching/domain/match_suggestion.dart';
import 'package:findora/features/messaging/application/chat_privacy_guard.dart';
import 'package:findora/features/notifications/domain/app_notification.dart';
import 'package:findora/features/onboarding/application/onboarding_controller.dart';
import 'package:findora/features/profile/application/user_preferences_controller.dart';
import 'package:findora/features/saved/application/saved_reports_controller.dart';
import 'package:findora/features/saved/domain/saved_report_entry.dart';
import 'package:findora/features/verification/application/trust_controller.dart';
import 'package:findora/features/report/application/photo_processor.dart';

AuthController _signedInController() {
  return AuthController(
    initialUser: const AuthUser(
      id: 'test-user',
      displayName: 'Test Neighbour',
      email: 'test@findora.app',
      neighbourhood: 'Maple Grove',
      provider: AuthProviderType.email,
    ),
  );
}

OnboardingController _completedOnboarding() {
  return OnboardingController(initialCompleted: true);
}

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
  });

  test('PhotoProcessor validates file type, size, count, and compresses images', () {
    final photo = PhotoProcessor.validateAndCompress(
      fileName: 'wallet_photo.jpg',
      originalByteCount: 2 * 1024 * 1024,
      existingCount: 0,
    );

    expect(photo.mimeType, 'image/jpeg');
    expect(photo.compressedBytes, lessThan(photo.originalBytes));
    expect(photo.compressionSavedPercent, greaterThan(0));
    expect(photo.bytes, isNotNull);

    expect(
      () => PhotoProcessor.validateAndCompress(
        fileName: 'document.pdf',
        originalByteCount: 100 * 1024,
        existingCount: 0,
      ),
      throwsA(isA<PhotoValidationException>()),
    );

    expect(
      () => PhotoProcessor.validateAndCompress(
        fileName: 'huge.png',
        originalByteCount: 12 * 1024 * 1024,
        existingCount: 0,
      ),
      throwsA(isA<PhotoValidationException>()),
    );

    expect(
      () => PhotoProcessor.validateAndCompress(
        fileName: 'empty.webp',
        originalByteCount: 0,
        existingCount: 0,
      ),
      throwsA(isA<PhotoValidationException>()),
    );

    expect(
      () => PhotoProcessor.validateAndCompress(
        fileName: 'sixth.jpg',
        originalByteCount: 200 * 1024,
        existingCount: PhotoProcessor.maxPhotosPerReport,
      ),
      throwsA(isA<PhotoValidationException>()),
    );
  });

  test('LocationService searches addresses and NeighbourhoodLocation protects privacy', () {
    final matches = LocationService.searchAddresses('Library');
    expect(matches.length, 1);
    expect(matches.first.addressLabel, 'Neighbourhood Library Plaza');

    final geocoded = LocationService.reverseGeocode(11.0150, 76.9596);
    expect(geocoded.neighbourhood, 'Oakridge');

    const fuzzy = NeighbourhoodLocation(
      latitude: 11.0187,
      longitude: 76.9569,
      neighbourhood: 'Maple Grove',
      addressLabel: 'Maple Park North Gate',
      privacyMode: LocationPrivacyMode.approximateZone,
    );
    expect(fuzzy.publicSummaryLabel, 'Near Maple Park North Gate (~250 m zone)');
    expect(fuzzy.formattedCoordinates, contains('±250 m'));
    expect(fuzzy.displayLatitude, closeTo(11.018, 0.0001));
  });

  test('FeedFilter filters by keyword, category, location, date, distance, type, and status', () {
    final now = DateTime(2026, 12, 24);

    final byKeyword = const FeedFilter(keyword: 'microchipped')
        .apply(sampleNeighbourhoodItems, referenceNow: now);
    expect(byKeyword.map((i) => i.id), ['item-102']);

    final byLocation = const FeedFilter(locationQuery: 'Oakridge')
        .apply(sampleNeighbourhoodItems, referenceNow: now);
    expect(byLocation.map((i) => i.id), ['item-103']);

    final byToday = const FeedFilter(dateRange: DateRangeFilter.today)
        .apply(sampleNeighbourhoodItems, referenceNow: now);
    expect(byToday.any((i) => i.id == 'item-104'), isFalse);
    expect(byToday.any((i) => i.id == 'item-101'), isTrue);

    final byLast7Days = const FeedFilter(dateRange: DateRangeFilter.last7Days)
        .apply(sampleNeighbourhoodItems, referenceNow: now);
    expect(byLast7Days.any((i) => i.id == 'item-104'), isTrue);

    final byDistance = const FeedFilter(maxDistance: DistanceRadiusFilter.within250m)
        .apply(sampleNeighbourhoodItems, referenceNow: now);
    expect(byDistance.any((i) => i.id == 'item-101'), isTrue);
    expect(byDistance.any((i) => i.id == 'item-103'), isFalse);

    final byStatusAndType = const FeedFilter(
      type: FeedTypeFilter.found,
      status: StatusFilter.reunited,
      category: ItemCategory.electronics,
    ).apply(sampleNeighbourhoodItems, referenceNow: now);
    expect(byStatusAndType.map((i) => i.id), ['item-104']);
  });

  test('ChatPrivacyGuard redacts private phone numbers and emails', () {
    final res = ChatPrivacyGuard.sanitize(
      'Call me on +91 98765 43210 or email alex@example.com please.',
    );
    expect(res.wasRedacted, isTrue);
    expect(res.sanitizedText, isNot(contains('98765')));
    expect(res.sanitizedText, isNot(contains('alex@example.com')));
    expect(res.sanitizedText, contains('[private number hidden]'));
    expect(res.sanitizedText, contains('[private email hidden]'));

    final clean = ChatPrivacyGuard.sanitize('Meet at Maple Park north gate');
    expect(clean.wasRedacted, isFalse);
  });

  test('ItemMatcher scores Lost and Found pairs across category, keywords, location, color, date, and description', () {
    final matches = ItemMatcher.findAllMatches(sampleNeighbourhoodItems);
    expect(matches, isNotEmpty);

    final top = matches.first;
    expect(top.scorePercent, greaterThanOrEqualTo(70));
    expect(top.confidence, MatchConfidence.high);
    expect(top.factorScores['category'], 25);
    expect(top.factorScores['color'], 15);
    expect(top.factorScores['date'], 10);
    expect(top.factorScores['location'], greaterThan(0));
    expect(top.factorScores['keywords'], greaterThan(0));
    expect(top.factorScores['description'], greaterThan(0));
  });

  test('SavedReportsController bookmarks, organizes folders, and removes items', () {
    final controller = SavedReportsController();
    expect(controller.isSaved('item-102'), isTrue);
    expect(controller.isSaved('item-101'), isFalse);

    final added = controller.toggleSaved('item-101');
    expect(added, isTrue);
    expect(controller.count, 2);

    controller.moveToFolder('item-101', SavedFolder.possibleMatches);
    expect(controller.countInFolder(SavedFolder.possibleMatches), 1);

    final matchesOnly = controller.resolveItems(
      sampleNeighbourhoodItems,
      folder: SavedFolder.possibleMatches,
    );
    expect(matchesOnly.map((e) => e.item.id), ['item-101']);

    controller.removeSaved('item-101');
    expect(controller.isSaved('item-101'), isFalse);
    expect(controller.count, 1);

    controller.clearAll();
    expect(controller.count, 0);
  });

  test('TrustController and UserPreferencesController track verification and user settings', () {
    final trust = TrustController();
    final initialScore = trust.trustScore;
    final initialReturns = trust.verifiedReturns;

    trust.recordReturnConfirmation('item-101');
    expect(trust.isReturnConfirmed('item-101'), isTrue);
    expect(trust.verifiedReturns, initialReturns + 1);
    expect(trust.trustScore, initialScore + 1);

    trust.recordSuspiciousFlag('item-103', SuspiciousReportReason.spamOrMisleading);
    expect(trust.isFlagged('item-103'), isTrue);
    expect(
      trust.flagReasonFor('item-103'),
      SuspiciousReportReason.spamOrMisleading,
    );

    final prefs = UserPreferencesController();
    prefs.setNeighbourhood('Cedar Lane');
    prefs.setAlertRadiusKm(2.0);
    prefs.setDefaultContactPreference(ContactPreference.email);
    expect(prefs.neighbourhood, 'Cedar Lane');
    expect(prefs.alertRadiusKm, 2.0);
    expect(prefs.defaultContactPreference, ContactPreference.email);
  });

  test('Cards use friendly rounded corners', () {
    final shape = AppTheme.light.cardTheme.shape as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(AppRadius.lg));
  });

  testWidgets('Onboarding walks through all 4 steps to LoginScreen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FindoraApp());

    // Step 1: Report lost items
    expect(find.text('Report lost items fast'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 2: Report found items
    expect(find.text('Share what you found'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 3: Connect with residents
    expect(find.text('Connect with neighbours'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 4: Track updates
    expect(find.text('Track live updates'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, neighbour'), findsOneWidget);
  });

  testWidgets('Onboarding Skip jumps straight to LoginScreen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FindoraApp());

    expect(find.text('Report lost items fast'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, neighbour'), findsOneWidget);
  });

  testWidgets('Onboarding can be replayed from ProfileScreen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('How Findora works'));
    await tester.tap(find.text('How Findora works'));
    await tester.pumpAndSettle();

    expect(find.text('Report lost items fast'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Neighbourhood Profile'), findsOneWidget);
  });

  testWidgets('Login validates inputs, shows errors, and signs in with email', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(onboardingController: _completedOnboarding()),
    );

    expect(find.text('Welcome back, neighbour'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'neighbour@findora.app',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'WrongPass9');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Incorrect email or password. Double-check your details and try again.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).at(1), 'Findora123');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Neighbourhood Board'), findsOneWidget);
  });

  testWidgets('Sign up validates fields, creates account, and logs out', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(onboardingController: _completedOnboarding()),
    );

    await tester.ensureVisible(find.text('Create an account'));
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.text('Join your neighbourhood'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Maya Lin');
    await tester.enterText(find.byType(TextFormField).at(1), 'maya@local.org');
    await tester.enterText(find.byType(TextFormField).at(3), 'Pass1234');
    await tester.enterText(find.byType(TextFormField).at(4), 'Mismatch1');

    await tester.ensureVisible(find.text('Create Findora Account'));
    await tester.tap(find.text('Create Findora Account'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(4), 'Pass1234');
    await tester.ensureVisible(find.text('Create Findora Account'));
    await tester.tap(find.text('Create Findora Account'));
    await tester.pumpAndSettle();

    expect(find.text('Neighbourhood Board'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Maya Lin'), findsOneWidget);
    expect(find.text('maya@local.org'), findsOneWidget);

    await tester.ensureVisible(find.text('Log out'));
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(find.text('Log out of Findora?'), findsOneWidget);
    await tester.tap(find.text('Log out').last);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, neighbour'), findsOneWidget);
  });

  testWidgets('Optional Google sign-in works from LoginScreen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(onboardingController: _completedOnboarding()),
    );

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Neighbourhood Board'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Alex Rivera'), findsOneWidget);
    expect(find.text('Google account'), findsOneWidget);
  });

  testWidgets('Password reset handles unknown email and valid email', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(onboardingController: _completedOnboarding()),
    );

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot your password?'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'unknown@findora.app',
    );
    await tester.tap(find.text('Send Reset Instructions'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('No Findora account was found for unknown@findora.app'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(TextFormField).first,
      'neighbour@findora.app',
    );
    await tester.tap(find.text('Send Reset Instructions'));
    await tester.pumpAndSettle();
    expect(find.text('Check your inbox'), findsOneWidget);
  });

  testWidgets('Home dashboard search, category filter, and recent activity work', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    // Quick buttons and recent activity are visible on Home Dashboard
    expect(find.text('Report Lost'), findsOneWidget);
    expect(find.text('Report Found'), findsOneWidget);
    expect(find.text('Recent activity'), findsOneWidget);

    // Search filters by landmark/title
    await tester.enterText(find.byType(TextField).first, 'Bakery');
    await tester.pumpAndSettle();

    expect(find.text('Orange tabby cat wearing blue collar'), findsOneWidget);
    expect(find.text('Silver keyring with green lanyard'), findsNothing);

    // Empty search result offers reset
    await tester.enterText(find.byType(TextField).first, 'zzzz-missing');
    await tester.pumpAndSettle();
    expect(find.text('No matching reports'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reset search & filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset search & filters'));
    await tester.pumpAndSettle();
    expect(find.text('Silver keyring with green lanyard'), findsWidgets);

    // Category filter works
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(-200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wallets'));
    await tester.pumpAndSettle();
    expect(find.text('Black leather bifold wallet'), findsOneWidget);
    expect(find.text('Silver keyring with green lanyard'), findsNothing);
  });

  testWidgets('Quick buttons open Report Lost and Report Found pre-selected', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Report Found'));
    await tester.pumpAndSettle();

    final segmentedAfterFound = tester.widget<SegmentedButton<ReportType>>(
      find.byType(SegmentedButton<ReportType>),
    );
    expect(segmentedAfterFound.selected, <ReportType>{ReportType.found});

    await tester.tap(find.text('Nearby'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Report Lost'));
    await tester.pumpAndSettle();

    final segmentedAfterLost = tester.widget<SegmentedButton<ReportType>>(
      find.byType(SegmentedButton<ReportType>),
    );
    expect(segmentedAfterLost.selected, <ReportType>{ReportType.lost});
  });

  testWidgets('Mobile viewport renders Findora brand identity and filters', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    expect(find.byType(FindoraWordmark), findsOneWidget);
    expect(find.byType(FindoraMark), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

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

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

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

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NeighbourhoodItemCard).first,
        matching: find.text('Silver keyring with green lanyard'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Report Details'), findsOneWidget);
    expect(find.text('Maple Grove · Maple Park North Gate'), findsOneWidget);
  });

  testWidgets('Submitting a report adds item to Nearby feed', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Report').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Red insulated water bottle',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Left on the bench with a green sticker.',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Community tennis court',
    );

    await tester.ensureVisible(find.text('Submit Lost Report'));
    await tester.tap(find.text('Submit Lost Report'));
    await tester.pumpAndSettle();

    expect(find.text('Red insulated water bottle'), findsWidgets);
  });

  testWidgets(
      'Report Lost Item form supports photo upload, contact preference, and notes',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Report Lost'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Silver Polaroid camera',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Vintage instant camera inside a tan strap pouch.',
    );

    await tester.ensureVisible(find.text('Electronics'));
    await tester.tap(find.text('Electronics'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add item photos (up to 5)'));
    await tester.tap(find.text('Add item photos (up to 5)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take a photo'));
    await tester.pumpAndSettle();
    expect(find.text('Photos (1/5)'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Maple Park fountain steps',
    );

    expect(find.text('Last seen date'), findsOneWidget);
    expect(find.text('Last seen time'), findsOneWidget);

    await tester.ensureVisible(find.text('Phone call'));
    await tester.tap(find.text('Phone call'));
    await tester.pumpAndSettle();

    // Missing phone number fails validation
    await tester.ensureVisible(find.text('Submit Lost Report'));
    await tester.tap(find.text('Submit Lost Report'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your phone number.'), findsOneWidget);

    // Fill phone number and additional notes
    await tester.enterText(find.byType(TextFormField).at(3), '+91 98765 11223');
    await tester.enterText(
      find.byType(TextFormField).at(4),
      'Small brass initials ML on bottom corner.',
    );

    await tester.ensureVisible(find.text('Submit Lost Report'));
    await tester.tap(find.text('Submit Lost Report'));
    await tester.pumpAndSettle();

    expect(find.text('Silver Polaroid camera'), findsWidgets);

    // Dismiss the confirmation SnackBar before tapping the item card
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.descendant(
        of: find.byType(NeighbourhoodItemCard).first,
        matching: find.text('Silver Polaroid camera'),
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NeighbourhoodItemCard).first,
        matching: find.text('Silver Polaroid camera'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('electronics_camera_photo.jpg'), findsOneWidget);
    expect(find.text('Phone call (private details protected)'), findsOneWidget);
    expect(find.text('+91 98765 11223'), findsNothing);
    expect(
      find.text('Small brass initials ML on bottom corner.'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Report Found Item form supports photo upload, found date, storage details, and preferred contact method',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Report Found'));
    await tester.pumpAndSettle();

    expect(find.text('Report a found item'), findsOneWidget);
    expect(find.text('Found location'), findsOneWidget);
    expect(find.text('Found date'), findsOneWidget);
    expect(find.text('Storage details'), findsOneWidget);
    expect(find.text('Preferred contact method'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Brown leather cardholder',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Found near the corner café outdoor seating.',
    );

    await tester.ensureVisible(find.text('Wallets'));
    await tester.tap(find.text('Wallets'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add item photos (up to 5)'));
    await tester.tap(find.text('Add item photos (up to 5)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose multiple from gallery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Attach (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Photos (1/5)'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Corner Café patio table #2',
    );

    // Missing storage details fails validation
    await tester.ensureVisible(find.text('Submit Found Report'));
    await tester.tap(find.text('Submit Found Report'));
    await tester.pumpAndSettle();
    expect(
      find.text('Describe where the found item is safely stored.'),
      findsOneWidget,
    );

    // Select a storage preset chip
    await tester.ensureVisible(find.text('Security booth'));
    await tester.tap(find.text('Security booth'));
    await tester.pumpAndSettle();

    // Select Email as preferred contact method and provide email
    await tester.ensureVisible(find.text('Email'));
    await tester.tap(find.text('Email'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(4),
      'finder@findora.app',
    );

    await tester.ensureVisible(find.text('Submit Found Report'));
    await tester.tap(find.text('Submit Found Report'));
    await tester.pumpAndSettle();

    expect(find.text('Brown leather cardholder'), findsWidgets);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.descendant(
        of: find.byType(NeighbourhoodItemCard).first,
        matching: find.text('Brown leather cardholder'),
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NeighbourhoodItemCard).first,
        matching: find.text('Brown leather cardholder'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('wallets_front_view.jpg'), findsOneWidget);
    expect(find.text('Security booth'), findsOneWidget);
    expect(find.text('Email (private details protected)'), findsOneWidget);
    expect(find.text('finder@findora.app'), findsNothing);
  });

  testWidgets(
      'Photo Upload System supports multi-photo attach, preview, deletion, and file validation',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Report Lost'));
    await tester.pumpAndSettle();

    // Multi-select 2 photos from gallery
    await tester.ensureVisible(find.text('Add item photos (up to 5)'));
    await tester.tap(find.text('Add item photos (up to 5)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose multiple from gallery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('keys_closeup_detail.png'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Attach (2)'));
    await tester.pumpAndSettle();

    expect(find.text('Photos (2/5)'), findsOneWidget);
    expect(find.text('keys_front_view.jpg'), findsOneWidget);
    expect(find.text('keys_closeup_detail.png'), findsOneWidget);

    // Preview dialog shows original vs compressed size and allows deletion
    await tester.tap(find.text('keys_closeup_detail.png'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Original:'), findsOneWidget);
    expect(find.textContaining('Compressed:'), findsOneWidget);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Photos (1/5)'), findsOneWidget);
    expect(find.text('keys_closeup_detail.png'), findsNothing);

    // Invalid file type displays clear validation error
    await tester.ensureVisible(find.text('Add more'));
    await tester.tap(find.text('Add more'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Attach custom image file'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '2.0');
    // Enter invalid extension in filename field inside the dialog
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.first, 'receipt.pdf');
    await tester.tap(find.text('Upload'));
    await tester.pumpAndSettle();

    expect(
      find.text('Unsupported file type. Choose a JPG, PNG, or WebP image.'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Location features support address search, draggable marker, current location, and privacy display',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Report Lost'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Pick on map'));
    await tester.tap(find.text('Pick on map'));
    await tester.pumpAndSettle();

    expect(find.text('Select location on map'), findsOneWidget);

    // Address search filters suggestions and moves marker
    await tester.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      'Library',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neighbourhood Library Plaza'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Near Neighbourhood Library Plaza (~250 m zone)'),
      findsOneWidget,
    );

    // Drag the map marker
    await tester.drag(
      find.byKey(const Key('draggable-map-marker')),
      const Offset(-80, 90),
    );
    await tester.pumpAndSettle();

    // Snap back using Current location button inside map sheet
    await tester.tap(find.text('Current'));
    await tester.pumpAndSettle();
    expect(
      find.text('Publicly shown as: Near Maple Park North Gate (~250 m zone)'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Confirm Location'));
    await tester.tap(find.text('Confirm Location'));
    await tester.pumpAndSettle();
    expect(find.text('Select location on map'), findsNothing);

    // Complete form and verify privacy-friendly location display on feed + detail
    await tester.ensureVisible(find.byType(TextFormField).at(0));
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Blue bike helmet',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Matte blue commuter helmet with reflective strip.',
    );

    await tester.ensureVisible(find.text('Submit Lost Report'));
    await tester.tap(find.text('Submit Lost Report'));
    await tester.pumpAndSettle();

    expect(find.text('Blue bike helmet'), findsWidgets);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    expect(
      find.text('Maple Grove · Near Maple Park North Gate (~250 m zone)'),
      findsOneWidget,
    );

    final helmetTitle = find.descendant(
      of: find.byType(NeighbourhoodItemCard).first,
      matching: find.text('Blue bike helmet'),
    );
    await tester.ensureVisible(helmetTitle);
    await tester.tap(helmetTitle);
    await tester.pumpAndSettle();

    expect(find.text('Location area'), findsOneWidget);
    expect(
      find.textContaining('Privacy-friendly ~250 m zone shown'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Lost and Found Feed displays image, category, location, date, status, distance, and sorts by nearest',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    final firstCard = find.byType(NeighbourhoodItemCard).first;
    expect(firstCard, findsOneWidget);

    // Status, image label, category, date, location, and computed distance
    expect(
      find.descendant(of: firstCard, matching: find.text('Found')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: firstCard, matching: find.text('keys_lanyard_photo.jpg')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: firstCard, matching: find.text('Keys')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: firstCard, matching: find.text('Dec 24, 2026')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: firstCard,
        matching: find.text('Maple Grove · Maple Park North Gate'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: firstCard, matching: find.text('< 100 m away')),
      findsOneWidget,
    );

    // Sort toggle switches to Nearest first
    await tester.ensureVisible(find.text('Sort: Nearest'));
    await tester.tap(find.text('Sort: Nearest'));
    await tester.pumpAndSettle();
    expect(find.text('Sort: Recent'), findsOneWidget);
  });

  testWidgets(
      'Advanced filters sheet filters by status, location, date, and distance',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();

    expect(find.text('Filter & Sort Reports'), findsOneWidget);

    await tester.tap(find.text('Reunited'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Maple Grove').last);
    await tester.tap(find.text('Maple Grove').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Last 7 days'));
    await tester.tap(find.text('Last 7 days'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();

    expect(find.text('Filters (3)'), findsOneWidget);
    expect(find.text('Status: Reunited'), findsOneWidget);
    expect(find.text('Location: Maple Grove'), findsOneWidget);
    expect(find.text('Date: Last 7 days'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
    await tester.pumpAndSettle();

    expect(
      find.text('Wireless earbuds in white charging case'),
      findsOneWidget,
    );
    expect(find.text('Silver keyring with green lanyard'), findsNothing);

    // Clear via Filters sheet
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filters (3)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();

    expect(find.text('Filters'), findsOneWidget);
  });

  testWidgets(
      'Item details page shows timeline, owner info, contact sheet, and mark as resolved',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NeighbourhoodItemCard).first,
        matching: find.text('Silver keyring with green lanyard'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Report Details'), findsOneWidget);
    expect(find.text('Report timeline'), findsOneWidget);
    expect(find.text('Reported found'), findsOneWidget);
    expect(find.text('Awaiting match or handover'), findsOneWidget);
    expect(find.text('Reporter information'), findsOneWidget);
    expect(find.text('Ananya R.'), findsOneWidget);
    expect(find.text('Verified Maple Grove neighbour'), findsOneWidget);

    // Contact person flow
    await tester.ensureVisible(find.text('Claim or contact Ananya R.'));
    await tester.tap(find.text('Claim or contact Ananya R.'));
    await tester.pumpAndSettle();

    expect(find.text('Contact Ananya R.'), findsOneWidget);
    await tester.tap(find.text('Send message'));
    await tester.pumpAndSettle();
    // Transitions into secure ChatThreadScreen
    expect(
      find.textContaining('Secure relay chat: phone numbers and emails'),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Mark as resolved flow updates timeline and global feed status
    await tester.ensureVisible(find.text('Mark as Resolved'));
    await tester.tap(find.text('Mark as Resolved'));
    await tester.pumpAndSettle();

    expect(find.text('Mark item as resolved?'), findsOneWidget);
    await tester.tap(find.text('Mark Resolved'));
    await tester.pumpAndSettle();

    expect(find.text('Resolved · Reunited'), findsOneWidget);
    expect(find.text('Marked as resolved · Reunited'), findsOneWidget);

    // Navigate back and confirm card status updated to Reunited
    await tester.pageBack();
    await tester.pumpAndSettle();

    final updatedCard = find.byType(NeighbourhoodItemCard).first;
    expect(
      find.descendant(of: updatedCard, matching: find.text('Reunited')),
      findsOneWidget,
    );
  });

  testWidgets(
      'Messaging System provides secure in-app chat and masks private contact details',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();

    expect(
      find.text('Private contact details stay hidden in every Findora chat.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Ananya R.'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'Reach me at +91 99887 76655 near gate',
    );
    await tester.tap(find.byIcon(Icons.send_outlined));
    await tester.pumpAndSettle();

    expect(
      find.text('Reach me at [private number hidden] near gate'),
      findsOneWidget,
    );
    expect(
      find.text('Private contact details hidden for safety'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Notifications cover messages, matches, report updates, saved searches, and announcements',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    // Save a search from ExploreScreen
    await tester.enterText(find.byType(TextField).first, 'helmet');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save search'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Updates'));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Active saved searches'), findsOneWidget);
    expect(find.text('"helmet"'), findsOneWidget);

    // All 5 notification categories are filterable directly
    for (final type in NotificationType.values) {
      expect(find.text(type.label), findsWidgets);
    }

    await tester.tap(find.text('Community').first);
    await tester.pumpAndSettle();
    expect(find.text('Maple Grove Community Desk Hours'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('You are all caught up'), findsOneWidget);
  });

  testWidgets(
      'Smart Matching Engine displays possible matches on Explore and ItemDetailScreen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.ensureVisible(find.textContaining('possible match'));
    await tester.tap(find.textContaining('possible match'));
    await tester.pumpAndSettle();

    expect(find.text('Suggested Matches'), findsOneWidget);
    expect(find.text('Silver keyring with green lanyard'), findsWidgets);
    expect(find.text('Silver house keys with green fabric tag'), findsOneWidget);

    await tester.tap(find.text('Silver keyring with green lanyard').first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Possible matches'));
    expect(find.text('Possible matches'), findsOneWidget);
    expect(find.text('Silver house keys with green fabric tag'), findsOneWidget);
  });

  testWidgets(
      'Save Reports allows bookmarking, organizing folders, and removing saved items',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    // Bookmark the first feed card (scroll it comfortably into center of viewport)
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -750));
    await tester.pumpAndSettle();

    final firstBookmark = find.byTooltip(
      'Bookmark Silver keyring with green lanyard',
    );
    await tester.tap(firstBookmark);
    await tester.pumpAndSettle();

    // Open Saved Reports page from AppBar
    await tester.tap(find.byTooltip('Saved reports'));
    await tester.pumpAndSettle();

    expect(find.text('Saved Reports'), findsOneWidget);
    expect(find.text('All (2)'), findsOneWidget);
    expect(find.text('Silver keyring with green lanyard'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('Orange tabby cat wearing blue collar'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, 350));
    await tester.pumpAndSettle();

    // Move Silver keyring to Possible matches folder and filter
    await tester.tap(find.text('Move').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Possible matches').last);
    await tester.pumpAndSettle();

    expect(find.text('Possible matches (1)'), findsOneWidget);
    await tester.tap(find.text('Possible matches (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Silver keyring with green lanyard'), findsOneWidget);
    expect(find.text('Orange tabby cat wearing blue collar'), findsNothing);

    // Remove saved item from folder
    await tester.tap(find.text('Remove').first);
    await tester.pumpAndSettle();
    expect(find.text('Nothing in this folder'), findsOneWidget);
  });

  testWidgets(
      'User Profile displays reports, saved items, trust indicators, contact, location, and account settings',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Trust Indicators'), findsOneWidget);
    expect(find.text('Trust score: 96/100'), findsOneWidget);
    expect(find.text('My reports'), findsOneWidget);
    expect(find.text('Saved reports'), findsOneWidget);

    await tester.ensureVisible(find.text('Contact Preferences'));
    expect(find.text('Contact Preferences'), findsOneWidget);
    expect(find.text('Hide phone & email publicly'), findsOneWidget);

    await tester.ensureVisible(find.text('Location Settings'));
    expect(find.text('Location Settings'), findsOneWidget);
    expect(find.text('Default ~250 m privacy zone'), findsOneWidget);

    await tester.ensureVisible(find.text('Account Settings & Appearance'));
    expect(find.text('Account Settings & Appearance'), findsOneWidget);
    expect(find.text('Smart match alerts'), findsOneWidget);
  });

  testWidgets(
      'Report Management supports status updates, editing, archiving, and deletion',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('My reports'));
    await tester.tap(find.text('My reports'));
    await tester.pumpAndSettle();

    expect(find.text('Manage My Reports'), findsOneWidget);
    expect(find.text('Navy umbrella with wooden handle'), findsOneWidget);

    // Update status to Matched
    await tester.tap(find.text('Status').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set Matched'));
    await tester.pumpAndSettle();
    expect(find.text('Matched'), findsWidgets);

    // Edit report title
    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Navy folding umbrella',
    );
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Navy folding umbrella'), findsOneWidget);

    // Archive report
    await tester.tap(find.text('Archive').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archived').first);
    await tester.pumpAndSettle();
    expect(find.text('Navy folding umbrella'), findsOneWidget);

    // Delete report
    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Navy folding umbrella'), findsNothing);
  });

  testWidgets(
      'Community Verification supports confirming returns and reporting suspicious posts',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final trust = TrustController();
    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
        trustController: trust,
      ),
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -750));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NeighbourhoodItemCard).first,
        matching: find.text('Silver keyring with green lanyard'),
      ),
    );
    await tester.pumpAndSettle();

    // Confirm item return
    await tester.ensureVisible(find.text('Confirm Return'));
    await tester.tap(find.text('Confirm Return'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm Return').last);
    await tester.pumpAndSettle();

    expect(find.text('Return Confirmed'), findsOneWidget);
    expect(trust.verifiedReturns, 4);
    expect(trust.trustScore, 97);

    // Dismiss return confirmation SnackBar before tapping Report suspicious
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Report suspicious post
    await tester.ensureVisible(find.text('Report suspicious'));
    await tester.tap(find.text('Report suspicious'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Report Flag'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Flagged for community review:'),
      findsOneWidget,
    );
    expect(trust.flaggedCount, 1);
  });

  testWidgets('Dark theme toggle updates appearance cleanly', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Dark'));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
  });

  test('AdminController manages users, categories, locations, and activity', () {
    final admin = AdminController();
    final initialUsers = admin.users.length;
    final initialCategories = admin.categories.length;
    final initialLocations = admin.locations.length;
    final initialActivity = admin.activityLog.length;

    expect(initialUsers, greaterThanOrEqualTo(4));

    admin.setUserStatus('u-3', AdminUserStatus.verified);
    expect(
      admin.users.firstWhere((u) => u.id == 'u-3').status,
      AdminUserStatus.verified,
    );

    admin.setUserStatus('u-3', AdminUserStatus.suspended);
    expect(
      admin.users.firstWhere((u) => u.id == 'u-3').status,
      AdminUserStatus.suspended,
    );

    admin.addCategory('Bicycles');
    expect(admin.categories.length, initialCategories + 1);
    final addedCat = admin.categories.last;
    expect(addedCat.name, 'Bicycles');
    expect(addedCat.enabled, isTrue);

    admin.toggleCategory(addedCat.id);
    expect(
      admin.categories.firstWhere((c) => c.id == addedCat.id).enabled,
      isFalse,
    );

    admin.addLocation('Riverside Park', radiusKm: 1.5);
    expect(admin.locations.length, initialLocations + 1);
    final addedLoc = admin.locations.last;
    expect(addedLoc.name, 'Riverside Park');
    expect(addedLoc.active, isTrue);

    admin.toggleLocation(addedLoc.id);
    expect(
      admin.locations.firstWhere((l) => l.id == addedLoc.id).active,
      isFalse,
    );

    expect(admin.activityLog.length, initialActivity + 6);
  });

  testWidgets('Admin Dashboard manages users, reports, categories, locations, and activity', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Admin Dashboard'));
    await tester.tap(find.text('Admin Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Community Overview'), findsOneWidget);

    // Switch to Users tab and verify Karthik M.
    await tester.tap(find.text('Users').first);
    await tester.pumpAndSettle();
    expect(find.text('Manage Users'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Verify').first);
    await tester.tap(find.text('Verify').first);
    await tester.pumpAndSettle();
    expect(find.text('Verify'), findsNothing);

    // Switch to Reports tab, archive and delete first report.
    await tester.tap(find.text('Reports').first);
    await tester.pumpAndSettle();
    expect(find.text('Manage Reports'), findsOneWidget);
    await tester.ensureVisible(find.text('Archive').first);
    await tester.tap(find.text('Archive').first);
    await tester.pumpAndSettle();
    expect(find.text('Restore'), findsAtLeastNWidgets(1));

    final initialReportTitle = sampleNeighbourhoodItems.first.title;
    await tester.ensureVisible(find.text('Delete').first);
    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    expect(find.text(initialReportTitle), findsNothing);

    // Switch to Categories tab and add a custom category.
    await tester.tap(find.text('Categories').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add category'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Bicycles');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Bicycles'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Bicycles'), findsOneWidget);

    // Switch to Locations tab and add a new zone.
    await tester.tap(find.text('Locations').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add zone'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Riverside Park');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Riverside Park'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Riverside Park'), findsOneWidget);

    // Switch to Activity tab and verify logged actions appear.
    await tester.tap(find.text('Activity').first);
    await tester.pumpAndSettle();
    expect(find.text('Community Activity'), findsOneWidget);
    expect(find.text('Category added: Bicycles'), findsOneWidget);
    expect(find.text('Neighbourhood added: Riverside Park'), findsOneWidget);
  });

  testWidgets('Admin Dashboard reviews and dismisses or removes flagged content', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      FindoraApp(
        authController: _signedInController(),
        onboardingController: _completedOnboarding(),
      ),
    );

    // Flag the first item from its details page.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -750));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NeighbourhoodItemCard).first,
        matching: find.text(sampleNeighbourhoodItems.first.title),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Report suspicious'));
    await tester.tap(find.text('Report suspicious'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Report Flag'));
    await tester.pumpAndSettle();

    // Navigate back to Profile -> Admin Dashboard -> Flagged tab.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Admin Dashboard'));
    await tester.tap(find.text('Admin Dashboard'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Flagged (1)'));
    await tester.pumpAndSettle();
    expect(find.text(sampleNeighbourhoodItems.first.title), findsOneWidget);
    expect(find.textContaining('Flag reason:'), findsOneWidget);

    await tester.tap(find.text('Dismiss flag'));
    await tester.pumpAndSettle();
    expect(find.text('No flagged content'), findsOneWidget);
  });
}
