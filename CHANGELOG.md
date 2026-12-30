# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [a5831fc] - 2026-12-30 18:59:20 IST

- **Progression**: `4b443cb` --> `23c4e7e` --> `a5831fc`
- **Old Commit Hash**: `4b443cb` (changelog commit: `23c4e7e`)
- **New Commit Hash**: `a5831fc`
- **Timestamp (IST)**: `2026-12-30 18:59:20 IST`
- **Commit Message**: `test: add end-to-end learner journey flow`

### Progression Summary
Added an end-to-end learner journey widget/integration test covering fresh launch, registration, dashboard, categories, search, bookmarks, quiz completion and result, profile progress history, profile navigation, logout, and login.
Verified bookmarks, completed topic progress, saved quiz results, and session state persist through navigation and after re-login.
Corrected the new test's login-screen assertion; final results are 1/1 journey flow passing and 91/91 total tests passing, with flutter analyze clean and debug x64 APK built.
No application code was changed in this step.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.
Changes were derived from the widget test run and code review, not keylogger data.

---

## [4b443cb] - 2026-12-30 18:55:05 IST

- **Progression**: `2404ee4` --> `b6c9c7c` --> `4b443cb`
- **Old Commit Hash**: `2404ee4` (changelog commit: `b6c9c7c`)
- **New Commit Hash**: `4b443cb`
- **Timestamp (IST)**: `2026-12-30 18:55:05 IST`
- **Commit Message**: `test: add unit tests for core app logic`

### Progression Summary
Added dedicated unit tests for name, email, and password validation, content search matching, quiz scoring and navigation, bookmark storage, completed-topic progress, and local storage persistence.
Tightened email validation to reject malformed dot placements and trailing domains, and made quiz question and quiz result JSON parsing handle wrong field types without throwing.
Verified 37 passing unit tests and 90 passing tests overall, with flutter analyze clean and a debug x64 APK build succeeding.
No new user-facing features were added beyond validation and parser hardening.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.
Changes were derived from the unit test runs and code review, not keylogger data.

---

## [2404ee4] - 2026-12-30 18:45:29 IST

- **Progression**: `1a9778f` --> `8bc6663` --> `2404ee4`
- **Old Commit Hash**: `1a9778f` (changelog commit: `8bc6663`)
- **New Commit Hash**: `2404ee4`
- **Timestamp (IST)**: `2026-12-30 18:45:29 IST`
- **Commit Message**: `feat: polish responsive UI and form submission guards`

### Progression Summary
Made dashboard feature cards, metadata rows, quiz headers, profile progress, quick reference tiles, and detail labels adapt cleanly to narrow screens and large text.
Guarded login, registration, and profile edit submissions against duplicate taps while preserving inline validation feedback.
Added UI polish regression tests covering small dark screens, large text, all tabs and detail screens, quiz results, auth validation, and offline local storage.
Verified with flutter analyze, 53 passing tests, and a debug x64 APK build.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.
Changes were derived from the UI review and test results, not keylogger data.

---

## [1a9778f] - 2026-12-30 18:28:45 IST

- **Progression**: `ed76126` --> `234970a` --> `1a9778f`
- **Old Commit Hash**: `ed76126` (changelog commit: `234970a`)
- **New Commit Hash**: `1a9778f`
- **Timestamp (IST)**: `2026-12-30 18:28:45 IST`
- **Commit Message**: `feat: harden local storage validation and persistence`

### Progression Summary
Hardened LocalStore reads with safe defaults for malformed, missing, invalid, or mistyped session, account, bookmark, progress, quiz, and preference data.
Filtered corrupt stored entries while preserving valid accounts, bookmarks, completed topics, quiz history, and profile updates.
Added validation for session emails, account registration, profile edits, quiz results, and theme and text-size settings.
Added local storage tests for safe defaults, mixed valid and invalid records, full persistence, and an app restart flow across all saved data types.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [ed76126] - 2026-12-30 18:20:17 IST

- **Progression**: `5115201` --> `0097add` --> `ed76126`
- **Old Commit Hash**: `5115201` (changelog commit: `0097add`)
- **New Commit Hash**: `ed76126`
- **Timestamp (IST)**: `2026-12-30 18:20:17 IST`
- **Commit Message**: `feat: add profile settings and editable local account`

### Progression Summary
Added editable local profile for name and email with validation, duplicate checks, session sync, and new login email support.
Added app-wide theme mode, text size, and confirm-before-logout preferences persisted locally.
Added an Application information screen and expanded Profile with settings and logout confirmation.
Added profile and settings tests for persistence, restart recovery, login with the updated email, app info, preferences, and logout.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [5115201] - 2026-12-30 15:42:15 IST

