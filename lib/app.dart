import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'ui/screens/home_shell.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/state/app_state.dart';
import 'ui/theme/app_theme.dart';

class SaniBovApp extends StatelessWidget {
  const SaniBovApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return MaterialApp(
      title: 'SaniBov',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      locale: state.locale,
      supportedLocales: const [
        Locale('pt'),
        Locale('es'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: state.isLoading
          ? const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            )
          : state.needsOnboarding
              ? const OnboardingScreen()
              : const HomeShell(),
    );
  }
}
