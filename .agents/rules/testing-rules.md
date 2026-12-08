---
trigger: always_on
---

# Testing Rules & Architecture

These rules dictate the structural foundation, naming conventions, and best practices for all unit and widget tests in the application.

## 1. 1:1 Directory Mirroring (MANDATORY)
The `test/` directory MUST mirror the `lib/` directory structure 1:1 following **Feature-First Architecture**.
- **No Layer-First Root Directories**: NEVER create top-level directories like `test/models/`, `test/services/`, `test/controllers/`, or `test/widgets/`.
- **Feature Mirroring**: Tests for a feature belong inside `test/<feature>/<layer>/`.
  - Example: `lib/auth/controller/service.dart` → `test/auth/controller/service_test.dart`
  - Example: `lib/auth/model/auth.dart` → `test/auth/model/auth_test.dart`
  - Example: `lib/profile/controller/service.dart` → `test/profile/controller/service_test.dart`
  - Example: `lib/profile/model/profile.dart` → `test/profile/model/profile_test.dart`
  - Example: `lib/more/controller/controller.dart` → `test/more/controller/controller_test.dart`
- **Shared Utilities Mirroring**: Tests for code in `lib/utils/` belong inside `test/utils/`.
  - Example: `lib/utils/settings.dart` → `test/utils/settings_test.dart`
  - Example: `lib/utils/widgets/buttons/common_button.dart` → `test/utils/widgets/buttons/common_button_test.dart`
  - Example: `lib/utils/widgets/form_fields/auth_form_fields.dart` → `test/utils/widgets/form_fields/autofill_form_fields_test.dart`

## 2. File & Test Naming Conventions
- **1:1 File Names**: Always name test files by appending `_test.dart` to the exact source filename.
- **No Stuttering / Redundant Prefixes**: Do NOT prefix filenames with the feature name if the directory is already the feature.
  - *Correct*: `test/auth/controller/service_test.dart`
  - *Avoid*: `test/auth/controller/auth_service_test.dart` or `test/auth/auth_service_test.dart`
- **IDE Jump Compatibility**: Following this pattern enables IDE shortcuts (e.g. `Cmd+Shift+T` / `Ctrl+Shift+T` in VS Code / Android Studio) to jump directly between implementation and test.

## 3. Test Helpers & Fixtures
- Place shared test utilities, mock data constants, and test harnesses exclusively inside `test/helpers/`.
  - `test/helpers/pump_app.dart`: Extension for pumping widgets with MaterialApp, Localization, and Theme.
  - `test/helpers/test_data.dart`: Shared mock fixtures and constants.
- Do NOT scatter inline hardcoded mock payloads across multiple test files. Reusable test fixtures must be centralized in `test_data.dart`.

## 4. Mocking & Dependency Isolation
- Use `mocktail` for creating mock implementations (`class MockAuthService extends Mock implements AuthService {}`).
- **Reset GetIt**: If a test interacts with the `GetIt` service locator, always call `await GetIt.instance.reset()` in `setUp()` or `tearDown()` to prevent state leakage between tests.
- **Fallback Values**: Register mocktail fallback values (`registerFallbackValue(...)`) inside `setUpAll()`.
- Avoid mocking classes when a lightweight in-memory fake provides more realistic and maintainable behavior (e.g., `InMemoryInstallationStorage`).

## 5. Widget Testing Best Practices
- Always use `tester.pumpApp(widget)` to wrap components with required MaterialApp ancestors, theme, and localizations.
- Test both user interactions (`tester.tap()`, `tester.enterText()`) and UI state transitions (loading spinners, disabled buttons, error banners).
- Settle animations and timers cleanly using `await tester.pumpAndSettle()` or `await tester.pump()`.

## 6. Pre-Commit Verification
- Always run `flutter test` before completing test tasks to ensure 100% pass rate.
- Adhere to `analysis_options.yaml` lint rules inside `test/` as well as `lib/`.

