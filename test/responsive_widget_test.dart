import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sanibov/app.dart';
import 'package:sanibov/data/db/app_database.dart';
import 'package:sanibov/data/repositories/sanibov_repository.dart';
import 'package:sanibov/services/calendar_import_service.dart';
import 'package:sanibov/services/local_notification_service.dart';
import 'package:sanibov/services/local_preferences_store.dart';
import 'package:sanibov/ui/state/app_state.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<AppState> _createTestState({bool loadDemo = false}) async {
  final rawDb = await databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON;'),
    ),
  );
  final appDb = await AppDatabase.fromDatabase(rawDb);
  final repo = SaniBovRepository(appDb);
  final notif = NoopNotificationService();
  final cal = CalendarImportService(repository: repo, notificationService: notif);
  final prefs = InMemoryPreferencesStore();
  final state = AppState(
    repository: repo,
    notificationService: notif,
    calendarService: cal,
    preferencesStore: prefs,
  );
  await state.initialize(seedCalendar: false);
  if (loadDemo) {
    await state.loadDemoData();
  }
  return state;
}

void main() {
  sqfliteFfiInit();

  testWidgets('Onboarding renders without overflow on phone (360x640)', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = (await tester.runAsync(() => _createTestState()))!;
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const SaniBovApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bem-vindo ao SaniBov'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.runAsync(() => state.repository.appDatabase.close());
  });

  testWidgets('HomeShell renders NavigationBar on phone (360x640) without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = (await tester.runAsync(() => _createTestState(loadDemo: true)))!;
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const SaniBovApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.runAsync(() => state.repository.appDatabase.close());
  });

  testWidgets('HomeShell renders NavigationRail on tablet (800x1280) without overflow', (tester) async {
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = (await tester.runAsync(() => _createTestState(loadDemo: true)))!;
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const SaniBovApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.runAsync(() => state.repository.appDatabase.close());
  });

  testWidgets('Phone (360x640) at 1.3x textScaler renders all tabs without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = (await tester.runAsync(() => _createTestState(loadDemo: true)))!;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.3),
        ),
        child: ChangeNotifierProvider<AppState>.value(
          value: state,
          child: const SaniBovApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final icon in [
      Icons.notifications_outlined,
      Icons.pets_outlined,
      Icons.description_outlined,
      Icons.settings_outlined,
    ]) {
      await tester.tap(find.byIcon(icon).first);
      await tester.pumpAndSettle();
      final exc = tester.takeException();
      expect(exc, isNull, reason: 'Overflow on tab $icon: $exc');
    }

    await tester.runAsync(() => state.repository.appDatabase.close());
  });

  testWidgets('Tablet (800x1280) at 1.3x textScaler renders all tabs without overflow', (tester) async {
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = (await tester.runAsync(() => _createTestState(loadDemo: true)))!;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(800, 1280),
          textScaler: TextScaler.linear(1.3),
        ),
        child: ChangeNotifierProvider<AppState>.value(
          value: state,
          child: const SaniBovApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final icon in [
      Icons.notifications_outlined,
      Icons.pets_outlined,
      Icons.description_outlined,
      Icons.settings_outlined,
    ]) {
      await tester.tap(find.byIcon(icon).first);
      await tester.pumpAndSettle();
      final exc = tester.takeException();
      expect(exc, isNull, reason: 'Overflow on tab $icon: $exc');
    }

    await tester.runAsync(() => state.repository.appDatabase.close());
  });
}
