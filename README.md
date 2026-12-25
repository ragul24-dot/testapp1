# Findora

**Findora** is a mobile-first, accessible neighbourhood Lost & Found Flutter application designed for reporting missing items, posting found items safely, discovering possible matches, chatting privately, and coordinating community moderation.

## Implemented Features

- **Brand Identity & Accessibility**: Light/dark Material 3 palette with WCAG AA contrast (`>= 4.5:1`), visible high-contrast keyboard focus outlines, `Alt+1`–`Alt+5` keyboard tab shortcuts, `ExcludeFocus` / `ExcludeSemantics` on offstage tabs, semantic headings, live error regions, image alt text, and `>= 48dp` minimum touch targets.
- **Responsive Mobile, Tablet & Desktop UI**: Adaptive navigation switching between bottom `NavigationBar` (`< 600 px`), compact `NavigationRail` (`600–839 px`), extended `NavigationRail` (`>= 840 px`), 1/2/3-column feed grids, and two-column detail panes on wider viewports.
- **Authentication & Onboarding**: Email sign-up, login, logout, password reset, optional Google sign-in, strict field validation, and an interactive 4-step neighbourhood onboarding tour.
- **Lost & Found Reporting**: Dedicated Lost and Found forms with validation, multi-photo attachment/compression/deletion (`PhotoProcessor`), privacy-friendly approximate location selection (`LocationService`, `InteractiveLocationMap`), and report lifecycle editing/archiving (`MyReportsScreen`).
- **Feed, Search & Smart Matching**: Keyword search, category chips, advanced filters (location, date, distance, type, status), near-first sorting, `ItemMatcher` possible-match scoring across category/keywords/color/location/date/description, bookmarks (`SavedReportsScreen`), and item detail timelines.
- **Secure Messaging, Notifications & Community Trust**: Contact-redacting in-app chat (`ChatPrivacyGuard`), notifications for messages/matches/updates/saved searches/announcements, user profile & preferences, community return confirmation, suspicious post flagging, and a full `AdminDashboardScreen`.

## Project Structure

- `Source-Code/lib/app/`: Application root widget (`FindoraApp`).
- `Source-Code/lib/core/`: Config (`AppConfig`), themes/colors/typography (`AppTheme`, `AppColors`, `AppTypography`), responsive primitives (`AppBreakpoints`, `ResponsiveScaffold`), routing (`AppRoutes`, `AppRouter`), and shared accessible widgets.
- `Source-Code/lib/features/`: Feature modules for `activity`, `admin`, `auth`, `items`, `location`, `matching`, `messaging`, `notifications`, `onboarding`, `profile`, `report`, `saved`, `shell`, and `verification`.
- `Source-Code/test/`: Automated unit, component, validation, accessibility, responsive, and end-to-end journey tests.
- `.github/workflows/ci_deploy.yml`: Automated static analysis, test suite, release Web/APK builds, and GitHub Pages deployment.

## Local Development & Testing

```bash
cd Source-Code
flutter pub get
dart analyze
flutter test --no-pub
flutter run
```

For environment variables, release builds, and GitHub deployment setup, see [DEPLOYMENT.md](DEPLOYMENT.md).
