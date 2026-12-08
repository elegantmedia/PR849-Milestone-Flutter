---
name: implement_flutter_feature
description: Use this skill when asked to create a new feature, UI screen, or implement anything in the Flutter frontend codebase.
---

# Flutter Feature Implementation Guidelines

When implementing a new feature in this Flutter project, you must strictly adhere to the following architecture, state management, UI, and localization guidelines.

## 1. Feature-First Architecture (Strict)

Every feature MUST be organized into the proper directory structure:
* **`controller/`**: Contains services (API calls), repositories (data access), state controllers (`ChangeNotifier`), and interceptors. Does NOT contain UI code.
* **`model/`**: Contains data models (DTOs, entities, JSON serialization). This layer is entirely independent of external frameworks and NEVER imports from controller or view layers.
* **`view/`**: Contains UI pages (screens). Views consume state from controllers via `Provider`/`Consumer`.
* **`widgets/`** (optional): Contains reusable UI components specific to this feature.

### Example Feature Structure
```
lib/feature_name/
├── feature_name.dart          # Barrel export
├── controller/
│   ├── controller.dart        # Barrel export
│   ├── service.dart           # API calls, business logic
│   ├── repository.dart        # Data access abstraction
│   └── states.dart            # ChangeNotifier controller
├── model/
│   ├── model.dart             # Barrel export
│   └── feature_model.dart     # Data models
├── view/
│   ├── view.dart              # Barrel export
│   └── feature_page.dart      # UI screen
└── widgets/
    ├── widgets.dart            # Barrel export
    └── feature_widget.dart     # Reusable UI components
```

## 2. State Management (Provider / ChangeNotifier Only)

* **Strictly use Provider** with `ChangeNotifier` for all state management.
* Controllers extend `ChangeNotifier` and call `notifyListeners()` for state updates.
* Use `Consumer<T>` or `Selector<T, S>` in the UI to rebuild only the parts that depend on specific state.
* In new feature flows, do not use `setState`; use `ChangeNotifier` instead.
* **Strictly Avoid Stream/Listener to `setState` Rebuilds**:
  - **NEVER** listen to streams (`stream.listen()`) or attach listeners (`controller.addListener()`) just to extract data into local variables and call `setState(() {})` to trigger a widget `build()` rebuild. This anti-pattern is strictly forbidden.
  - Subscriptions/listeners are strictly for **one-off UI side effects** (e.g. navigation, displaying a dialog or snackbar).
  - For streams in UI: Use declarative `StreamBuilder` scoped directly to the widget needing the data.
  - For controller state: Use `Consumer<T>` or `Selector<T, S>` to minimize rebuild scope without rebuilding the entire widget tree.
* Register controllers in `lib/bootstrap.dart` using `get_it`.

## 3. Theming & Colors (No Hardcoding)

* **NEVER hardcode colors** (e.g., `Colors.red` or `Color(0xFF...)`).
* All colors must be pulled from `context.colorScheme`, `context.theme`, or `context.themeColors`.
* If a new color is introduced in a design, add it to `ThemeServiceProvider` in `lib/app/controller/theme.dart` before using it in widgets.

## 4. Text Styles (No Hardcoding)

* **NEVER create inline `TextStyle` objects** or use `GoogleFonts` directly in UI code.
* Use context extension methods from `lib/app/controller/app_text_styles.dart`:
  - Body: `context.bodySmall()`, `context.bodyDefault()`, `context.bodyLarge()`
  - Headlines: `context.headline1()`, `context.headline2()`, `context.headline3()`, `context.headline4()`
  - Buttons: `context.buttonPrimary()`
  - Forms: `context.formHint()`, `context.formLabel()`
* Use the fluent API for minor overrides: `context.bodyDefault().bold`, `context.headline2().setColor(...)`.

## 5. UI Components (Reuse Common Widgets)

* Strictly use the predefined common widgets located in `lib/utils/widgets/` to maintain UI consistency.
* **Buttons:** Use `CommonButton.primary()`, `CommonButton.outline()`, `CommonButton.text()` from `lib/utils/widgets/buttons/`.
* **Form Fields:** Use widgets from `lib/utils/widgets/form_fields/`.
* **Dialogs/Bottom Sheets:** Use `CommonDialog` and `CommonBottomSheet`.
* **Loading:** Use `CommonCircularLoader` for spinners.
* **Shimmers:** Use `CommonShimmer` for loading placeholders.
* **Spacing:** Use `Gaps` and `AppSpacing` tokens instead of raw `SizedBox` for margins and paddings.
* **Radii:** Use `AppRadius` constants instead of raw `BorderRadius.circular(...)`.
* **Widget Extraction (No Helper Methods):** DO NOT create private helper methods that return `Widget` (e.g., `Widget _buildHeader() {...}`). Instead, extract them into proper `StatelessWidget` or `StatefulWidget` classes. Place these extracted widgets in a `widgets/` folder within the feature directory.
* **One Widget Per File:** Files should contain only ONE widget class. Create a separate file for each widget and export them using barrel files.

## 6. Code Quality & Formatting

* **Imports:** Always organize import statements alphabetically and remove any unused imports. Use package imports (`package:starter/...`) for files in the `lib` directory instead of relative imports.
* **Formatting & Fixing (Scoped):** Ensure all modified files are properly formatted and end with a newline character. **IMPORTANT:** Only run `dart format` or `dart fix --apply` on the specific feature directory you are working on (e.g., `dart format lib/feature_name/`). **NEVER** run these commands on the entire `lib/` directory, as it will mess up unrelated files and pollute git history.
* **Trailing Commas:** Always use trailing commas per `analysis_options.yaml`.

## 7. Localization (Strict L10n)

* **NEVER hardcode user-facing text** in the UI.
* All strings must be localized.
* Current project baseline is English-only. Add new strings to `lib/l10n/arb/app_en.arb`.
* Keep localization keys structured so adding additional locales later remains straightforward.
* Access strings in the UI using the localization context extension (e.g., `context.l10n.keyName`).

## 8. Error Handling

* Use `ApiError` from `lib/utils/network/exception.dart` for all API errors.
* Use the `onError<T>()` function to map raw exceptions to `ApiError`.
* Controllers should catch `ApiError` and surface user-friendly messages.
* Never let raw exceptions propagate to the view layer.

## Execution Workflow

1. **Analyze:** Understand the feature requirements and identify necessary models and services.
2. **Model:** Create data models in the `model/` directory.
3. **Controller:** Implement services, repositories, and `ChangeNotifier` controllers.
4. **Register:** Add dependency registrations to `lib/bootstrap.dart`.
5. **L10n:** Update `lib/l10n/arb/app_en.arb` with all new strings required for the UI.
6. **View:** Build the UI using `Consumer`/`Selector` for state and common widgets from `lib/utils/widgets/`.
7. **Route:** Add routes in `lib/app/controller/router.dart` if the feature has navigable pages.
8. **Review Check:** Verify that zero colors, text styles, or strings are hardcoded.
