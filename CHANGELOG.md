# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [76e8c32] - 2026-12-25 21:28:00 IST

- **Progression**: `f09b5e7` --> `166651e` --> `76e8c32`
- **Old Commit Hash**: `f09b5e7` (changelog commit: `166651e`)
- **New Commit Hash**: `76e8c32`
- **Timestamp (IST)**: `2026-12-25 21:28:00 IST`
- **Commit Message**: `feat(accessibility,responsive,deploy): add WCAG accessibility, responsive layouts, E2E tests, and GitHub deployment`

### Progression Summary
Added WCAG AA focus rings, semantic headings, alt text across photos/illustrations, `Alt+1..5` keyboard navigation with `ExcludeFocus`/`ExcludeSemantics` on inactive tabs, and >=48dp touch targets across cards, filters, and buttons.
Optimized responsive tablet/desktop layouts in `ItemDetailScreen` (two-column split), `ResponsiveScaffold` (`NavigationBar` <-> `NavigationRail`), and `AppBreakpoints`.
Added `AppConfig` (`--dart-define` environment config), `.env.example`, GitHub Actions CI/CD workflow (`.github/workflows/ci_deploy.yml`), `README.md`, and `DEPLOYMENT.md`.
Expanded unit, component, validation, accessibility, responsive, and end-to-end journey tests (`test/accessibility_responsive_e2e_test.dart`) with 0 analyzer issues (`dart analyze --fatal-infos`) and 52/52 tests passing (`flutter test --no-pub --reporter expanded`).

### Keylogger Report
The newest file in `setup/keylogger/Windows/logs/` remains `2026-12-25__20-32-44.log` (0 B, empty), following `2026-12-25__19-52-43.log` (89 B).
Requests for Accessibility Improvements, Responsive Mobile UI, and Testing & Deployment were delivered directly in the IDE chat session.
All committed files match the accessibility, responsive UI, testing, and GitHub deployment scope with no secrets or build artifacts included.

---

## [f09b5e7] - 2026-12-25 21:07:00 IST

- **Progression**: `eee6cde` --> `6b0eed5` --> `f09b5e7`
- **Old Commit Hash**: `eee6cde` (changelog commit: `6b0eed5`)
- **New Commit Hash**: `f09b5e7`
- **Timestamp (IST)**: `2026-12-25 21:07:00 IST`
- **Commit Message**: `feat(admin): add Admin Dashboard for users, reports, flagged content, categories, locations, and activity`

### Progression Summary
Created `admin_models.dart`, `AdminController`, and `AdminDashboardScreen` supporting overview metrics, user verification/suspension, report status updates/archiving/deletion, flagged content review, categories, neighbourhood zones, and community activity logs.
Wired `AppRoutes.adminDashboard` into `FindoraApp`, `AppRouter`, and added an Admin Dashboard entry point on `ProfileScreen`.
Added unit and widget tests for `AdminController` and `AdminDashboardScreen` covering governance flows and flagged post moderation.
Verified 0 analyzer issues with `dart analyze` and passed all 40 tests in `flutter test --no-pub`.

### Keylogger Report
The newest file in `setup/keylogger/Windows/logs/` is `2026-12-25__20-32-44.log` (0 B, empty), following `2026-12-25__19-52-43.log` (89 B).
Prompts for the Admin Dashboard milestone were delivered directly in the IDE chat session.
All committed files match the Admin Dashboard scope with no secrets or temporary build artifacts included.

---

## [eee6cde] - 2026-12-25 20:58:00 IST

- **Progression**: `dffb47c` --> `22c5ee2` --> `eee6cde`
- **Old Commit Hash**: `dffb47c` (changelog commit: `22c5ee2`)
- **New Commit Hash**: `eee6cde`
- **Timestamp (IST)**: `2026-12-25 20:58:00 IST`
- **Commit Message**: `feat(profile,verification): add User Profile settings, Report Management, and Community Verification`

