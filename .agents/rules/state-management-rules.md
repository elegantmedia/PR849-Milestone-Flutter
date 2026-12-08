---
trigger: always_on
---

# State Management Rules (Provider / ChangeNotifier)

## 1. State Management Approach
- Use **Provider** with **ChangeNotifier** for state management throughout the application.
- Controllers extend `ChangeNotifier` and live in the `controller/` directory of each feature.
- All state changes must go through `notifyListeners()` — never mutate state silently.

## 2. Controller Definitions
- Controller classes must extend `ChangeNotifier`.
- Keep controllers focused on a single feature or concern.
- State should be encapsulated within the controller — expose state via getters, not public fields.
- Include user-safe error messages when operations fail; do not expose raw exception text to the UI.

## 3. UI Integration
- Use `Consumer<T>` for rendering UI that depends on controller state.
- Use `Selector<T, S>` when a widget only needs a specific part of the controller state (for performance).
- Use `context.read<T>()` for one-off actions (e.g., calling a method on button press).
- Use `context.watch<T>()` sparingly — prefer `Consumer`/`Selector` for explicit rebuild scoping.
- Keep side effects (navigation, dialogs, snackbars) out of `build()` methods. Use `addPostFrameCallback` or listener patterns when needed.
- **Strictly Avoid Stream/Listener to `setState` Rebuilds**:
  - **NEVER** listen to streams (`stream.listen(...)`) or attach listeners (`controller.addListener(...)`) just to extract data into local variables and call `setState()` to rebuild the `build()` method.
  - Listeners/subscriptions are strictly for **one-off UI side effects** (navigation, showing dialogs, displaying snackbars/toasts).
  - For stream-based UI rendering, strictly use declarative `StreamBuilder` scoped directly to the widget subtree requiring the data.
  - For controller state rendering, use `Consumer<T>` or `Selector<T, S>` to scope rebuilds.

## 4. Dependency Injection
- Resolve controllers and services through `get_it` in `lib/bootstrap.dart`.
- Inject dependencies (other services, repositories) via constructors.
- Do not instantiate services or repositories directly in view widgets.
- Use `registerSingleton`, `registerSingletonAsync`, or `registerSingletonWithDependencies` as appropriate.

## 5. setState Policy
- In new feature flows, avoid `setState`. Use `ChangeNotifier.notifyListeners()` and `Consumer`/`Selector` for UI rebuilds.
- Existing legacy pages may keep `setState` temporarily for purely local UI behavior (e.g., toggling a checkbox) until they are refactored.
- Do not introduce new long-lived business logic in `setState` blocks.
- **NEVER** use `setState()` in stream subscriptions or listeners to rebuild the `build()` method.

## 6. Service Layer
- Services in `controller/` handle API calls, data transformations, and business logic.
- Services should not directly depend on Flutter UI classes (`BuildContext`, etc.).
- Repositories abstract data access (local storage, API) and are consumed by services/controllers.
