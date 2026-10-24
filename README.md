# Storefront

A small Flutter (Android) app built the way mid-to-large production apps are built:
**feature-first MVVM** with **Riverpod 3**, **Dio** and **go_router**. Network-only,
nothing sensitive stored on the device except encrypted tokens.

It talks to [DummyJSON](https://dummyjson.com), a free API with real login,
JWT access tokens and refresh tokens, so the auth flow is the real thing.

| Feature | What it teaches |
|---|---|
| **Auth** (splash, login, session restore, auto refresh, sign out) | App-wide state vs screen state, interceptors, token refresh, router guards |
| **Products** (list, search, category filter, infinite scroll, detail) | AsyncNotifier, pagination, reactive filters, `.family` providers |
| **Profile** (current user, sign out) | Feature boundaries, one model per feature, forwarding actions |

---

## 1. Setup

**Needs:** Flutter 3.29 or newer (Dart 3.7+), Android SDK, an emulator or a phone.

```bash
# unzip, then from inside the storefront/ folder:
bash setup.sh                                          # macOS / Linux / Git Bash
powershell -ExecutionPolicy Bypass -File .\setup.ps1   # Windows
```

The script:
1. runs `flutter create .` to generate the `android/` folder (your `lib/` and `test/` are untouched)
2. `flutter pub get`
3. `dart run tool/patch_android.dart` (INTERNET permission, `FLAG_SECURE`, no cloud backup, minSdk 23)
4. `flutter analyze` and `flutter test`

Then:

```bash
flutter run
```

**Demo login:** `emilys` / `emilyspass` (there's also a "Use demo account" button in debug builds).

---

## 2. The structure

```
lib/
├── main.dart                       ProviderScope + runApp. Nothing else.
│
├── app/                            COMPOSITION: wires features together
│   ├── app.dart                    MaterialApp.router, theme, app-wide guards
│   ├── router/app_router.dart      all routes + the auth redirect rule
│   ├── shell/home_shell.dart       bottom navigation (Products | Profile)
│   └── widgets/inactivity_guard.dart   auto sign-out after 5 min idle
│
├── core/                           SHARED PLUMBING: knows nothing about features
│   ├── config/app_config.dart      base URL, timeouts, page size, pinning
│   ├── error/
│   │   ├── app_exception.dart      sealed error types the UI understands
│   │   └── result.dart             Result<T> = Success | Failure
│   ├── network/
│   │   ├── dio_provider.dart       THE configured HTTP client
│   │   ├── auth_interceptor.dart   attach token, refresh on 401, retry
│   │   ├── api_error_mapper.dart   DioException -> AppException
│   │   ├── request_guard.dart      guardRequest(): repositories never throw
│   │   ├── certificate_pinning.dart
│   │   └── debug_log_interceptor.dart  one-line logs, debug only, no secrets
│   ├── storage/token_storage.dart  Keystore-backed secure storage
│   ├── auth/auth_event_bus.dart    "session expired" signal (breaks a dependency cycle)
│   ├── connectivity/               online/offline stream + blocking overlay
│   ├── theme/app_theme.dart
│   └── widgets/                    LoadingView, ErrorView, AppNetworkImage
│
└── features/
    ├── auth/
    │   ├── auth.dart               PUBLIC API (other features import only this)
    │   ├── auth_routes.dart
    │   ├── data/
    │   │   ├── auth_api.dart           raw HTTP, returns DTOs
    │   │   ├── dto/                    JSON shapes, exactly as the server sends
    │   │   ├── mappers/                DTO -> model
    │   │   └── auth_repository.dart    API + token storage -> Result<User>
    │   ├── models/user.dart            clean app model
    │   ├── application/                APP-WIDE state (lives as long as the app)
    │   │   ├── session_state.dart      Authenticated | Unauthenticated
    │   │   └── session_controller.dart
    │   └── presentation/               SCREEN state (lives as long as the screen)
    │       ├── login/  login_screen.dart, login_view_model.dart, login_state.dart
    │       └── splash/ splash_screen.dart
    │
    ├── products/
    │   ├── products.dart  products_routes.dart
    │   ├── data/      products_api.dart, products_repository.dart, dto/, mappers/
    │   ├── models/    product.dart, product_category.dart, products_page.dart
    │   └── presentation/
    │       ├── list/       screen, view model, feed state, filter, widgets/
    │       ├── detail/     screen, view model, widgets/
    │       └── widgets/    shared by list + detail (price, rating)
    │
    └── profile/
        ├── profile.dart  profile_routes.dart
        ├── data/      profile_api.dart, profile_repository.dart, dto/, mappers/
        ├── models/    user_profile.dart
        └── presentation/  profile_screen.dart, profile_view_model.dart, widgets/
```

### Dependency direction (the most important rule)

```
app  ──>  features  ──>  core
             │
             └── a feature may use another feature ONLY through its barrel file
                 (profile imports features/auth/auth.dart, nothing deeper)

core never imports features. features never import app.
```

### Inside every feature

```
View (screen, widgets)          ref.watch(viewModel), calls viewModel.someAction()
   │
ViewModel (Notifier / AsyncNotifier / FutureProvider)
   │                            holds UI state, no BuildContext, no Dio
Repository                      Result<Model>. Maps DTO -> model. Never throws.
   │
API (data source)               Dio calls. Returns DTOs. No logic.
   │
core/network (Dio + interceptors)
```

| File | Contains | Never contains |
|---|---|---|
| `*_screen.dart` | layout, `ref.watch`, `.when(loading/error/data)` | HTTP calls, business rules |
| `widgets/*.dart` | small widgets taking plain params | `ref` (keeps them reusable) |
| `*_view_model.dart` | state + action methods | `BuildContext`, Dio, DTOs |
| `*_repository.dart` | API + mapping + `guardRequest` | widgets, UI state |
| `*_api.dart` | endpoints | logic of any kind |
| `dto/*.dart` | `fromJson`, mirrors the server | app naming, logic |
| `models/*.dart` | clean immutable classes | JSON |

---

## 3. Follow one request end to end

Open these files in order while the app runs:

1. **`products_list_screen.dart`** user types in search
2. **`product_search_field.dart`** 400ms debounce, then `productsFilterProvider.notifier.search(text)`
3. **`products_filter.dart`** filter state changes
4. **`products_list_view_model.dart`** `build()` `ref.watch`es the filter, so Riverpod re-runs it automatically
5. **`products_repository.dart`** `getProducts()` wrapped in `guardRequest`
6. **`products_api.dart`** `GET /auth/products/search?q=...`
7. **`auth_interceptor.dart`** adds `Authorization: Bearer ...`
8. Response comes back up: DTO, mapper, model, `Success`, `AsyncData`, screen rebuilds

Nobody called "reload". Changing the filter is enough. That's the reactive part.

### Watch the token refresh happen

`AppConfig.accessTokenLifetimeMinutes` is set to **1** on purpose.
Sign in, wait a minute, then pull to refresh the list. In the debug console:

```
[http] -> GET /auth/products
[http] x  401 /auth/products
[auth] access token rejected, refreshing...
[http] -> POST /auth/refresh
[http] <- 200 /auth/refresh
[auth] token refreshed, retrying request
[http] <- 200 /auth/products
```

The screen never knew. Set it back to 60 once you've seen it.

---

## 4. Security choices (and where they live)

| What | Where |
|---|---|
| Tokens encrypted in Android Keystore, never SharedPreferences | `core/storage/token_storage.dart` |
| Refresh token flow, concurrent 401s handled once | `core/network/auth_interceptor.dart` |
| Session expires -> signed out from anywhere | `core/auth/auth_event_bus.dart` + `session_controller.dart` |
| Router blocks every page unless signed in | `app/router/app_router.dart` (`_redirect`) |
| Auto sign-out after inactivity | `app/widgets/inactivity_guard.dart` |
| No screenshots / screen recording / recents preview | `FLAG_SECURE`, added by `tool/patch_android.dart` |
| No cloud backup of app data | `allowBackup="false"`, same script |
| Logs never include headers, bodies or tokens; off in release | `core/network/debug_log_interceptor.dart` |
| UI never shows raw errors | `ErrorView.messageOf` + `AppException` |
| Only parse the fields you use (the API sends fake bank cards, SSN...) | `features/profile/data/dto/profile_dto.dart` |
| Certificate pinning (off by default, instructions inside) | `core/network/certificate_pinning.dart` + `AppConfig` |
| Offline = blocked, no stale data | `core/connectivity/connectivity_gate.dart` |

For a release build:

```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

---

## 5. Tests

```bash
flutter test
```

| Test | Layer | Technique |
|---|---|---|
| `test/features/products/products_repository_test.dart` | Repository | mock the API with mocktail, assert mapping + error conversion |
| `test/features/auth/login_view_model_test.dart` | ViewModel | `ProviderContainer` + `overrideWithValue(mockRepository)` |
| `test/app/redirect_test.dart` | Router rules | pure function, plain asserts |
| `test/widget_test.dart` | Shared widget | `testWidgets` |

Rule of thumb: repositories and ViewModels get unit tests (fast, many).
Widgets get a few. Full flows go to integration tests (e.g. `patrol`).

---

## 6. Practice: add a feature yourself

The best way to lock this in. Build a **Cart** feature using only what's here:

1. `features/cart/data/cart_api.dart` with `POST /auth/carts/add` (DummyJSON supports it)
2. DTO + mapper + `CartRepository` returning `Result<Cart>`
3. `CartViewModel extends Notifier<CartState>` with `add(product)`, `remove(id)`
4. Turn `productDetailProvider` into an `AsyncNotifier` with an `addToCart()` action
   (the comment in `product_detail_view_model.dart` shows the exact shape)
5. Third tab in `home_shell.dart` + a branch in `app_router.dart`
6. A repository test and a ViewModel test

If you find yourself importing `dio` in a ViewModel or `ref` in a small widget, stop: something is in the wrong layer.

---

## 7. Where this goes next in a bigger team

- **Code generation.** Swap hand-written providers for `@riverpod` (riverpod_generator), models for `freezed`, DTOs for `json_serializable`, APIs for `retrofit`. The layers stay identical, there's just less typing. It's hand-written here so every line is visible.
- **Flavors** (dev / staging / prod) feeding `AppConfig` via `--dart-define`.
- **Packages per feature** with `melos` once you have many teams.
- **Root/tamper detection** (`freerasp`) and crash reporting (Sentry / Crashlytics) with PII scrubbing.

---

## Troubleshooting

- **Version solving failed**: run `flutter pub upgrade --major-versions`, or update Flutter (`flutter upgrade`).
- **Works in debug, no network in release**: the INTERNET permission is missing; rerun `dart run tool/patch_android.dart`.
- **Can't take screenshots of the app**: that's `FLAG_SECURE` doing its job. Comment it out in `MainActivity.kt` while you're making docs.
- **Stuck on the splash screen with an error**: the stored session couldn't be verified (usually no internet). Tap "Try again".