### Progression Summary
Added UserPreferencesController and upgraded ProfileScreen with user's reports, saved items, contact preferences, location settings, trust indicators, and account settings.
Built MyReportsScreen and edit mode in ReportItemScreen supporting editing, deletion, archiving, and Active/Matched/Returned/Closed status updates.
Added TrustController, showReportSuspiciousSheet, and Confirm Return / Report Suspicious Post actions on ItemDetailScreen.
Verified 0 analyzer issues and passed all 37 unit and widget tests in `test/widget_test.dart`.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ remains 2026-12-24__14-12-29.log (0 B, empty) while prompts continue directly in the IDE chat.
Earlier session logs were recorded against prior checkpoints.
All committed files match User Profile, Report Management, and Community Verification with no secrets or build artifacts included.

---

## [dffb47c] - 2026-12-25 20:50:00 IST

- **Progression**: `c0cceb7` --> `adcea68` --> `dffb47c`
- **Old Commit Hash**: `c0cceb7` (changelog commit: `adcea68`)
- **New Commit Hash**: `dffb47c`
- **Timestamp (IST)**: `2026-12-25 20:50:00 IST`
- **Commit Message**: `feat(saved): add bookmarking, folder organization, and Saved Reports page`

### Progression Summary
Added SavedReportEntry, SavedFolder, and SavedReportsController for bookmarking, moving items between folders, and removing saved items.
Built SavedReportsScreen with folder filter chips, status filtering, Recent/Nearest sorting, move-folder menu, Undo removal, and Clear all confirmation.
Integrated bookmark toggles across NeighbourhoodItemCard, ExploreScreen, ItemDetailScreen, MainShellScreen AppBar, and ProfileScreen.
Verified 0 analyzer issues and passed all 33 unit and widget tests in `test/widget_test.dart`.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ remains 2026-12-24__14-12-29.log (0 B, empty) while prompts continue directly in the IDE chat.
Earlier session logs were recorded against prior checkpoints.
All committed files match the Save Reports requirements with no secrets or build artifacts included.

---

## [c0cceb7] - 2026-12-24 16:02:00 IST

- **Progression**: `9de4ad5` --> `32cbdc2` --> `c0cceb7`
- **Old Commit Hash**: `9de4ad5` (changelog commit: `32cbdc2`)
- **New Commit Hash**: `c0cceb7`
- **Timestamp (IST)**: `2026-12-24 16:02:00 IST`
- **Commit Message**: `feat(matching): add multi-factor Lost & Found matching engine and suggested matches UI`

### Progression Summary
Added ItemMatcher and MatchSuggestion scoring Lost and Found pairs across category, keywords, location, color, date, and description.
Built MatchSuggestionCard and MatchesScreen displaying ranked confidence tiers and matched reason pills.
Integrated possible match suggestions into ExploreScreen, ItemDetailScreen, and NotificationsController alert generation.
Verified 0 analyzer issues with `flutter analyze` and passed all 31 unit and widget tests in `test/widget_test.dart`.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ remains 2026-12-24__14-12-29.log (0 B, empty) while prompts continue directly in the IDE chat.
Earlier session logs were recorded against prior checkpoints.
All committed files match the Smart Matching feature scope with no secrets or build artifacts included.

---

## [9de4ad5] - 2026-12-24 15:54:00 IST

- **Progression**: `c9744fd` --> `bd9814f` --> `9de4ad5`
- **Old Commit Hash**: `c9744fd` (changelog commit: `bd9814f`)
- **New Commit Hash**: `9de4ad5`
- **Timestamp (IST)**: `2026-12-24 15:54:00 IST`
- **Commit Message**: `feat(messaging,notifications): add secure in-app chat with PII redaction and multi-type notifications center`

