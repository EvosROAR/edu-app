import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/onboarding_service.dart';
import 'auth/login_screen.dart';
import 'home/home_screen.dart';
import 'onboarding/onboarding_screen.dart';

/// Listens to Firebase auth state and swaps between the login flow and the
/// main app shell. Shows onboarding when a signed-in user has not finished
/// the first-run tour.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _onboardingShownForUid;

  Future<void> _maybeShowOnboarding(String uid) async {
    if (_onboardingShownForUid == uid) return;

    // Sign-up emits auth state before signUp() returns; wait for SignupScreen.pop().
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    final onboarding = context.read<OnboardingService>();
    if (onboarding.pendingSignupOnboarding) return;
    if (!onboarding.shouldShowOnboarding) return;

    _onboardingShownForUid = uid;
    await showOnboarding(context);

    // Route was closed without finishing (e.g. old popUntil bug) — allow retry.
    if (mounted && onboarding.shouldShowOnboarding) {
      _onboardingShownForUid = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    return StreamBuilder<User?>(
      stream: auth.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          final uid = snapshot.data!.uid;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _maybeShowOnboarding(uid);
          });
          return const HomeScreen();
        }
        _onboardingShownForUid = null;
        return const LoginScreen();
      },
    );
  }
}
