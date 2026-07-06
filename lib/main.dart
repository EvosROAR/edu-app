import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'constants.dart';
import 'screens/auth_gate.dart';
import 'services/crashlytics_service.dart';
import 'services/admin_service.dart';
import 'services/auth_service.dart';
import 'services/firestore_init.dart';
import 'services/firestore_service.dart';
import 'services/leaderboard_service.dart';
import 'services/locale_service.dart';
import 'services/network_status_service.dart';
import 'services/onboarding_service.dart';
import 'services/progress_service.dart';
import 'services/streak_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await CrashlyticsService.initialize();
  await configureFirestore();

  final localeService = LocaleService();
  await localeService.load();

  final onboardingService = OnboardingService();
  await onboardingService.load();

  final networkStatusService = NetworkStatusService();
  await networkStatusService.start();

  final leaderboardService = LeaderboardService();

  runApp(EduApp(
    localeService: localeService,
    onboardingService: onboardingService,
    networkStatusService: networkStatusService,
    leaderboardService: leaderboardService,
  ));
}

class EduApp extends StatelessWidget {
  final LocaleService localeService;
  final OnboardingService onboardingService;
  final NetworkStatusService networkStatusService;
  final LeaderboardService leaderboardService;

  const EduApp({
    super.key,
    required this.localeService,
    required this.onboardingService,
    required this.networkStatusService,
    required this.leaderboardService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LocaleService>.value(value: localeService),
        ChangeNotifierProvider<OnboardingService>.value(value: onboardingService),
        ChangeNotifierProvider<NetworkStatusService>.value(value: networkStatusService),
        Provider<LeaderboardService>.value(value: leaderboardService),
        Provider<StreakService>(
          create: (_) => StreakService(leaderboard: leaderboardService),
        ),
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<FirestoreService>(create: (_) => FirestoreService()),
        Provider<ProgressService>(create: (_) => ProgressService()),
        Provider<AdminService>(create: (_) => AdminService()),
      ],
      child: Consumer<LocaleService>(
        builder: (context, locale, _) {
          return MaterialApp(
            navigatorKey: rootNavigatorKey,
            title: 'Courses & Tutorials',
            debugShowCheckedModeBanner: false,
            locale: locale.locale,
            supportedLocales: const [
              Locale('id'),
              Locale('en'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.dark,
            builder: (context, child) {
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  textScaler: media.textScaler.clamp(
                    minScaleFactor: 0.9,
                    maxScaleFactor: 1.45,
                  ),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}