### Progression Summary
Added MessagingController, ChatPrivacyGuard, MessagesInboxScreen, and ChatThreadScreen for secure item-scoped chat with automatic phone/email redaction.
Masked private contact details on ItemDetailScreen and wired Contact actions directly into ChatThreadScreen.
Built NotificationsController and upgraded ActivityScreen to handle new messages, possible matches, report updates, saved searches, and community announcements.
Added unread navigation badges and verified 0 analyzer issues and 29/29 passing tests in `test/widget_test.dart`.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ remains 2026-12-24__14-12-29.log (0 B, empty) while prompts continue directly in the IDE chat.
Earlier session logs were recorded against prior checkpoints.
All committed files match the Messaging and Notifications features with no secrets or build artifacts included.

---

## [c9744fd] - 2026-12-24 15:44:00 IST

- **Progression**: `154b590` --> `bf1af65` --> `c9744fd`
- **Old Commit Hash**: `154b590` (changelog commit: `bf1af65`)
- **New Commit Hash**: `c9744fd`
- **Timestamp (IST)**: `2026-12-24 15:44:00 IST`
- **Commit Message**: `feat(details): build Item Details page with timeline, owner info, contact sheet, and resolve action`

### Progression Summary
Added ReportTimelineEvent, timelineEvents, and copyWith on ItemReport to track and update report resolution state.
Built ReportTimelineCard and showContactReporterSheet for chronological milestone tracking and safe neighbour contact.
Upgraded ItemDetailScreen with tap-to-zoom photos, description, location map preview, timeline, owner/reporter info, status badge, Contact action, and Mark as Resolved confirmation.
Wired onItemUpdated through AppRouter and FindoraApp and verified 0 analyzer issues and 26/26 passing tests in `test/widget_test.dart`.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ remains 2026-12-24__14-12-29.log (0 B, empty) while prompts continue directly in the IDE chat.
Earlier session logs were recorded against prior checkpoints.
All committed files match the Item Details Page requirements with no secrets or build artifacts included.

---

## [154b590] - 2026-12-24 15:36:00 IST

- **Progression**: `be15c9f` --> `c0cb8dd` --> `154b590`
- **Old Commit Hash**: `be15c9f` (changelog commit: `c0cb8dd`)
- **New Commit Hash**: `154b590`
- **Timestamp (IST)**: `2026-12-24 15:36:00 IST`
- **Commit Message**: `feat(search): add advanced search and filtering by keyword, category, location, date, distance, type, and status`

### Progression Summary
Added FeedFilter domain model and multi-criteria matching engine supporting keyword, category, location, date range, distance radius, lost/found type, and report status.
Built showAdvancedFilterSheet modal with quick neighbourhood chips, status/date/distance selectors, sort order, Clear all, and Apply filters.
Integrated the Filters button with active count badge and removable InputChips into ExploreScreen.
Verified 0 analyzer issues with `flutter analyze` and passed all 25 unit and widget tests in `test/widget_test.dart`.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ remains 2026-12-24__14-12-29.log (0 B, empty) while prompts continue directly in the IDE chat.
Earlier session logs were recorded against prior checkpoints.
All committed files match the Search and Filters requirements with no secrets or build artifacts included.

---

## [be15c9f] - 2026-12-24 15:32:00 IST

- **Progression**: `f0b2319` --> `3d82095` --> `be15c9f`
- **Old Commit Hash**: `f0b2319` (changelog commit: `3d82095`)
- **New Commit Hash**: `be15c9f`
- **Timestamp (IST)**: `2026-12-24 15:32:00 IST`
- **Commit Message**: `feat(feed): build Lost and Found Feed cards with image, category, location, date, status, distance, and nearest sort`

### Progression Summary
Added Haversine distance computation in LocationService and effectiveDistanceLabel/distanceMetersFromUser helpers on ItemReport.
Redesigned NeighbourhoodItemCard with a top media banner, overlaid status badge, distance-from-user pill, category chip, date metadata, and privacy-friendly location row.
Added a Recent/Nearest sort toggle to ExploreScreen and populated coordinates across all sample neighbourhood reports.
Verified 0 analyzer issues with `flutter analyze` and passed all 23 unit and widget tests in `test/widget_test.dart`.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ remains 2026-12-24__14-12-29.log (0 B, empty) while prompts are entered directly in the IDE chat.
Earlier session logs were recorded against prior checkpoints.
All committed files match the Lost and Found Feed requirements with no secrets or build artifacts included.

