# FitStreak

Daily habit and step tracker for **Android**. Counts steps from the phone's
pedometer, logs water in one tap, tracks custom habits, and keeps you
consistent with reminders, streaks and badges.

Semester project — Mobile Application Development.
Abdullah Shah · Rehman Nasir.

Built **feature-first MVVM** with **Riverpod 3** and **go_router**, on
**Firebase** (Auth + Firestore + FCM) with a **Node/Express** backend for
aggregates, streaks and reports.

> **Status: Phase 2 of 9.** Sign-up, sign-in, Google sign-in, password reset,
> session restore, onboarding and the Profile tab are built, with the router
> enforcing who can see what. Today / Habits / Progress are still placeholders
> that name the phase replacing them.
>
> ⚠️ **Google sign-in needs one more console step**: a debug SHA-1
> fingerprint. Until it is added, the Google button is hidden and
> email/password sign-in is used. Email/password works now. See
> [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md).
>
> The Android package is spelled `com.shamaim.fitsreak` (no second "t") to
> match the Firebase registration. That is deliberate — do not "fix" it
> without re-registering the app.
>
> Full plan, the decisions behind it and the risk list:
> [docs/PHASES.md](docs/PHASES.md).

---

## 1. Setup

**Needs:** Flutter 3.29+ (developed on 3.47.5 / Dart 3.13.4), Android SDK,
JDK 17, an emulator or a phone.

```bash
flutter pub get
flutter run
```

You also need `android/app/google-services.json` from the Firebase console —
see [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md) for the checklist and for
how to verify it worked.

There is no setup script: the `android/` folder is hand-configured and tracked
in git. **Do not run `flutter create .`** — it overwrites the manifest and the
gradle config.

```bash
flutter analyze     # neither of these needs Firebase
flutter test
```

---

## 2. Structure

```
lib/
├── main.dart                       timezone + Firebase + preferences, then runApp
│
├── app/                            COMPOSITION: wires features together
│   ├── app.dart                    MaterialApp.router, theme, app-wide chrome
│   ├── router/app_router.dart      all routes + THE redirect rule
│   └── shell/home_shell.dart       bottom nav: Today | Habits | Progress | Profile
│
├── core/                           SHARED PLUMBING: knows nothing about features
│   ├── config/app_config.dart      backend URL, timeouts, goal defaults, tunables
│   ├── time/day_key.dart           THE day-boundary rule. Read this first.
│   ├── prefs/local_prefs.dart      device-local values only (theme, step baseline)
│   ├── validation/validators.dart  pure form validators
│   ├── error/
│   │   ├── app_exception.dart      sealed error types the UI understands
│   │   ├── result.dart             Result<T> = Success | Failure
│   │   └── request_guard.dart      guardRequest(): repositories never throw
│   ├── firebase/
│   │   ├── firebase_bootstrap.dart one-time startup; reports Google readiness
│   │   ├── firebase_providers.dart the SDK singletons, behind providers
│   │   ├── firestore_refs.dart     EVERY Firestore path, typed, in one file
│   │   └── firebase_error_mapper.dart  Firebase codes -> AppException
│   ├── network/                    Dio, used ONLY for the Express backend
│   │   ├── dio_provider.dart       the configured HTTP client
│   │   ├── firebase_token_interceptor.dart  attaches the ID token, retries once
│   │   ├── api_error_mapper.dart   DioException -> AppException
│   │   └── debug_log_interceptor.dart  one-line logs, debug only, no secrets
│   ├── connectivity/               online/offline stream
│   ├── design/                     tokens: palette, type, shape, motion, theme (docs/DESIGN.md)
│   ├── ui/                         shared widget library (cards, buttons, rings, lists)
│   └── widgets/                    LoadingView, ErrorView, OfflineBanner, ...
│
└── features/
    ├── auth/                       identity: sign in/up, Google, reset, session
    ├── profile/                    the users/{uid} document, onboarding, Profile tab
    ├── dashboard/                  Today rings + Progress charts  (placeholder)
    └── habits/                     habit CRUD + daily tick-off    (placeholder)
```

Features arriving later: `steps` (Phase 3), `water` (Phase 4),
`achievements` (Phase 7).

### Dependency direction (the most important rule)

```
app  ──>  features  ──>  core

a feature may use another feature ONLY through its barrel file
(profile imports features/auth/auth.dart, nothing deeper)

core never imports features. features never import app.
```

Today that means **`profile` depends on `auth`, and never the reverse.**

### Inside every feature

```
View (screen, widgets)      ref.watch(viewModel), calls viewModel.someAction()
   │
ViewModel (Notifier / AsyncNotifier)
   │                        holds UI state, no BuildContext, no Firestore
Repository                  Result<Model>. Maps DTO -> model. Never throws.
   │
API / data source           Firestore queries or Dio calls. No logic.
```

