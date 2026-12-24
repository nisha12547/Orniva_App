import 'package:shared_preferences/shared_preferences.dart';

/// Local, offline-first persistence for **ORNIVA** app preferences.
///
/// Stores onboarding completion on-device using [SharedPreferences] with no
/// remote backend or external service.
class OrnivaPreferences {
  OrnivaPreferences([this._prefs]);

  static const String _onboardingCompletedKey = 'orniva_onboarding_completed';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  /// Returns `true` when the user has already completed or skipped onboarding.
  Future<bool> isOnboardingCompleted() async {
    final prefs = await _instance();
    return prefs.getBool(_onboardingCompletedKey) ?? false;
  }

  /// Persists the user's onboarding completion flag locally.
  Future<void> setOnboardingCompleted(bool value) async {
    final prefs = await _instance();
    await prefs.setBool(_onboardingCompletedKey, value);
  }
}