---

## [f0b2319] - 2026-12-24 15:21:00 IST

- **Progression**: `d9a65ee` --> `0fcf824` --> `f0b2319`
- **Old Commit Hash**: `d9a65ee` (changelog commit: `0fcf824`)
- **New Commit Hash**: `f0b2319`
- **Timestamp (IST)**: `2026-12-24 15:21:00 IST`
- **Commit Message**: `feat(location): add map picker, current location, address search, draggable marker, and privacy zone display`

### Progression Summary
Added NeighbourhoodLocation and LocationService supporting current location lookup, local address/landmark search, reverse geocoding, and ~250 m coordinate rounding.
Built InteractiveLocationMap with tap-to-place, draggable map marker, current-location snap button, and shaded ~250 m privacy zone radius.
Created showLocationPickerSheet and integrated map selection, current location, and privacy toggle into ReportItemScreen, NeighbourhoodItemCard, and ItemDetailScreen.
Verified 0 analyzer issues with `flutter analyze` and passed all 22 unit and widget tests in `test/widget_test.dart`.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ remains 2026-12-24__14-12-29.log (0 B, empty) as prompts are delivered directly in the IDE chat.
Earlier session logs were recorded against prior checkpoints.
All committed files match the Location Features scope with no secrets or build artifacts included.

---

## [d9a65ee] - 2026-12-24 15:16:00 IST

- **Progression**: `25fa1d4` --> `07d3b72` --> `d9a65ee`
- **Old Commit Hash**: `25fa1d4` (changelog commit: `07d3b72`)
- **New Commit Hash**: `d9a65ee`
- **Timestamp (IST)**: `2026-12-24 15:16:00 IST`
- **Commit Message**: `feat(media): add multi-photo upload, validation, compression, preview, and deletion`

### Progression Summary
Added ReportPhoto domain model and PhotoProcessor validation/compression service supporting JPG, PNG, and WebP up to 10 MB and 5 photos per report.
Upgraded PhotoUploadPicker with multi-select gallery attach, camera snapshot, custom file validation dialog, thumbnail strip, preview modal, and deletion.
Integrated multi-photo thumbnails on NeighbourhoodItemCard and horizontal gallery previews on ItemDetailScreen.
Verified 0 analyzer issues with `flutter analyze` and passed all 20 unit and widget tests in `test/widget_test.dart`.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ remains 2026-12-24__14-12-29.log (0 B, empty) as prompts are entered in the IDE chat.
Earlier session logs were recorded against prior checkpoints.
All committed files match the Photo Upload System feature with no secrets or build artifacts included.

---

## [25fa1d4] - 2026-12-24 15:11:00 IST

- **Progression**: `2d9c684` --> `05a4005` --> `25fa1d4`
- **Old Commit Hash**: `2d9c684` (changelog commit: `05a4005`)
- **New Commit Hash**: `25fa1d4`
- **Timestamp (IST)**: `2026-12-24 15:11:00 IST`
- **Commit Message**: `feat(report): add Report Found Item form with found date, storage details, and preferred contact method`

### Progression Summary
Added storageDetails on ItemReport and sample found items so finders can clearly specify safe item custody.
Tailored ReportItemScreen's Found mode with Found location, Found date picker, quick storage preset chips, validated Storage details, and Preferred contact method.
Updated ItemDetailScreen to display Found date, Storage details, and Preferred contact metadata on opened reports.
Verified 0 analyzer issues with `flutter analyze` and passed all 18 tests in `test/widget_test.dart`.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ remains 2026-12-24__14-12-29.log (0 B, empty) while prompts continue directly in the IDE chat.
Earlier session logs (2026-12-24__12-52-23.log and 2026-12-24__13-00-09.log) were documented in prior checkpoints.
All committed files match the Report Found Item feature scope with no secrets or build outputs staged.

---

