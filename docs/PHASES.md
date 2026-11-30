# FitStreak — implementation phases

Nine phases. Each one ends with something that runs on a real phone and with
`flutter analyze` and `flutter test` clean. Nothing is "done" until it is
demonstrable on a device, not just compiling.

Ordering rule: **steps before water before habits.** Steps is the only
feature with genuinely unknown unknowns (sensor behaviour differs across
Android OEMs), so it gets hit early, while there is still time to react.

---

## Four decisions this plan is built on

These were settled before any code was written. Everything below assumes them.

**1. Firestore is the source of truth. Express is derived-data only.**
The app writes raw logs straight to Firestore — that buys the offline cache,
live updates and no server round-trip on a one-tap action. Express never
accepts writes from the app; it reads Firestore through the Admin SDK for
aggregates, and its cron jobs are the only writer for streaks and
achievements. This deletes the "keeping Firebase and the backend in sync"
problem from the proposal rather than solving it, and it means a user cannot
fake a badge.

The proposal's `POST /api/logs/water` and `POST /api/logs/steps` are still
implemented, as thin pass-throughs, so the documented API surface matches the
proposal. The app does not call them. They are demonstrated in Postman.

**2. Day boundaries are local-date strings, decided in exactly one place.**
`dailyLogs` document ID is `yyyy-MM-dd` in device-local time. Writes become
idempotent (no duplicate day docs), "yesterday" is a string decrement, and
the whole thing is unit-testable. `core/time/day_key.dart` owns this and
nothing else in the app formats or parses a date.

**3. No foreground service for step counting.**
Android's `TYPE_STEP_COUNTER` is a *hardware* counter that keeps counting
while the app is dead and resets only on reboot. So steps are not streamed in
the background — the cumulative value is read on resume and reconciled
against a stored baseline. A foreground service is optional polish, not a
requirement. This is the single biggest effort saving against the original
proposal, which assumed a background service was mandatory.

**4. Inexact alarms for every reminder.**
`AndroidScheduleMode.inexactAllowWhileIdle`. Exact alarms need
`USE_EXACT_ALARM`, which Google Play restricts to alarm and calendar apps and
which would put a release at risk. A water reminder being ten minutes late is
invisible to the user.

---

## Phase 1 — Foundation ✅ done

Converted the storefront reference app into FitStreak and kept the parts worth
keeping.

**Kept:** feature-first MVVM layering, `Result<T>` / sealed `AppException`,
`guardRequest`, the Dio client and error mapper, `LoadingView` / `ErrorView`,
the connectivity stream, the `StatefulShellRoute` tab shell.

**Deleted, with reasons:**

| Removed | Why |
|---|---|
| `features/products`, DummyJSON data layers | storefront's demo domain |
| `FLAG_SECURE` in `MainActivity` | sharing a streak screenshot is the point of the app |
| `inactivity_guard.dart` | signing a habit tracker out after 5 min idle is absurd |
| `connectivity_gate.dart` blocking overlay | replaced by a non-blocking `OfflineBanner` — the app must work in a basement |
| `token_storage.dart` | Firebase Auth owns token persistence |
| `certificate_pinning.dart` | pinning Firebase's rotating certificates would break the app |
| `auth_interceptor.dart` refresh machinery | the Firebase SDK refreshes tokens itself |
| `setup.sh`, `setup.ps1`, `tool/patch_android.dart` | `android/` is now hand-written and tracked in git; these would regenerate it and re-add `FLAG_SECURE` |

**Built:**
- `core/time/day_key.dart` + 28 tests — the day-boundary rule
- `core/prefs/local_prefs.dart` — device-local values only, with theme mode
- `core/theme/app_theme.dart` — light and dark, plus a `MetricColors` theme
  extension so steps / water / habits / streak have one colour each
- `core/widgets/offline_banner.dart`, `coming_soon_view.dart`
- Four-tab shell: Today, Habits, Progress, Profile
- Android: package renamed to `com.shamaim.fitsreak` (spelling matches the
  Firebase registration — see [FIREBASE_SETUP.md](FIREBASE_SETUP.md)),
  `ACTIVITY_RECOGNITION`
  and `RECEIVE_BOOT_COMPLETED` permissions, notification boot receivers,
  core-library desugaring, `minSdk 24`, cleartext HTTP in debug only

**Working now:** the app boots to a four-tab shell; the theme switcher on the
Profile tab persists across restarts. Everything else is a placeholder that
names the phase which will replace it.

