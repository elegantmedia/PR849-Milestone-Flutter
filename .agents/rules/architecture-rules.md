---
trigger: always_on
---

# Architecture & Development Rules

These rules dictate the structural foundation, architecture, and dependency management for the application.

## 1. Feature-First Architecture
The application follows **Feature-First Architecture**. We group code by feature, not by layer.
- **Enforcement Scope**: Apply these rules strictly to all new files and files touched during a task.
- **Feature Granularity**: Prefer cohesive feature modules. Split into sub-features only when the flow is large enough to justify the extra structure.
- **Shared Logic**: If multiple flows inside a feature share state or data, place shared logic in a `controller/` or `utils/` module within that feature directory.
- **Dependency Direction**: Avoid tight coupling between sibling modules. Prefer dependencies through shared `utils/` or core modules.
- **Pragmatic Adoption**: Do not force structural rewrites in untouched legacy areas. Apply improved structure when adding new flows or significantly modifying existing ones.

## 2. Layer Separation
Every new or touched feature code should separate its layers:
- **Controller Layer (`controller/`)**: Contains services (API calls, business logic), repositories (data access abstraction), state/controller classes (`ChangeNotifier` providers), and interceptors.
- **Model Layer (`model/`)**: Contains data models (JSON serialization, DTOs, entities). The model layer must NEVER import anything from the controller or view layers.
- **View Layer (`view/`)**: Contains pages (screens) and view-specific widgets. Views consume state from controllers via `Provider`/`Consumer`.
- **Widgets (`widgets/`)**: Optional per-feature directory for reusable UI components specific to that feature.

## 3. Dependency Injection
- **Strictly use `get_it`**: All dependencies (Services, Repositories, Controllers, Providers) must be registered and resolved using the `get_it` service locator in `lib/bootstrap.dart`.
- **Registration**: New or significantly modified features should register their dependencies in the `setup()` function within `lib/bootstrap.dart`.
- **Registration Order**: Be mindful of dependency cycles and order. Use `registerSingletonWithDependencies` when a service depends on other singletons. Always ensure dependencies are registered before dependents.

## 4. Routing
- **Strictly use `go_router`**: All navigation must be handled using the `go_router` package.
- **Declarative Navigation**: In new or touched code, avoid imperative `Navigator.push` calls. Use `context.goNamed()` or `context.pushNamed()` configured via route definitions in `lib/app/controller/router.dart`.

## 5. Barrel Exports
- **Organize via Index Files**: Use barrel files (e.g., `auth.dart`, `model.dart`, `view.dart`, `controller.dart`, `widgets.dart`, etc.) to organize exports within directories.
- **Export Encapsulation**: A directory should have a barrel file that exports all public components within it. 
- **Import Strategy**: Prefer importing from the barrel file rather than reaching into individual files (e.g., `import 'package:starter/auth/auth.dart'` instead of multiple imports from `auth/controller/...`, `auth/model/...`).

## 6. Widget Extraction & Atomic Design
- DO NOT create private widget builder methods inside stateful/stateless widgets (e.g., `Widget _buildLabel(...)`). 
- Instead, extract them into separate `StatelessWidget` classes and place them in the `widgets/` folder within the feature or in `lib/utils/widgets/` for shared components.
- Compose complex components from simpler ones following Atomic Design principles.

## 7. Environments
- **dotenv-based**: The app uses `.env` files for environment configuration, NOT native flavors.
  - Development: `lib/main_development.dart` → loads `env/.env.development`
  - Staging: `lib/main_staging.dart` → loads `env/.env.staging`
  - Production: `lib/main_production.dart` → loads `env/.env.production`
- **Environment Loading**: The `bootstrap()` function in `lib/bootstrap.dart` loads the correct env file based on `AppEnvironment`.
- **Never Commit Secrets**: Real `.env` files should be in `.gitignore`. Only `.env.example` template files should be tracked.