- **Progression**: `403f8d7` --> `728704b` --> `5115201`
- **Old Commit Hash**: `403f8d7` (changelog commit: `728704b`)
- **New Commit Hash**: `5115201`
- **Timestamp (IST)**: `2026-12-30 15:42:15 IST`
- **Commit Message**: `feat: track learning progress and quiz history`

### Progression Summary
Added local completed-topic tracking and toggle controls on topic detail screens.
Added persisted quiz history while keeping the latest result and migrating the previous saved result.
Expanded Profile with a learning progress overview, completed topics list, and quiz scores and history.
Added progress tests covering persistence, malformed data, completion toggles, restart recovery, and score display.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [403f8d7] - 2026-12-30 15:27:35 IST

- **Progression**: `97af72f` --> `a4472ba` --> `403f8d7`
- **Old Commit Hash**: `97af72f` (changelog commit: `a4472ba`)
- **New Commit Hash**: `403f8d7`
- **Timestamp (IST)**: `2026-12-30 15:27:35 IST`
- **Commit Message**: `feat: add offline refund quick reference cards`

### Progression Summary
Added eight offline refund awareness quick reference cards backed by a local JSON asset.
Built a reference card list and detail viewer with short explanations, remember tips, progress, and previous/next navigation.
Added dashboard entry navigation plus back-to-all-cards and back-to-dashboard flow.
Added repository and widget tests covering offline content, card navigation, boundaries, and dashboard return.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [97af72f] - 2026-12-30 15:22:17 IST

- **Progression**: `22b5d04` --> `dbcff41` --> `97af72f`
- **Old Commit Hash**: `22b5d04` (changelog commit: `dbcff41`)
- **New Commit Hash**: `97af72f`
- **Timestamp (IST)**: `2026-12-30 15:22:17 IST`
- **Commit Message**: `feat: persist quiz results and add result review`

### Progression Summary
Added a locally persisted quiz result model and LocalStore save/load support with validation.
Expanded the result screen with correct and incorrect answer review sections showing question answers.
Kept percentage, feedback, and retry while adding Back to dashboard navigation and last-attempt display.
Added tests for result persistence, malformed stored data, answer review, restart recovery, full-score run, and dashboard navigation.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [22b5d04] - 2026-12-30 15:16:38 IST

- **Progression**: `9d4a45b` --> `a3f2b61` --> `22b5d04`
- **Old Commit Hash**: `9d4a45b` (changelog commit: `a3f2b61`)
- **New Commit Hash**: `22b5d04`
- **Timestamp (IST)**: `2026-12-30 15:16:38 IST`
- **Commit Message**: `feat: add offline refund awareness quiz`

### Progression Summary
Added an offline ten-question refund awareness quiz stored in a local JSON asset.
Implemented multiple-choice selection, question navigator, previous/next navigation, and progress tracking.
Added local score calculation with percentage, correct/incorrect totals, feedback, and retry flow.
Connected the Quiz tab in bottom navigation and added repository, session, and full widget-flow tests.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [9d4a45b] - 2026-12-30 15:08:09 IST

- **Progression**: `cdf2f78` --> `7504c55` --> `9d4a45b`
- **Old Commit Hash**: `cdf2f78` (changelog commit: `7504c55`)
- **New Commit Hash**: `9d4a45b`
- **Timestamp (IST)**: `2026-12-30 15:08:09 IST`
- **Commit Message**: `feat: add locally persisted topic bookmarks`

### Progression Summary
Implemented locally persisted topic bookmarks with add, remove, and offline retrieval support.
Added a Saved tab showing bookmarked topics with reopen and remove actions plus an empty-state browse shortcut.
Connected bookmark toggling to topic details, bottom navigation, and state refresh on return.
Added unit and widget tests covering bookmark persistence, restart recovery, Saved list actions, and removal.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [cdf2f78] - 2026-12-30 15:02:05 IST

- **Progression**: `f78c1dc` --> `26d3970` --> `cdf2f78`
- **Old Commit Hash**: `f78c1dc` (changelog commit: `26d3970`)
- **New Commit Hash**: `cdf2f78`
- **Timestamp (IST)**: `2026-12-30 15:02:05 IST`
- **Commit Message**: `feat: add offline refund topic search`

### Progression Summary
Added offline topic search across local categories, explanations, examples, and key points.
Implemented case-insensitive multi-term matching with selectable result cards and topic navigation.
Added clear-search controls, preserved queries on return, and clear no-result messaging.
Added search unit and widget tests for case-insensitive matching, navigation, clearing, and empty results.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [f78c1dc] - 2026-12-30 14:53:25 IST

- **Progression**: `3374d86` --> `0ceb0b0` --> `f78c1dc`
- **Old Commit Hash**: `3374d86` (changelog commit: `0ceb0b0`)
- **New Commit Hash**: `f78c1dc`
- **Timestamp (IST)**: `2026-12-30 14:53:25 IST`
- **Commit Message**: `feat: add topic explanations and practical examples`