## [2d9c684] - 2026-12-24 15:07:00 IST

- **Progression**: `86015da` --> `3ada62f` --> `2d9c684`
- **Old Commit Hash**: `86015da` (changelog commit: `3ada62f`)
- **New Commit Hash**: `2d9c684`
- **Timestamp (IST)**: `2026-12-24 15:07:00 IST`
- **Commit Message**: `feat(report): add Report Lost Item form with photo upload, date/time, contact preference, and notes`

### Progression Summary
Extended ItemReport and sample items with photoLabel, eventDateLabel, eventTimeLabel, ContactPreference, contactDetail, and additionalNotes.
Added PhotoUploadPicker for attaching, previewing, and removing an item photo via camera or gallery options.
Upgraded ReportItemScreen with title, description, category chips, photo upload, last seen location, date/time pickers, validated contact preference, and additional notes.
Updated ItemDetailScreen to display the new report metadata and verified 0 analyzer issues and 17/17 passing tests in `test/widget_test.dart`.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ remains 2026-12-24__14-12-29.log (0 B, empty) as the prompt was delivered directly in the IDE chat.
Earlier logs (2026-12-24__12-52-23.log and 2026-12-24__13-00-09.log) were recorded against prior checkpoints.
All committed files match the Report Lost Item form requirements with no secrets or build artifacts included.

---

## [86015da] - 2026-12-24 14:46:00 IST

- **Progression**: `8ef0568` --> `915dac7` --> `86015da`
- **Old Commit Hash**: `8ef0568` (changelog commit: `915dac7`)
- **New Commit Hash**: `86015da`
- **Timestamp (IST)**: `2026-12-24 14:46:00 IST`
- **Commit Message**: `feat(core): add authentication, 4-step onboarding, and Home Dashboard`

### Progression Summary
Added the Findora Authentication module with sign-up, login, password reset, profile logout confirmation, field validators, error banners, and optional Google Sign-In.
Created the 4-step Onboarding Flow explaining lost reporting, found reporting, resident connections, and live update tracking, with first-launch gating and Profile replay.
Upgraded the Home Dashboard in ExploreScreen with live search, category/type filters, RecentActivityCard, and pre-selected "Report Lost" / "Report Found" quick buttons.
Verified zero analyzer issues with `flutter analyze` and passed all 16 widget and contrast tests in `test/widget_test.dart`.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/ is 2026-12-24__14-12-29.log (0 B, empty) as the session continued inside the IDE chat.
Earlier logs 2026-12-24__12-52-23.log and 2026-12-24__13-00-09.log were already recorded against the previous checkpoint.
All staged and committed changes reflect the requested Authentication, Onboarding, and Home Dashboard features with no secrets or build artifacts.

---

## [8ef0568] - 2026-12-24 14:22:00 IST

- **Progression**: `a92d0d4` --> `8ef0568`
- **Old Commit Hash**: `a92d0d4`
- **New Commit Hash**: `8ef0568`
- **Timestamp (IST)**: `2026-12-24 14:22:00 IST`
- **Commit Message**: `feat(brand): initialize Findora project setup and accessible community brand identity`

### Progression Summary
Scaffolded the mobile-first Findora Flutter project in Source-Code/ for neighbourhood lost and found reporting.
Added the responsive layout system, centralized AppRouter, and reusable core widgets (buttons, inputs, badges, chips, and rounded cards).
Designed Findora's community brand identity with a custom pin/beacon mark, WCAG AA accessible light/dark palettes, and clean Material 3 typography.
Verified zero analyzer issues with `flutter analyze` and passed all 7 widget and contrast tests in `test/widget_test.dart`.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__12-52-23.log (509 B) and 2026-12-24__13-00-09.log (475 B) cover the prompt entry for this milestone.
They record typing the Findora Project Setup and Brand Identity requirements in VS Code and Chrome.
The newest file, 2026-12-24__14-12-29.log, is 0 B (empty), and no secrets or build artifacts were staged.
All committed files match the requested Findora project setup and brand identity implementation.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
