import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/personal_collection.dart';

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
}