| File | Contains | Never contains |
|---|---|---|
| `*_screen.dart` | layout, `ref.watch`, `.when(...)` | queries, business rules |
| `widgets/*.dart` | small widgets taking plain params | `ref` (keeps them reusable) |
| `*_view_model.dart` | state + action methods | `BuildContext`, Firestore, DTOs |
| `*_repository.dart` | data source + mapping + `guardRequest` | widgets, UI state |
| `dto/*.dart` | `fromJson`, mirrors the wire format | app naming, logic |
| `models/*.dart` | clean immutable classes | JSON, `Timestamp` |

If you find yourself importing `cloud_firestore` in a ViewModel or `ref` in a
small widget, stop: something is in the wrong layer.

---

## 3. Four things worth reading before you write code

**`core/time/day_key.dart`** — every piece of data in this app is bucketed by
calendar day, and the day's `yyyy-MM-dd` string is also its Firestore document
ID. That is what makes writes idempotent. One rule: nothing else in the
codebase formats or parses a date.

**`app/router/app_router.dart`** — no screen ever asks "am I signed in?" or
"have I onboarded?". `redirectFor` is a pure function of
(session, profile, location) and it is the only place those rules live. It has
~30 test cases.

**Nobody tells the session anything.** `sessionProvider` is derived from
Firebase's `authStateChanges()`. A ViewModel signs in; the stream updates; the
router redirects. There is no session state to keep in sync, so there is no way
for it to drift.

**Offline is normal here, not an error.** The reference app this grew from was
network-only and blocked the UI when offline. FitStreak is the opposite — steps
come from a sensor and Firestore queues writes — so `OfflineBanner` informs the
user and never takes the UI away.

---

## 4. Tests

```bash
flutter test        # 121 tests, no Firebase required
```

| Test | Layer | What it protects |
|---|---|---|
| `test/core/time/day_key_test.dart` | pure logic | leap days, month/year rollover, DST-safe arithmetic |
| `test/core/validation/validators_test.dart` | pure logic | form rules, including comma decimals |
| `test/features/profile/user_profile_test.dart` | model | BMI, stride, water-goal suggestion and clamping |
| `test/features/profile/user_profile_dto_test.dart` | DTO | Firestore's int/double coercion, missing fields, round trip |
| `test/features/auth/auth_repository_test.dart` | repository | error mapping; that login errors do not leak account existence |
| `test/app/redirect_test.dart` | router | every who-can-see-what rule |
| `test/app/home_shell_test.dart` | widget | the real app boots through auth, onboarding and the shell |

Rule of thumb: pure functions get the heaviest coverage, because that is where
the real bugs live — day boundaries, step reconciliation, streak maths.
Repositories get unit tests with `mocktail`. Widget tests override
`sessionProvider` and `userProfileProvider` rather than mocking Firebase, which
is exactly why those are separate providers.

---

## 5. Security and privacy choices

| What | Where |
|---|---|
| Rules scope every read and write to the signed-in user | `firestore.rules` |
| Badges and streaks are server-written only, so they cannot be faked | `firestore.rules` + Phase 6 cron |
| Goal bounds enforced server-side too, not just in the form | `validGoals()` in `firestore.rules` |
| Login errors never reveal whether an email is registered | `firebase_error_mapper.dart` |
| Account deletion is denied to clients, so subcollections are not orphaned | `firestore.rules` |
| Logs never include headers, bodies or tokens; off in release | `debug_log_interceptor.dart` |
| UI never shows raw errors or Firebase codes | `ErrorView.messageOf` + `AppException` |
| Cleartext HTTP allowed in debug only, never release | `android/app/src/debug/AndroidManifest.xml` |
| No cloud backup — a restored step baseline would corrupt the count | `allowBackup="false"` |
| Admin service-account keys are gitignored | `.gitignore` |

Token storage and refresh are the Firebase SDK's job, which is why there is no
`token_storage.dart` here. Screenshots are deliberately **allowed** (no
`FLAG_SECURE`): sharing a streak is the point of the app.

For a release build:

```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

---

## Troubleshooting

- **`No matching client found for package name`** — the `applicationId` in
  `android/app/build.gradle.kts` no longer matches the app registered in
  Firebase. The expected spelling is `com.shamaim.fitsreak`, without the
  second "t". See [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md).
- **Google sign-in throws `ApiException: 10`, or the button is missing** — no
  SHA-1 fingerprint is registered. `cd android && ./gradlew signingReport`.
- **Stuck on onboarding after signing up** — the Firestore rules are rejecting
  the write. Test your uid in *Firestore → Rules → Playground*.
- **`This sign-in method is not enabled`** — switch the provider on under
  *Authentication → Sign-in method*.
- **Build fails inside `flutter_local_notifications`** — core library
  desugaring is missing from `android/app/build.gradle.kts`.
- **Backend unreachable from the emulator** — use `10.0.2.2`, not
  `localhost`. On a physical phone pass your LAN address:
  `flutter run --dart-define=API_BASE_URL=http://192.168.1.14:3000`.
- **Version solving failed** — `flutter pub upgrade --major-versions`, or
  `flutter upgrade`.
