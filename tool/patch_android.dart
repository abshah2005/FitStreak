// Applies the Android-side security settings after `flutter create`.
//
//   dart run tool/patch_android.dart
//
// Safe to run more than once. It only touches files `flutter create`
// generated, and skips anything already patched.
//
// What it does:
//   1. INTERNET permission in the main manifest (debug builds get it for free,
//      release builds do NOT, which is a classic "works in debug" bug).
//   2. android:allowBackup="false" so encrypted tokens are never copied into
//      cloud backups.
//   3. FLAG_SECURE in MainActivity: blocks screenshots, screen recording and
//      the preview thumbnail in the recent-apps switcher.
//   4. minSdk >= 23, required by flutter_secure_storage on Android.

import 'dart:io';

void main() {
  final android = Directory('android');
  if (!android.existsSync()) {
    stderr.writeln('No android/ folder. Run `flutter create . --platforms=android` first.');
    exit(1);
  }

  _patchManifest(File('android/app/src/main/AndroidManifest.xml'));
  _patchMainActivity(Directory('android/app/src/main'));
  _patchMinSdk();

  stdout.writeln('Android patches applied.');
}

void _patchManifest(File manifest) {
  if (!manifest.existsSync()) {
    stderr.writeln('  ! AndroidManifest.xml not found, skipped');
    return;
  }
  var xml = manifest.readAsStringSync();
  final original = xml;

  if (!xml.contains('android.permission.INTERNET')) {
    xml = xml.replaceFirst(
      '<application',
      '<uses-permission android:name="android.permission.INTERNET"/>\n    <application',
    );
  }
  if (!xml.contains('android:allowBackup')) {
    xml = xml.replaceFirst('<application', '<application\n        android:allowBackup="false"');
  }

  if (xml != original) {
    manifest.writeAsStringSync(xml);
    stdout.writeln('  + AndroidManifest.xml: INTERNET permission, allowBackup=false');
  } else {
    stdout.writeln('  = AndroidManifest.xml already patched');
  }
}

void _patchMainActivity(Directory mainDir) {
  final candidates = mainDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('MainActivity.kt'))
      .toList();

  if (candidates.isEmpty) {
    stderr.writeln('  ! MainActivity.kt not found (Java project?), FLAG_SECURE skipped');
    return;
  }

  final file = candidates.first;
  final source = file.readAsStringSync();
  if (source.contains('FLAG_SECURE')) {
    stdout.writeln('  = MainActivity.kt already has FLAG_SECURE');
    return;
  }

  final packageLine = RegExp(r'^package\s+[\w.]+', multiLine: true).firstMatch(source)?.group(0);
  if (packageLine == null) {
    stderr.writeln('  ! Could not read the package name in ${file.path}, skipped');
    return;
  }

  file.writeAsStringSync('''
$packageLine

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Sensitive app: no screenshots, no screen recording, and a blank
        // preview in the recent-apps switcher.
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE
        )
    }
}
''');
  stdout.writeln('  + MainActivity.kt: FLAG_SECURE');
}

void _patchMinSdk() {
  final kts = File('android/app/build.gradle.kts');
  final groovy = File('android/app/build.gradle');

  if (kts.existsSync()) {
    final source = kts.readAsStringSync();
    if (source.contains('maxOf(flutter.minSdkVersion, 23)')) return;
    final patched = source.replaceFirst(
      RegExp(r'minSdk\s*=\s*flutter\.minSdkVersion'),
      'minSdk = maxOf(flutter.minSdkVersion, 23)',
    );
    if (patched != source) {
      kts.writeAsStringSync(patched);
      stdout.writeln('  + build.gradle.kts: minSdk >= 23');
    }
  } else if (groovy.existsSync()) {
    final source = groovy.readAsStringSync();
    if (source.contains('Math.max(flutter.minSdkVersion, 23)')) return;
    final patched = source.replaceFirstMapped(
      RegExp(r'(minSdk(?:Version)?)(\s*=?\s*)flutter\.minSdkVersion'),
      (m) => '${m[1]}${m[2]}Math.max(flutter.minSdkVersion, 23)',
    );
    if (patched != source) {
      groovy.writeAsStringSync(patched);
      stdout.writeln('  + build.gradle: minSdk >= 23');
    }
  }
}
