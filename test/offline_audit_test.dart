import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pubspec.yaml direct dependencies exclude firebase_*, http, and dio', () {
    final content = File('pubspec.yaml').readAsStringSync();
    final lines = content.split('\n');
    bool inDeps = false;
    final directDeps = <String>[];

    for (final line in lines) {
      if (line.startsWith('dependencies:')) {
        inDeps = true;
        continue;
      }
      if (line.startsWith('dev_dependencies:') || line.startsWith('flutter:')) {
        inDeps = false;
        continue;
      }
      if (inDeps) {
        final match = RegExp(r'^  ([a-zA-Z0-9_]+):').firstMatch(line);
        if (match != null) directDeps.add(match.group(1)!);
      }
    }

    for (final dep in directDeps) {
      expect(dep.startsWith('firebase_'), isFalse,
          reason: 'Direct Firebase dependency forbidden in Phase 1: $dep');
      expect(dep, isNot('cloud_firestore'));
      expect(dep, isNot('http'));
      expect(dep, isNot('dio'));
    }
  });

  test('main AndroidManifest.xml has no INTERNET permission and applies hardening', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(
      manifest.contains('android.permission.INTERNET'),
      isFalse,
      reason: 'Production AndroidManifest must NOT declare INTERNET permission.',
    );
    expect(manifest.contains('android:allowBackup="false"'), isTrue);
    expect(manifest.contains('android:usesCleartextTraffic="false"'), isTrue);
    expect(
      manifest.contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      isTrue,
    );
    expect(
      manifest.contains('android:fullBackupContent="@xml/backup_rules"'),
      isTrue,
    );
    expect(
      manifest.contains('ScheduledNotificationBootReceiver'),
      isTrue,
    );
    expect(
      File('android/app/src/main/res/xml/data_extraction_rules.xml').existsSync(),
      isTrue,
    );
    expect(
      File('android/app/src/main/res/xml/backup_rules.xml').existsSync(),
      isTrue,
    );
    expect(
      File('assets/fonts/OFL-LiberationSans-LICENSE.txt').existsSync(),
      isTrue,
    );
  });
}