### Progression Summary
Expanded all locally stored refund topics with structured explanation headings and practical examples.
Updated topic screens with readable sections, overview, key points, and offline availability labels.
Added previous and next topic navigation plus the return-to-categories flow.
Added content and widget tests covering sections, examples, offline labels, and topic navigation.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [3374d86] - 2026-12-30 14:47:20 IST

- **Progression**: `6a992a2` --> `7a7771c` --> `3374d86`
- **Old Commit Hash**: `6a992a2` (changelog commit: `7a7771c`)
- **New Commit Hash**: `3374d86`
- **Timestamp (IST)**: `2026-12-30 14:47:20 IST`
- **Commit Message**: `feat: add refund awareness categories and topics`

### Progression Summary
Added four locally stored refund awareness categories with icons and ten topics.
Built a selectable category browser with topic cards and detailed offline reading screens.
Connected category selection and topic navigation inside the Learn tab and dashboard flow.
Added content repository and widget tests for local assets, categories, topic switching, and navigation.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [6a992a2] - 2026-12-30 14:34:03 IST

- **Progression**: `229af4b` --> `33c9ddd` --> `6a992a2`
- **Old Commit Hash**: `229af4b` (changelog commit: `33c9ddd`)
- **New Commit Hash**: `6a992a2`
- **Timestamp (IST)**: `2026-12-30 14:34:03 IST`
- **Commit Message**: `feat: create dashboard with navigation and summaries`

### Progression Summary
Replaced the placeholder home page with a personalised Refundia dashboard.
Added welcome banner, offline learning summaries, and four feature cards with guides.
Added Learn and Profile tabs with bottom navigation, account summary, and logout.
Added widget tests covering dashboard content, cards, tabs, guides, and logout.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [229af4b] - 2026-12-30 14:22:07 IST

- **Progression**: `fc8c4d9` --> `269d19e` --> `229af4b`
- **Old Commit Hash**: `fc8c4d9` (changelog commit: `269d19e`)
- **New Commit Hash**: `229af4b`
- **Timestamp (IST)**: `2026-12-30 14:22:07 IST`
- **Commit Message**: `feat: implement local login and registration`

### Progression Summary
Added local login and registration screens with validation and password visibility.
Added SharedPreferences-backed accounts with demo password hashing and session persistence.
Connected login, registration, session restore, and logout across named app routes.
Added widget tests covering registration, login, validation, errors, password toggle, and logout.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [fc8c4d9] - 2026-12-30 13:05:30 IST

- **Progression**: `6c9bc1c` --> `00b6368` --> `fc8c4d9`
- **Old Commit Hash**: `6c9bc1c` (changelog commit: `00b6368`)
- **New Commit Hash**: `fc8c4d9`
- **Timestamp (IST)**: `2026-12-30 13:05:30 IST`
- **Commit Message**: `feat: add splash screen and session navigation`

### Progression Summary
Added the Refundia splash screen with app branding and session checking.
Created named routes and session storage for splash, login, and home screens.
Added a logout path that clears the session and resets navigation to login.
Added widget tests for splash, session entry, and logout navigation.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [6c9bc1c] - 2026-12-30 12:57:42 IST

- **Progression**: `f59239b` --> `6c9bc1c`
- **Old Commit Hash**: `f59239b`
- **New Commit Hash**: `6c9bc1c`
- **Timestamp (IST)**: `2026-12-30 12:57:42 IST`
- **Commit Message**: `feat: add Refundia design system and theme`

### Progression Summary
Added a reusable Material 3 design system for Refundia.
Created colour, spacing, typography, and component themes for light and dark modes.
Added shared button, card, text field, and section header widgets.

### Keylogger Report
Only the labelled synthetic sample log is tracked; no real keystroke data was added.
Real local keylogger logs remain ignored and were not read or committed.
No keylogger source was executed or compiled for this commit.

---

## [bd1e255] - 2026-12-30 11:59:33 IST

- **Progression**: `3d6546c` --> `bd1e255`
- **Old Commit Hash**: `3d6546c`
- **New Commit Hash**: `bd1e255`
- **Timestamp (IST)**: `2026-12-30 11:59:33 IST`
- **Commit Message**: `feat: set up Refundia Flutter project`

### Progression Summary
Set up the Refundia Flutter project identity and simple folder structure.
Updated app name, Android applicationId/namespace, label, theme, and web metadata.
Replaced RainWater placeholder screens with a basic Refundia home screen.
Added project ignore rules, a synthetic sample log, and a refreshed widget test.

### Keylogger Report
Only the clearly labelled synthetic sample log was staged; its contents are invented demo data.
A separate local .log file was detected and left ignored without reading or committing it.
No keylogger source was executed or compiled during this work.

---
