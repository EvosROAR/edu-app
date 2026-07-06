import 'dart:async';

import 'package:edu_app/screens/auth/login_screen.dart';
import 'package:edu_app/screens/auth_gate.dart';
import 'package:edu_app/services/auth_service.dart';
import 'package:edu_app/services/locale_service.dart';
import 'package:edu_app/services/onboarding_service.dart';
import 'package:edu_app/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('AuthGate shows LoginScreen when signed out', (tester) async {
    final authController = StreamController<User?>();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<LocaleService>(
            create: (_) => LocaleService(),
          ),
          ChangeNotifierProvider<OnboardingService>(
            create: (_) => OnboardingService.forTesting(completed: true),
          ),
          Provider<AuthService>(
            create: (_) => AuthService(authStateChangesOverride: authController.stream),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const AuthGate(),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    authController.add(null);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    await authController.close();
  });
}
