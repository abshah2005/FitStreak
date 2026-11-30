# Firebase setup

What the app needs from the Firebase console, and how to check it is right.

---

## The package name is spelled `fitsreak`, on purpose

```
com.shamaim.fitsreak      ← no second "t"
```

The Android app registered in Firebase was created with that spelling, and the
google-services Gradle plugin matches on package name. Rather than
re-registering the app, the project's `applicationId` and `namespace` were
changed to match it (decided 2026-10-24).

**Do not "correct" it.** Changing either side alone fails the build with:

```
No matching client found for package name '...'
```

If you ever do want the correct spelling, all four of these change together:

1. `applicationId` and `namespace` in `android/app/build.gradle.kts`
2. the `package` line and directory of
   `android/app/src/main/kotlin/com/shamaim/fitsreak/MainActivity.kt`
3. a newly registered Android app in the Firebase console
4. a freshly downloaded `google-services.json`

Worth knowing: `applicationId` becomes the app's permanent identity on the
Play Store and cannot be changed after the first release. The user-facing
name is separate and is still **FitStreak** (`android:label` in the manifest),
as is the Dart package (`fitstreak`); only the Android identifier carries the
shortened spelling.

The project also still holds a leftover `com.example.my_first_app` client from
an earlier tutorial. It is unused and harmless.

---

## ⚠️ Still outstanding: no SHA-1 fingerprint, so Google sign-in cannot work

Both registered apps have `"oauth_client": []` and no `certificate_hash`.
Registering a SHA-1 is what makes Firebase create the OAuth clients, including
the **web client (type 3)** whose ID Android needs in order to receive an ID
token it can hand to Firebase.

Without it, Google sign-in fails with `ApiException: 10`.

**Fix:**

```bash
cd android && ./gradlew signingReport
```

Copy the `SHA1` value from the `debug` variant, add it to the Android app in
*Project settings → Your apps → Add fingerprint*, then download
`google-services.json` again. Add the release keystore's SHA-1 too when you
build a signed APK in Phase 9 — the debug one does not cover it.

**The app degrades gracefully in the meantime.** `bootstrapFirebase()` catches
the initialisation failure, `FirebaseBootstrap.googleSignInReady` comes back
false, and the login and registration screens hide the Google button rather
than offering one that is guaranteed to fail. Email and password sign-in works
regardless. There is a test for this
(`hides Google when it did not initialise`).

---

## Full checklist

1. **Create the project** (or reuse one). This project is
   `my-first-app-ff04c`, project number `533091059602`.

2. **Register the Android app** with package name exactly
   `com.shamaim.fitsreak` — already done, and the app now matches it. See the
   note above before changing this.

3. **Add the debug SHA-1** as above. ← this is the outstanding step.

4. **Download `google-services.json`** into `android/app/`.
   It is client configuration, not a secret, so it is committed to git — that
   way both of you can build. A Firebase *Admin* service-account key is a
   private key and is gitignored; never commit one of those.

5. **Enable sign-in providers** under *Authentication → Sign-in method*:
   - Email/Password
   - Google

   A provider that is switched off produces
   `operation-not-allowed`, which the app reports as "This sign-in method is
   not enabled".

6. **Create the Firestore database** in Native mode. Pick a region close to
   your users and remember that **the region cannot be changed later**.

7. **Deploy the security rules.** The repo's `firestore.rules` is the source
   of truth, not whatever is pasted in the console:

   ```bash
   npm install -g firebase-tools
   firebase login
   firebase deploy --only firestore:rules
   ```

   Starting from the console's default "test mode" rules leaves the database
   world-readable for 30 days and then closed entirely. Deploy the real rules
   instead.

---

## Verifying it worked

```bash
flutter analyze && flutter test       # neither needs Firebase
flutter build apk --debug             # this is what catches a package mismatch
flutter run
```

Then, on the device:

| Check | Expected |
|---|---|
| App launches past the splash screen | reaches the login screen |
| Create an account with email | lands on "A few details" (onboarding) |
| Fill in the form, tap "Start tracking" | lands on the Today tab |
| Firestore console | a `users/{uid}` document with `onboardingComplete: true` |
| Kill and reopen the app | still signed in, straight to Today |
| Profile tab → Sign out | returns to login |
| Google button visible? | only if step 3 was done |

If sign-up succeeds but the app stays on onboarding, the rules are rejecting
the write — check *Firestore → Rules → Playground* with your uid.

---

## What the app does and does not store

| Where | What |
|---|---|
| Firebase Auth | identity: uid, email, display name, photo URL |
| `users/{uid}` in Firestore | body stats, daily goals, timezone, onboarding flag |
| `shared_preferences` on the device | theme choice only (plus the pedometer baseline from Phase 3) |

Nothing sensitive is kept on the device. The Firebase SDK owns token storage
and refresh, which is why there is no `token_storage.dart` in this project —
see [PHASES.md](PHASES.md#phase-1--foundation--done) for what was removed from
the reference app it grew out of.
