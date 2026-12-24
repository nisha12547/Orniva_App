import '../../models/jewellery_item.dart';

/// Filter scope restricting where [OrnivaSearch.search] matches.
enum SearchScope {
  all('All'),
  name('Name'),
  category('Category'),
  material('Material'),
  region('Region');

  const SearchScope(this.label);
  final String label;
}

/// One matched ornament together with the primary field that matched.
class SearchResult {
  const SearchResult({
    required this.item,
    required this.matchedField,
  });

  final JewelleryItem item;

  /// Human-readable reason: `'Name'`, `'Category'`, `'Material'`, or `'Region'`.
  final String matchedField;
}

/// Auto-complete suggestion item shown instantly while typing.
class SearchSuggestion {
  const SearchSuggestion({
    required this.text,
    required this.type,
    required this.scope,
  });

  final String text;
  final String type;
  final SearchScope scope;
}

/// Purely local, offline-first search engine over [OrnivaCatalogue.items].
///
/// Matches across **jewellery name**, **category**, **material**, and **region**
/// with ranked scoring and instant autocomplete suggestions.
abstract final class OrnivaSearch {
  static const List<String> popularQueries = <String>[
    'Kundan',
    'Emerald',
    'Jaipur',
    'Pearl',
    'South India',
    'Jhumkas',
    'Meenakari',
    'Bridal',
  ];

  /// Searches [OrnivaCatalogue.items] instantaneously by [query] and [scope].
  static List<SearchResult> search(
    String query, {
    SearchScope scope = SearchScope.all,
  }) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const <SearchResult>[];

    final scored = <({SearchResult result, int score})>[];

    for (final item in OrnivaCatalogue.items) {
      final name = item.name.toLowerCase();
      final category = item.category.toLowerCase();
      final material = item.material.toLowerCase();
      final region = '${item.region} ${item.origin}'.toLowerCase();

      int score = 0;
      String? matchedField;

      bool check(SearchScope target) =>
          scope == SearchScope.all || scope == target;

      if (check(SearchScope.name) && name.contains(normalized)) {
        score = name.startsWith(normalized) ? 100 : 85;
        matchedField = 'Name';
      } else if (check(SearchScope.category) && category.contains(normalized)) {
        score = category.startsWith(normalized) ? 78 : 70;
        matchedField = 'Category';
      } else if (check(SearchScope.material) && material.contains(normalized)) {
        score = 62;
        matchedField = 'Material';
      } else if (check(SearchScope.region) && region.contains(normalized)) {
        score = 54;
        matchedField = 'Region';
      }

      // Bonus for multi-field match when searching all scopes.
      if (matchedField != null && scope == SearchScope.all) {
        if (name.contains(normalized)) score += 6;
        if (category.contains(normalized)) score += 4;
        if (material.contains(normalized)) score += 3;
        if (region.contains(normalized)) score += 2;
      }

      if (matchedField != null) {
        scored.add((
          result: SearchResult(item: item, matchedField: matchedField),
          score: score,
        ));
      }
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.map((e) => e.result).toList();
  }

  /// Builds ranked autocomplete suggestions from local catalogue metadata.
  static List<SearchSuggestion> suggestionsFor(
    String query, {
    int limit = 6,
  }) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return popularQueries
          .take(limit)
          .map(
            (q) => SearchSuggestion(
              text: q,
              type: 'Popular',
              scope: SearchScope.all,
            ),
          )
          .toList();
    }

    final seen = <String>{};
    final results = <SearchSuggestion>[];

    void addCandidate(String text, String type, SearchScope scope) {
      final clean = text.trim();
      final key = clean.toLowerCase();
      if (clean.isEmpty || seen.contains(key)) return;
      if (!key.contains(normalized) || key == normalized) return;
      seen.add(key);
      results.add(SearchSuggestion(text: clean, type: type, scope: scope));
    }

    for (final cat in OrnivaCatalogue.categories) {
      addCandidate(cat.name, 'Category', SearchScope.category);
    }
    for (final item in OrnivaCatalogue.items) {
      addCandidate(item.name, 'Name', SearchScope.name);
      addCandidate(item.region, 'Region', SearchScope.region);
      for (final token in item.material.split(',')) {
        addCandidate(token, 'Material', SearchScope.material);
      }
    }

    return results.take(limit).toList();
  }
}
