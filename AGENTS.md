# AGENTS.md

Instructions for AI coding assistants working in this Flutter project.
Follow these rules unless the user explicitly says otherwise.

## Project context

- Reusable starter template for Flutter projects (current package name is `stucture`; update `package:stucture/...` if renamed in a derived project).
- Early-stage startup mindset: ship quickly without speculative abstractions. Add extra layers only when a real need appears (see "When to add more structure").

## Stack

- **Flutter + Dart 3** (use sealed classes, pattern matching, switch expressions)
- **Riverpod** (`flutter_riverpod`) for state management and dependency injection
- **GoRouter** (`go_router`) for navigation
- **Dio** (`dio`) for HTTP networking
- **Storage**: `shared_preferences` (`SharedPreferencesAsync`) and `flutter_secure_storage` (`FlutterSecureStorage`)
- **Errors**: sealed `Result<T>` (`Success` / `Err`) and sealed `Failure`

## Architecture: feature-first

```text
lib/
├── app/
│   ├── app.dart
│   ├── router.dart
│   └── theme/
│       ├── app_colors.dart
│       ├── app_radius.dart
│       ├── app_spacing.dart
│       ├── app_theme.dart
│       └── app_typography.dart
├── core/
│   ├── failure.dart
│   ├── guard.dart
│   ├── result.dart
│   ├── network/
│   │   ├── api_endpoints.dart
│   │   ├── dio_client.dart
│   │   ├── dio_error_mapper.dart
│   │   └── interceptors/
│   │       ├── auth_interceptor.dart
│   │       └── log_interceptor.dart
│   ├── storage/
│   │   ├── preferences_storage.dart
│   │   ├── secured_storage.dart
│   │   └── storage_keys.dart
│   ├── utils/
│   │   ├── currency_formatter.dart
│   │   ├── date_formatter.dart
│   │   ├── debouncer.dart
│   │   ├── logger.dart
│   │   └── validators.dart
│   └── value_objects/
│       ├── email.dart
│       ├── money.dart
│       └── phone_number.dart
├── features/
│   ├── auth/
│   │   ├── auth_controller.dart
│   │   ├── auth_repository.dart
│   │   ├── auth_state.dart
│   │   ├── user.dart
│   │   ├── pages/
│   │   │   ├── login_page.dart
│   │   │   └── register_page.dart
│   │   └── widgets/
│   └── home/
│       └── home_page.dart
├── main.dart
└── shared/
    ├── extensions/
    │   └── context_extensions.dart
    └── widgets/
        ├── app_button.dart
        ├── app_empty_view.dart
        ├── app_error_view.dart
        ├── app_loader.dart
        ├── app_text.dart
        ├── app_text_field.dart
        └── async_value_widget.dart
```

Rules:

1. **Group by feature, not by type.** Keep business logic and everything for a feature inside `features/<name>/`.
2. **Group by role only when multiple files exist.** Inside `features/<name>/`, organize across pages, widgets, controllers, repositories, states, and models. Put files in a subfolder (`pages/`, `widgets/`, `controllers/`, `repositories/`, `states/`, `models/`) only when there are multiple files of that kind; keep a single file directly under `features/<name>/` without a wrapper folder.
3. **Start inside the feature.** Move code to `shared/` or `core/` only when a second feature genuinely needs it.
4. **No cross-feature internal imports.** If feature A needs data or state from feature B, expose it through a Riverpod provider or move shared types to `core/`.
5. **Widgets never call Dio or parse JSON.** Only repositories touch the API.
6. **Create files only when functionality is actually required.**

## What we deliberately DO NOT use (for now)

Do not introduce these unless the user explicitly asks:

- `domain/`, `data/`, or `presentation/` subfolders, use cases, or separate entities vs. DTOs
- `datasources/` folders (only justified when combining remote API + local cache)
- Abstract repository interfaces (Dart classes have implicit interfaces; mock the concrete class)
- Unnecessary storage wrapper classes or interfaces
- CQRS naming (`GetXQuery`, `UpdateXCommand`); use plain methods like `getProfile()` and `updateProfile()`
- Barrel/re-export files (`auth.dart`, `core.dart`)
- Melos or multi-package setups
- `get_it`, `bloc`, or `provider` packages (Riverpod handles DI and state)

