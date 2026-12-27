import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'app/app.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/notifications/notification_service.dart';
import 'core/prefs/local_prefs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Barlow ships inside the APK (assets/google_fonts), so the first frame
  // is already in the right typeface, offline included. Runtime fetching is
  // switched off so a release build never reaches out to a font CDN.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const <String>['google_fonts'], license);
  });

  // All four have to finish before the first frame:
  //   - the timezone database, because reminders are scheduled in local time
  //     and because the user's zone is stored on their profile
  //   - Firebase, because the router's first decision needs the auth state
  //   - preferences, because the theme is read synchronously while building
  //   - the notification plugin, so its Android channel exists before a
  //     reminder is ever scheduled
  await _initialiseTimeZones();
  final bootstrap = await bootstrapFirebase();
  final prefs = await SharedPreferences.getInstance();
  await NotificationService(FlutterLocalNotificationsPlugin()).init();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseBootstrapProvider.overrideWithValue(bootstrap),
      ],
      // Riverpod 3 retries failed providers in the background by default. We
      // want visible "Try again" buttons instead of silent retries, so the
      // user always knows whether what they are looking at is current.
      retry: (retryCount, error) => null,
      child: const FitStreakApp(),
    ),
  );
}

/// `flutter_local_notifications` schedules in a named IANA zone rather than a
/// raw UTC offset, so a reminder set for 8am stays at 8am across a
/// daylight-saving change. That needs the tz database loaded and the local
/// zone set once, here. `tz.local` is read later when storing the user's
/// timezone on their profile.
Future<void> _initialiseTimeZones() async {
  tz_data.initializeTimeZones();
  final local = await FlutterTimezone.getLocalTimezone();
  tz.setLocalLocation(tz.getLocation(local.identifier));
}