**Still to verify:** the debug APK build has not been run yet.

---

## Phase 2 — Firebase and authentication ✅ code complete

**Blocked on console setup.** Two problems in the current
`google-services.json` must be fixed before the app can build or Google
sign-in can work. Both are console-side, not code. See
[FIREBASE_SETUP.md](FIREBASE_SETUP.md#-two-problems-in-the-current-google-servicesjson).

**Built:**

- `core/firebase/`: SDK providers, `firestore_refs.dart` (every path, typed,
  in one file), `firebase_error_mapper.dart`, `firebase_bootstrap.dart`
- `core/error/request_guard.dart` — moved here from `core/network/`, because
  it now guards Firestore and Google Sign-In as well as HTTP
- `core/network/firebase_token_interceptor.dart` — attaches the Firebase ID
  token to backend calls, force-refreshes once on a 401
- `core/validation/validators.dart` — pure form validators
- `features/auth`: email/password sign-in and sign-up, Google sign-in, password
  reset, splash; `AppUser`, `AuthApi`, `AuthRepository`, `sessionProvider`
- `features/profile`: `UserProfile`, `Gender`, DTO + mapper,
  `ProfileRepository`, `userProfileProvider`, a real Profile tab, and one
  form (`ProfileFormScreen`) serving both onboarding and later editing
- `app/router/app_router.dart` — the redirect rule as a pure function
- `firestore.rules`

**Three decisions worth knowing before Phase 3:**

1. **There is no `SessionController`.** `sessionProvider` is a plain
   `StreamProvider` derived from `authStateChanges()`. Firebase persists the
   session and refreshes tokens itself, so "restore session on launch" is just
   the stream's first value and there is no app state that can drift out of
   sync with it. A ViewModel never tells the session that a sign-in
   succeeded — it signs in, the stream updates, the router redirects.

2. **Auth identity and profile data are separate models.** `AppUser` comes
   from Firebase Auth; `UserProfile` is the Firestore document. They change
   for different reasons and are written by different parties. `profile`
   depends on `auth`; never the reverse.

3. **Login errors never reveal whether an email is registered.**
   `wrong-password`, `user-not-found` and `invalid-credential` all produce the
   identical message. There is a test asserting the messages are equal, so
   this cannot regress by accident.

**Done when:** sign up, fill in onboarding, restart the app, still signed in
and straight to Today. Sign out returns to login from anywhere. Verification
checklist in [FIREBASE_SETUP.md](FIREBASE_SETUP.md#verifying-it-worked).

**Still to verify:** no Android build has been run yet, so the gradle and
manifest wiring (google-services plugin, desugaring, package rename) is
written but not compile-tested.

**Package gotchas confirmed against the installed sources, not from memory:**

- `google_sign_in` 7.x has **no `signIn()`**. It is
  `GoogleSignIn.instance.initialize()` once, then `authenticate()`, which
  throws `GoogleSignInException(code: canceled)` when the user backs out.
  `account.authentication.idToken` is the only token it returns.
- `FlutterTimezone.getLocalTimezone()` returns a `TimezoneInfo`, not a
  `String` — use `.identifier`.
- `flutter_local_notifications` 22.x forces `minSdk 24` and requires core
  library desugaring.
- Riverpod 3 is **not** auto-dispose by default. Screen ViewModels pass
  `isAutoDispose: true`; app-wide providers leave it off.
- `DocumentSnapshot` is sealed and cannot be mocked, which is why
  `UserProfileDto.fromJson` takes a plain map and an ID rather than a snapshot.

## Phase 3 — Step counter ✅ done

- `core/sensors/pedometer_service.dart` — raw cumulative stream only
- Reconciliation against a persisted baseline, handling the midnight rollover
  and the reboot reset (see §Step algorithm below)
- `ACTIVITY_RECOGNITION` runtime permission flow, including the permanent-deny
  path to system settings
- `SensorUnavailableException` → manual entry fallback
- Debounced Firestore writes: whichever of 1 minute / 50 steps comes first
- Distance and calories as one pure, tested function
- Today's step ring

**Done when:** walk, the number rises. Force-stop the app, walk, reopen — the
steps taken while it was dead are still counted. Reboot mid-day and the day's
total does not reset.

## Phase 4 — Water tracker ✅ done

**Built:**

- `features/water/data/water_repository.dart` — one batch per action: the
  entry document and the day document's `FieldValue.increment('waterMl', …)`
  land together or not at all, so the running total can never drift from
  the sum of its entries
- `features/water/application/water_providers.dart` — `waterTotalMlProvider`
  and `waterEntriesProvider` stream straight from Firestore (no app-side
  cache to go stale); `WaterActionController` tracks only the in-flight
  state of a log/undo tap, mirroring `ProfileFormState`
- `features/water/presentation/water_section.dart` — one-tap cups
  (250 / 500 / 750 ml from `AppConfig.waterCupSizesMl`) plus a validated
  custom amount, today's entry history, and an undo action per entry
- `Validators.waterAmountMl` — bounds a single cup, not a whole day's goal,
  which is why it is a separate validator from `Validators.goal`
- Goal itself was already editable from Phase 2's profile form
  (`waterGoalMl`, suggested from body weight); this phase only consumes it

**Done when:** it works with Wi-Fi off and syncs when the connection
returns. Two quick taps offline both land.

## Phase 5 — Habits and reminders ⏳ code complete, not yet run on a device

**Built:**

- `features/habits/models/habit.dart` — title, target, unit, icon key,
  colour, optional reminder time. Only `frequency: 'daily'` is written; the
  field is a plain string precisely so a weekly/custom cadence can be added
  later without a migration
- `features/habits/data/habit_repository.dart` — CRUD under
  `users/{uid}/habits`, plus `setProgress`, which writes
  `habitProgress.$habitId` as a **dotted field path**, not a nested map —
  `SetOptions(merge: true)` on a nested map still replaces the whole map,
  which would clobber every other habit ticked today
- Delete is a soft archive (`isActive: false`), not a hard delete: a
  habit's past ticks stay meaningful in old `dailyLogs` documents that a
  hard delete would otherwise orphan
- `core/notifications/notification_service.dart` — one Android channel,
  the API 33+ permission requested lazily (on first reminder enabled, not
  at launch), `AndroidScheduleMode.inexactAllowWhileIdle` throughout,
  stable notification IDs (water reminders and habit reminders partitioned
  into disjoint ID ranges so they can't collide)
- Water has no "every N minutes" primitive in the plugin, so
  `NotificationService.waterSlots` (pure, unit-tested) expands an interval
  and a start/end hour into one `zonedSchedule` per slot, each repeating
  daily via `matchDateTimeComponents: DateTimeComponents.time`
- Reschedule on boot/app update needed no new code: the plugin's own
  Android receivers, already declared in `AndroidManifest.xml` back in
  Phase 1, persist and restore every scheduled notification — Dart only
  has to schedule once
- `features/profile/models/reminder_settings.dart` — the water window,
  stored on the profile document; per-habit reminder times live on each
  habit instead, since they are naturally one-per-habit
- Today tab: `TodayHabitsSection` ticks habits up/down against their
  target. Creating, editing and archiving stay on the Habits tab
  (`HabitsScreen`, `HabitFormScreen`) — the same split Phase 4 uses between
  `WaterSection` (log only) and the profile form (the goal)

**Done when:** a reminder fires with the app force-stopped, and still fires
after a reboot.

**Still to verify:** no device run yet — specifically a scheduled
notification firing, and firing again after a reboot, neither of which a
unit test can prove.

## Phase 6 — Express backend

- `fitstreak-api/`: Express, `firebase-admin`, `verifyIdToken` middleware
- `GET /api/stats/daily`, `/api/stats/weekly`, `/api/streaks`,
  `/api/leaderboard`, `/api/report/export`
- `streakService` as pure functions over a day array — heavily unit-tested
- `node-cron`: nightly streak rollup, Sunday weekly report
- Security rules deny all client writes to `achievements` and `streaks`

**Decide in this phase, not in week 14:** free hosting tiers sleep, and a
sleeping process means `node-cron` never fires. Either move the schedule to an
external pinger hitting an HTTP endpoint, or host somewhere that stays awake.

**Done when:** a Postman collection runs green against the deployed URL with a
real ID token.

## Phase 7 — Dashboard, charts and achievements

- Today: progress rings for steps, water and habits
- Weekly and monthly bar and line charts (`fl_chart`)
- Achievements screen reading server-written badges and streaks

**Note:** `fl_chart` is on 1.x, whose API differs from the 0.6x versions most
tutorials use.

## Phase 8 — Extras, in priority order

Dark mode (already done in Phase 1) → BMI calculator → sleep tracker → mood
journal → CSV export → PDF export → FCM weekly push → friends and leaderboard
→ home screen widget → Urdu localisation.

Stop when the week ends. Everything before this phase is already shippable.

## Phase 9 — Hardening and submission

- Test on at least two physical devices, one of them a Xiaomi / Oppo / Vivo if
  possible — those OEMs kill alarms aggressively
- Empty, error and offline states on every screen
- `flutter build apk --release --obfuscate --split-debug-info=build/symbols`
- Report, slides, Postman collection, demo video

---

## Step algorithm (Phase 3 reference)

`TYPE_STEP_COUNTER` reports steps since last boot. Persist four values and run
this on every reading:

```
anchor      = sensor value at the start of today
accumulated = steps already banked today, before a reboot
lastRaw     = previous sensor reading (used to detect a reboot)
dayKey      = which day the above belong to

onReading(raw):
  if dayKey != today:
      commit(dayKey, accumulated + (lastRaw - anchor))
      dayKey = today; accumulated = 0; anchor = raw
  if raw < lastRaw:                      # counter restarted at 0
      accumulated += lastRaw - anchor
      anchor = 0
  lastRaw = raw
  todaySteps = accumulated + (raw - anchor)
```

Reconcile on `AppLifecycleState.resumed`, not only on the stream.

Distance and calories:
- stride (cm) ≈ `height × 0.415`, falling back to 75 cm
- `kcal ≈ 0.57 × weightKg × km` — an approximation; published values run
  0.53–0.57 and the report should say so

---

## Firestore schema

Subcollections under the user, not the five flat collections in the original
proposal: security rules become three lines instead of twenty, and queries get
cheaper.

```
users/{uid}                                  ← implemented in Phase 2
  name, email, photoUrl, age, weightKg, heightCm, gender,
  stepGoal, waterGoalMl, timezone,
  onboardingComplete, createdAt, updatedAt
  reminderSettings { ... }                   ← added in Phase 5

users/{uid}/habits/{habitId}
  title, iconKey, colorValue, targetValue, unit,
  frequency, reminderTime, isActive, createdAt, archivedAt

users/{uid}/dailyLogs/{yyyy-MM-dd}          ← document ID is the day
  date, steps, distanceM, calories, waterMl,
  habitProgress { habitId: value }, updatedAt

users/{uid}/dailyLogs/{yyyy-MM-dd}/waterEntries/{entryId}
  amountMl, loggedAt                        ← makes undo and history possible

users/{uid}/achievements/{badgeId}          ← SERVER WRITES ONLY
users/{uid}/streaks/current                 ← SERVER WRITES ONLY
friends/{uid}_{friendUid}                   ← extra feature, stays top-level
```

Field naming notes, settled in Phase 2:

- Units are in the field name (`weightKg`, `heightCm`, `distanceM`,
  `waterMl`). A field called `weight` invites one half of the app to write
  pounds.
- `strideCm` is **not** stored. It is a pure function of height
  (`UserProfile.strideCm`), and storing it would create two fields that
  disagree after an edit.
- `uid` is not stored inside `users/{uid}` — it is the document ID, and two
  copies can drift apart.
- Every read of a number goes through `as num?` then `.toInt()` /
  `.toDouble()`. Firestore stores a whole number as an integer even when the
  app wrote a double, so `as double?` throws a `TypeError` that only
  reproduces for users whose weight happens to be a round number. There is a
  regression test for exactly this.
- Writes always use `SetOptions(merge: true)`, because later phases add
  fields this model knows nothing about and a replacing write would silently
  delete them.

---

## Risks, ranked by what will actually bite

1. **Firestore free-tier write quota.** Naive per-step writes blow 20k
   writes/day. The Phase 3 debounce is not optional.
2. **OEM battery killers.** Xiaomi, Oppo and Vivo kill scheduled alarms.
   Mitigated by reading steps from the hardware counter on resume rather than
   depending on a background process, plus a one-time hint to allow background
   activity.
3. **`google_sign_in` v7 migration** and the missing debug SHA-1.
4. **Timezone changes while travelling** can shorten or lengthen a day. The
   user's zone is stored on their document so the server agrees with the
   phone; the edge case is accepted and documented.
5. **Scope.** Seven core modules in 15 weeks for two people works *only* if
   Phase 8 stays optional. Do not start the leaderboard during Phase 5.