## Imports & lints

- Use direct imports without barrel files.
- Prefer package imports (`import 'package:stucture/...';`) everywhere rather than relative imports.
- Keep `analysis_options.yaml` on standard `package:flutter_lints/flutter.yaml` defaults (do not add strict custom lint rules that block builds).

## Core utilities & storage

- Keep `core/utils/` limited to reusable, feature-independent utilities with descriptive filenames (e.g., `date_formatter.dart`, not `helpers.dart` or `common.dart`). Reuse existing utilities before creating new ones.
- Keep storage configuration, providers (`preferencesStorageProvider`, `secureStorageProvider`), and `StorageKeys` inside `core/storage/`.
- Use `SharedPreferencesAsync` and `FlutterSecureStorage` directly through Riverpod providers without wrapper classes. Store sensitive data (auth tokens) in secure storage, and keep feature-specific persistence logic inside repositories.

## Error handling: Result, Failure & guard

- Repositories **never throw**. Every repository method returns `Future<Result<T>>`.
- `Result<T>` is sealed with `Success<T>(data)` and `Err<T>(failure)`.
- `Failure` is sealed (`core/failure.dart`).
- Do **not** duplicate `try/catch` blocks inside repository methods. Wrap API calls with `guard()`:

```dart
Future<Result<User>> login(String email, String password) => guard(
      () async {
        final res = await _dio.post(
          ApiEndpoints.login,
          data: {'email': email, 'password': password},
        );
        return User.fromJson(res.data as Map<String, dynamic>);
      },
      onDioError: (e) => e.response?.statusCode == 401
          ? const InvalidCredentialsFailure()
          : null,
    );
```

- `guard()` catches `DioException` (mapped via `DioErrorMapper.map`, with an optional `onDioError` override for endpoint-specific cases like login 401 -> `InvalidCredentialsFailure`), logs unexpected errors with stack trace, and returns `const Err(UnknownFailure())`. Never swallow errors silently.
- Global network concerns (attaching auth tokens, handling 401 token refresh / session expiration) belong in `AuthInterceptor` in `core/network/interceptors/`, not in repositories.
- Switch exhaustively on `Result<T>` (`Success` / `Err`) in controllers.
- **Keep `Failure` switching inside `DioErrorMapper` (and optional `onDioError` overrides), not in controllers or UI.** State management and widgets consume `failure.message` / `AsyncValue` errors rather than switching on every `Failure` subclass.
- Do not wrap pure synchronous functions that cannot fail in `Result`.

## Riverpod & UI conventions

- Expose repositories as providers in the same file:
  `final authRepositoryProvider = Provider((ref) => AuthRepository(ref.watch(dioProvider)));`
- **Simple read-only async data**: use `FutureProvider` / `FutureProvider.family` (exposing `AsyncValue<T>`).
- **API CRUD / async state**: use `AsyncNotifierProvider` exposing `AsyncValue<StateClass>`. At the `AsyncNotifier` edge, switch on `Result<T>` and surface `Err(:final failure)` via `AsyncValue.error` (e.g. throwing `failure` inside `build` / `AsyncValue.guard` or setting `AsyncError(failure, StackTrace.current)`). Repositories still never throw.
- **Synchronous state**: use `NotifierProvider` exposing a plain state class object.
- **UI**: widgets use `ConsumerWidget` (or `ConsumerStatefulWidget` only for local form controllers) and `ref.watch`. Render async state with `asyncValue.when(...)` / `AsyncValueWidget` and handle one-off errors/navigation side effects with `ref.listen(...)`.
- After a successful mutation, invalidate or refresh affected providers.
- Do not use `BuildContext`-based DI.

## Theme & shared UI widgets

