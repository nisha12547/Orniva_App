import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/personal_collection.dart';
import '../../models/user_profile.dart';

/// Local, offline-first persistence for **ORNIVA** app preferences.
///
/// Stores onboarding status, patron display name, and recently viewed piece IDs
/// entirely on-device using [SharedPreferences] — no remote backend.
class OrnivaPreferences {
  OrnivaPreferences([this._prefs]);

  static const String _onboardingCompletedKey = 'orniva_onboarding_completed';
  static const String _patronNameKey = 'orniva_patron_name';
  static const String _recentlyViewedKey = 'orniva_recently_viewed_ids';
  static const String _recentSearchesKey = 'orniva_recent_searches';
  static const String _favouritesKey = 'orniva_favourite_ids';
  static const String _collectionsKey = 'orniva_personal_collections';
  static const String _profilePhotoKey = 'orniva_profile_photo_base64';
  static const String _userPrefsKey = 'orniva_user_preferences';
  static const String _createdDesignsKey = 'orniva_created_designs';
  static const String _quizBestScoreKey = 'orniva_quiz_best_score';
  static const String _quizCompletedCountKey = 'orniva_quiz_completed_count';
  static const String _savedFactsKey = 'orniva_saved_fact_ids';
  static const String _darkModeKey = 'orniva_dark_mode';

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

  /// Returns the saved patron display name, defaulting to `Guest`.
  Future<String> getPatronName() async {
    final prefs = await _instance();
    final saved = prefs.getString(_patronNameKey)?.trim();
    return (saved == null || saved.isEmpty) ? 'Guest' : saved;
  }

  /// Saves the patron's preferred display name locally.
  Future<void> setPatronName(String name) async {
    final prefs = await _instance();
    final cleaned = name.trim();
    await prefs.setString(_patronNameKey, cleaned.isEmpty ? 'Guest' : cleaned);
  }

  /// Returns recently viewed jewellery piece IDs (most recent first), or
  /// `null` if never stored yet so a cleared history stays empty on restart.
  Future<List<String>?> getRecentlyViewedIds() async {
    final prefs = await _instance();
    return prefs.getStringList(_recentlyViewedKey);
  }

  /// Saves recently viewed jewellery piece IDs locally.
  Future<void> setRecentlyViewedIds(List<String> ids) async {
    final prefs = await _instance();
    await prefs.setStringList(_recentlyViewedKey, ids);
  }

  /// Returns saved recent jewellery search queries (most recent first).
  Future<List<String>> getRecentSearches() async {
    final prefs = await _instance();
    return prefs.getStringList(_recentSearchesKey) ?? const <String>[];
  }

  /// Persists recent search queries locally.
  Future<void> setRecentSearches(List<String> queries) async {
    final prefs = await _instance();
    await prefs.setStringList(_recentSearchesKey, queries);
  }

  /// Returns persisted favourite ornament IDs, or `null` if never stored yet
  /// (so an intentionally cleared list stays empty across app restarts).
  Future<List<String>?> getFavouriteIds() async {
    final prefs = await _instance();
    return prefs.getStringList(_favouritesKey);
  }

  /// Persists favourite ornament IDs on-device across restarts.
  Future<void> setFavouriteIds(List<String> ids) async {
    final prefs = await _instance();
    await prefs.setStringList(_favouritesKey, ids);
  }

  /// Returns saved personal jewellery collections, or `null` if never stored.
  Future<List<PersonalCollection>?> getPersonalCollections() async {
    final prefs = await _instance();
    final raw = prefs.getString(_collectionsKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(PersonalCollection.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  /// Saves all personal jewellery collections locally as JSON.
  Future<void> setPersonalCollections(
    List<PersonalCollection> collections,
  ) async {
    final prefs = await _instance();
    final encoded = jsonEncode(collections.map((c) => c.toJson()).toList());
    await prefs.setString(_collectionsKey, encoded);
  }

  /// Returns the base64-encoded user profile photograph, if selected.
  Future<String?> getProfilePhotoBase64() async {
    final prefs = await _instance();
    return prefs.getString(_profilePhotoKey);
  }

  /// Persists or clears the base64-encoded user profile photograph locally.
  Future<void> setProfilePhotoBase64(String? base64Data) async {
    final prefs = await _instance();
    if (base64Data == null || base64Data.isEmpty) {
      await prefs.remove(_profilePhotoKey);
    } else {
      await prefs.setString(_profilePhotoKey, base64Data);
    }
  }

  /// Loads customized jewellery style, region & metal preferences.
  Future<OrnivaUserPreferences> getUserPreferences() async {
    final prefs = await _instance();
    final raw = prefs.getString(_userPrefsKey);
    if (raw == null) return const OrnivaUserPreferences();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return OrnivaUserPreferences.fromJson(decoded);
      }
    } catch (_) {}
    return const OrnivaUserPreferences();
  }

  /// Saves customized jewellery preferences locally.
  Future<void> setUserPreferences(OrnivaUserPreferences value) async {
    final prefs = await _instance();
    await prefs.setString(_userPrefsKey, jsonEncode(value.toJson()));
  }

  /// Loads all custom designs saved from Design Studio.
  Future<List<CreatedDesign>> getCreatedDesigns() async {
    final prefs = await _instance();
    final raw = prefs.getString(_createdDesignsKey);
    if (raw == null) return const <CreatedDesign>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <CreatedDesign>[];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CreatedDesign.fromJson)
          .toList();
    } catch (_) {
      return const <CreatedDesign>[];
    }
  }

  /// Saves custom Design Studio concepts locally.
  Future<void> setCreatedDesigns(List<CreatedDesign> designs) async {
    final prefs = await _instance();
    final encoded = jsonEncode(designs.map((d) => d.toJson()).toList());
    await prefs.setString(_createdDesignsKey, encoded);
  }

  /// Loads locally stored heritage quiz achievements.
  Future<QuizAchievements> getQuizAchievements() async {
    final prefs = await _instance();
    return QuizAchievements(
      quizzesCompleted: prefs.getInt(_quizCompletedCountKey) ?? 0,
      bestScore: prefs.getInt(_quizBestScoreKey) ?? 0,
    );
  }

  /// Records a completed heritage quiz score locally.
  Future<QuizAchievements> recordQuizResult(int score) async {
    final prefs = await _instance();
    final completed = (prefs.getInt(_quizCompletedCountKey) ?? 0) + 1;
    final previousBest = prefs.getInt(_quizBestScoreKey) ?? 0;
    final best = score > previousBest ? score : previousBest;
    await prefs.setInt(_quizCompletedCountKey, completed);
    await prefs.setInt(_quizBestScoreKey, best);
    return QuizAchievements(quizzesCompleted: completed, bestScore: best);
  }

  /// Returns locally bookmarked daily jewellery fact IDs.
  Future<List<String>> getSavedFactIds() async {
    final prefs = await _instance();
    return prefs.getStringList(_savedFactsKey) ?? const <String>[];
  }

  /// Persists locally bookmarked daily jewellery fact IDs.
  Future<void> setSavedFactIds(List<String> ids) async {
    final prefs = await _instance();
    await prefs.setStringList(_savedFactsKey, ids);
  }

  /// Returns `true` when the patron previously selected Dark Mode.
  Future<bool> getDarkMode() async {
    final prefs = await _instance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  /// Persists the selected Light/Dark theme locally on-device.
  Future<void> setDarkMode(bool isDark) async {
    final prefs = await _instance();
    await prefs.setBool(_darkModeKey, isDark);
  }
}
