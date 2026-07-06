import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks whether the learner has seen the first-run onboarding flow.
class OnboardingService extends ChangeNotifier {
  static const _prefKey = 'onboarding_v1_completed';

  bool _completed = false;
  bool _forceShow = false;
  bool _pendingSignupOnboarding = false;

  OnboardingService();

  OnboardingService.forTesting({bool completed = true}) : _completed = completed;

  bool get completed => _completed;

  /// Sign-up screen owns onboarding until it pops the register route.
  bool get pendingSignupOnboarding => _pendingSignupOnboarding;

  /// True when the tour should open (first run, new sign-up, or replay).
  bool get shouldShowOnboarding => _forceShow || !_completed;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _completed = prefs.getBool(_prefKey) ?? false;
    notifyListeners();
  }

  Future<void> markCompleted() async {
    if (_completed && !_forceShow) return;
    _completed = true;
    _forceShow = false;
    _pendingSignupOnboarding = false;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, true);
  }

  /// New sign-up on this device should always see the onboarding tour.
  Future<void> prepareNewUser() async {
    _pendingSignupOnboarding = true;
    _forceShow = true;
    _completed = false;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, false);
  }

  void clearPendingSignupOnboarding() {
    if (!_pendingSignupOnboarding) return;
    _pendingSignupOnboarding = false;
    notifyListeners();
  }

  /// Lets learners replay the tour from Profile → How it works.
  Future<void> resetForReplay() async {
    _forceShow = true;
    _completed = false;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, false);
  }
}