- **Design tokens (`app/theme/`)**: use `AppSpacing`, `AppRadius`, `AppTypography`, and `context.colors` (`ColorScheme`) instead of magic numbers or hardcoded light-only colors. Keep `AppTypography.textTheme` colors unset so light/dark `ThemeData` adapts automatically.
- **Shared widgets (`shared/widgets/`)**:
  - `AppText`: use `.heading`, `.title`, `.body`, `.caption`, or `.label` on screens; use `AppText(...)` inside buttons/app bars so `DefaultTextStyle` is inherited.
  - `AppTextField`: use `.email`, `.password`, `.phone`, or `AppTextField(label: ...)` for consistent validation, keyboard types, and password visibility toggles.
  - `AppButton`: use `.primary`, `.secondary`, or `.outline` with `isLoading` and optional `icon`.
  - `AppLoader`, `AppErrorView`, `AppEmptyView`, and `AsyncValueWidget` for async/empty/error states.
- **Extensions**: use `context.colors`, `context.textTheme`, `context.isDarkMode`, and `context.showSnackBar(...)` from `context_extensions.dart`.

## Value objects & models

- Keep domain validation inside value objects (`Email`, `PhoneNumber`, `Money`). Do not wrap plain free text (names, bios, notes).
- Constructors are private (`const Email._(this.value)`), with `create(String)` returning `Result<X>` for user input (never throws), `parse(String)` throwing `FormatException` for trusted API data, plus `==`, `hashCode`, and `toString`.
- `PhoneNumber`: stored in E.164 format requiring an explicit `+<countryCode>` (`^\+[1-9]\d{7,14}$`).
- `Money`: stored as integer minor units (cents/paise) plus currency code; never use `double` for prices and never add or compare amounts of different currencies.
- **Models**: one immutable class per model (`final` fields, `const` constructor, `fromJson` / `toJson`), used for both JSON and app logic.
  - Use value objects in models when possible (e.g. `Email.parse`, `PhoneNumber.parse`, `Money`).
  - Keep IDs as plain `String` fields (do not introduce extension types for IDs).

## Workflow when adding a feature

1. Create `features/<name>/` (use `pages/`, `widgets/`, etc. only when multiple files of that role exist).
2. Write the model (`fromJson` / `toJson`, using value objects where applicable).
3. Write the repository using `ApiEndpoints`, `guard()`, and `Future<Result<T>>`; add its `Provider` in the same file.
4. Write the state class (if needed) and controller (`FutureProvider`, `AsyncNotifierProvider`, or `NotifierProvider`) handling `Result<T>` exhaustively.
5. Write pages and widgets (`ConsumerWidget`, `asyncValue.when(...)`, `ref.listen(...)`).
6. Register routes in `app/router.dart`.
7. Add tests.

## When to add more structure

Ask the user before adding `domain/`, `datasources/`, or separate DTOs for a feature when:

- Business logic is complex and reused across screens (pricing, eligibility, order totals)
- Offline-first caching combines local DB + remote API (`datasources/`)
- API shape and UI shape diverge significantly
- The team grows large enough that stricter layer boundaries are needed
- A backend migration requires decoupling API models

## Testing

- **Repositories**: mock `Dio` and assert both `Success` and `Err` paths (`expect(result, isA<Err>())`); never use `throwsA(...)` on repositories.
- **Value objects**: unit-test `create()` thoroughly (valid, invalid, empty, normalization) and `parse()`.
- **Controllers**: override providers with fakes using `ProviderContainer(overrides: [...])`.

## Code style

- Prefer `const` constructors and `final` fields.
- Prefer Dart 3 pattern matching and switch expressions over `if/else` chains on types.
- No business logic in widgets; no `setState` for shared or async state.
- Keep files small, single-purpose, and named in `snake_case.dart`; name providers `<thing>Provider`.
- Do not leave `print` statements; use `AppLogger` (`dart:developer` `log()`).

## Before finishing any task

- [ ] Project compiles and `flutter analyze` passes with default `flutter_lints`
- [ ] Direct package imports (`package:stucture/...`), no barrel files
- [ ] No duplicated `try/catch` in repositories (uses `guard()`)
- [ ] `Result<T>` handled with exhaustive `switch`
- [ ] No `Failure` type switching in controllers or UI
- [ ] No Dio or JSON parsing in widgets or controllers
- [ ] No cross-feature internal imports or unrequested layers
- [ ] Tests added or updated for new repository, controller, or value-object logic
