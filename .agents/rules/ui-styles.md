---
trigger: always_on
---

# UI Development Rules

Follow these rules strictly when creating or modifying UI in the Starter App. These rules ensure consistency with the existing design system and utility infrastructure.

## 1. Component Usage (Facade Pattern)
Always prefer existing "Common" widgets over raw Flutter widgets. Use the static factory methods (Facade) when available.
- **Buttons**: Use `CommonButton.primary()`, `CommonButton.outline()`, or `CommonButton.text()`. 
    - *Avoid*: `ElevatedButton`, `OutlinedButton`, `TextButton`.
- **Inputs**: Use specialized fields from `lib/utils/widgets/form_fields/`: `CommonFormField`, `AuthFormFields` (email, password), `PhoneFormField`.
- **Dialogs/Sheets**: Use `CommonDialog` and `CommonBottomSheet` from `lib/utils/widgets/`.
- **Loading**: Use `CommonCircularLoader` from `lib/utils/widgets/common_cir_loader.dart`.
- **Shimmers**: Use `CommonShimmer` from `lib/utils/widgets/common_shimmer.dart`.
- **Step Indicators**: Use `StepIndicator` from `lib/utils/widgets/step_indicator.dart`.
- **Dividers**: Prefer shared divider widgets if available in `lib/utils/widgets/`; otherwise use themed `Divider`/`VerticalDivider`.

## 2. Spacing and Layout
- **Fixed Gaps**: Use the `Gaps` constants from `lib/utils/assets/spacing.dart` (via `lib/utils/assets/assets.dart`) for consistent spacing.
  - *Usage*: `Gaps.gapSm8`, `Gaps.gapMd16`
    - *Avoid*: `SizedBox(height: 16)`, `Padding` for simple gaps, or raw `Gap(16)`.
- **Relative Gaps**: Use `RelativeGap(mainAxisExtent: 0.2)` from `lib/utils/widgets/relative_gap.dart` for layout gaps that should be a percentage of screen size.
- **Padding**: Use `AppSpacing` tokens for `EdgeInsets`.
    - *Usage*: `AppSpacing.allMd16`, `AppSpacing.horizontalLg24`, `AppSpacing.verticalSm8`.
    - *Avoid*: Raw `EdgeInsets.symmetric(horizontal: 16)`.
- **Alignment**: Use `ExtendedColumn` from `lib/utils/widgets/extended_column.dart` when you need built-in spacing/alignment behavior; otherwise use `Column`/`Row` with spacing tokens.

## 3. Theming and Styling
Use the context extensions from `lib/utils/extensions/context_extensions.dart` for all theme-related properties.
- **Context Shortcuts**: Always use `context.theme`, `context.colorScheme`, and `context.themeColors`.
- **Text Styles**: ONLY use the extension methods on `context` defined in `lib/app/controller/app_text_styles.dart`. 
  - *Body*: `context.bodySmall()` (12px), `context.bodyDefault()` (14px), `context.bodyLarge()` (16px).
  - *Headlines*: `context.headline1()` (22px), `context.headline2()` (18px), `context.headline3()` (16px), `context.headline4()` (14px).
  - *Buttons*: `context.buttonPrimary()`.
  - *Forms*: `context.formHint()`, `context.formLabel()`.
  - *Navigation*: `context.navBarAction()`, `context.navBarTitle()`.
  - *Tabs*: `context.tabSelected()`, `context.tabUnselected()`.
  - *Alerts*: `context.alertDialogButton()`.
  - *Standalone functions*: `platypi(fontSize: FontSize.xl)` and `notoSans(fontSize: FontSize.s)` for non-context scenarios (theme definitions, etc.).
    - *Restriction*: Never create inline `TextStyle` objects or use `GoogleFonts` directly in UI code.
    - *Fluent API*: Use the fluent API from `TextStyleFluentExtension` for minor styling overrides (e.g., `context.bodyDefault().bold.italic`, `context.headline2().setColor(Colors.blue)`).
  - *Parameters*: Prefer passing properties directly into the extension methods when available (e.g., `context.bodyDefault(color: context.colorScheme.primary)`).
- **Typography Scale**: Adhere to the `FontSize` enum and font family definitions in `lib/app/controller/app_text_styles.dart`.
- **Colors**: ALWAYS use `context.colorScheme` and theme-driven values from `context.theme` / `context.themeColors`.
    - *Avoid*: Never use hardcoded colors like `Colors.white`, `Colors.black`, or raw `Color(0x...)` in UI code.
    - *Theme Usage*: Use `context.colorScheme.surface` for backgrounds that are white in light mode, or `context.colorScheme.onPrimary` for text on primary colors.
  - *Custom Colors*: If a brand-specific color is needed, add it to `ThemeServiceProvider` in `lib/app/controller/theme.dart` before using it in UI.
- **Borders**: Use `AppRadius` constants from `lib/utils/assets/radius.dart`.
    - *Usage*: `AppRadius.allMd12`, `AppRadius.allSm8` (for `BorderRadius`), `AppRadius.circularLg16` (for `Radius`).
    - *Avoid*: Raw `BorderRadius.circular(12)`.

## 4. Responsive Logic
- **Screen Metrics**: Use `context.screenWidth`, `context.screenHeight`, `context.isLandscape`, and `context.screenPadding`.
    - *Avoid*: `MediaQuery.of(context).size.width` or `MediaQuery.sizeOf(context)`.
- **Responsive Helpers**: Use `context.isMobile`, `context.isTablet`, `context.isDesktop` for breakpoint-based layouts.
- **Safe Area**: Use `context.safeAreaTop`, `context.safeAreaBottom` for safe area insets.
- **Screen Scaling**: Use `.w`, `.h`, `.r` extensions for scaled dimensions (via `flutter_screenutil`).

## 5. Coding Style
- **Atomic Design**: Follow the Atomic Design principles found in `lib/utils/widgets/form_fields/`. Compose complex components (Molecules) from simpler ones (Atoms/Base components).
- **Widget Extraction**: DO NOT create private widget builder methods (e.g., `Widget _buildLabel(...)`). Instead, extract them into separate `StatelessWidget` classes and place them in a `widgets` folder within the feature's directory or in `lib/utils/widgets/` for shared components.
- **One Widget Per File**: Files should contain only ONE widget class. Do not place multiple `StatelessWidget` or `StatefulWidget` classes in the same file. Create a separate file for each widget and export them using barrel files.
- **Lints**: Adhere to the rules in `analysis_options.yaml` (based on `very_good_analysis`). Always use `const` where possible. Require trailing commas.
- **L10n**: Use `context.l10n.keyName` for all user-facing strings.
- **Barrel Exports**: Use barrel files to organize exports within directories. 
    - *Exports*: A directory should have a barrel file that exports all public components within it.
    - *Imports*: Prefer importing from the barrel file rather than individual files (e.g., `import 'package:starter/utils/utils.dart'` instead of multiple imports from `utils/widgets/...`).

## Example (Correct Pattern)
```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    body: Padding(
      padding: AppSpacing.allMd16,
      child: ExtendedColumn(
        children: [
          Text(context.l10n.welcome, style: context.headline1()),
          Gaps.gapMd16,
          CommonFormField(controller: _emailController),
          Gaps.gapSm8,
          CommonButton.primary(
            onPressed: () => _handleSubmit(),
            label: context.l10n.submit,
          ),
        ],
      ),
    ),
  );
}
```
