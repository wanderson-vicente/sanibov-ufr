import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/file_safety_utils.dart';
import 'data/db/app_database.dart';
import 'data/db/key_provider.dart';
import 'data/repositories/sanibov_repository.dart';
import 'services/calendar_import_service.dart';
import 'services/local_notification_service.dart';
import 'services/local_preferences_store.dart';
import 'ui/state/app_state.dart';
import 'ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final AppDatabase appDb;
  try {
    appDb = await AppDatabase.openEncrypted();
  } on SecureKeyStorageException catch (e) {
    runApp(_SecureStorageErrorApp(message: e.message));
    return;
  }

  final repository = SaniBovRepository(appDb);
  final notificationService = FlutterLocalNotificationService();
  final calendarService = CalendarImportService(
    repository: repository,
    notificationService: notificationService,
  );
  final preferencesStore = FilePreferencesStore();

  final appState = AppState(
    repository: repository,
    notificationService: notificationService,
    calendarService: calendarService,
    preferencesStore: preferencesStore,
    onCleanupTempFiles: () async {
      final tmpDir = await getTemporaryDirectory();
      await FileSafetyUtils.cleanupTemporaryExports(tmpDir);
    },
  );

  await appState.initialize();

  runApp(
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: const SaniBovApp(),
    ),
  );
}

class _SecureStorageErrorApp extends StatelessWidget {
  const _SecureStorageErrorApp({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      home: Scaffold(
        appBar: AppBar(title: const Text('SaniBov')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 56,
                  color: AppTheme.dangerRed,
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
