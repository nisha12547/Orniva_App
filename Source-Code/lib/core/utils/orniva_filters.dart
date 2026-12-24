import 'package:material_ui/material_ui.dart';

import '../../models/jewellery_item.dart';

/// Sorting options supported across the **ORNIVA** catalogue.
enum OrnivaSortOption {
  recentlyAdded('Recently Added'),
  alphabeticalAZ('A–Z'),
  alphabeticalZA('Z–A');

  const OrnivaSortOption(this.label);
  final String label;
}

/// Immutable multi-filter + sort state applied instantaneously on local data.
///
/// Within each dimension (category, material, region, occasion), selections are
/// combined with **OR**. Across dimensions, selections are combined with **AND**.
@immutable
class OrnivaFilterState {
  const OrnivaFilterState({
    this.categories = const <String>{},
    this.materials = const <String>{},
    this.regions = const <String>{},
    this.occasions = const <String>{},
    this.sort = OrnivaSortOption.recentlyAdded,
  });

  final Set<String> categories;
  final Set<String> materials;
  final Set<String> regions;
  final Set<String> occasions;
  final OrnivaSortOption sort;

  static const List<String> materialOptions = <String>[
    'Gold',
    'Polki',
    'Pearl',
    'Ruby',
    'Emerald',
    'Enamel',
    'Silver',
  ];

  static const List<String> regionOptions = <String>[
    'North India',
    'North-West India',
    'South India',
    'Rajasthan',
    'Jammu',
    'Deccan',
  ];

  static const List<String> occasionOptions = <String>[
    'Wedding',
    'Bridal',
    'Festive',
    'Ceremonial',
    'Dance',
    'Daily',
    'Heirloom',
    'Evening',
  ];

  /// Stable recency order (higher = more recently added to ORNIVA archive).
  static const Map<String, int> _addedOrder = <String, int>{
    'thanjavur-bridal-haar': 13,
    'arya-bridal-choker': 12,
    'rajput-kamarbandh': 11,
    'jhela-maang-tikka': 10,
    'mayur-nath': 9,
    'royal-payal': 8,
    'mughal-emerald-ring': 7,
    'kaveri-kadas': 6,
    'zoya-jhumkas': 5,
    'rajwada-choker': 4,
    'noor-polki-pendant': 3,
    'devika-temple-set': 2,
    'maharani-haar': 1,
  };

  int get activeFilterCount =>
      categories.length +
      materials.length +
      regions.length +
      occasions.length;

  bool get hasActiveFilters => activeFilterCount > 0;

  OrnivaFilterState copyWith({
    Set<String>? categories,
    Set<String>? materials,
    Set<String>? regions,
    Set<String>? occasions,
    OrnivaSortOption? sort,
  }) {
    return OrnivaFilterState(
      categories: categories ?? this.categories,
      materials: materials ?? this.materials,
      regions: regions ?? this.regions,
      occasions: occasions ?? this.occasions,
      sort: sort ?? this.sort,
    );
  }

  /// Clears all selected filter chips while preserving the active sort mode.
  OrnivaFilterState clearFilters() => OrnivaFilterState(sort: sort);

  /// Clears all filters and resets sort to default [OrnivaSortOption.recentlyAdded].
  OrnivaFilterState clearAll() => const OrnivaFilterState();

  OrnivaFilterState toggleCategory(String value) =>
      copyWith(categories: _toggleInSet(categories, value));

  OrnivaFilterState toggleMaterial(String value) =>
      copyWith(materials: _toggleInSet(materials, value));

  OrnivaFilterState toggleRegion(String value) =>
      copyWith(regions: _toggleInSet(regions, value));

  OrnivaFilterState toggleOccasion(String value) =>
      copyWith(occasions: _toggleInSet(occasions, value));

  static Set<String> _toggleInSet(Set<String> source, String value) {
    final next = Set<String>.from(source);
    if (!next.add(value)) {
      next.remove(value);
    }
    return next;
  }

  /// Filters and sorts [source] immediately according to this state.
  List<JewelleryItem> apply(List<JewelleryItem> source) {
    final filtered = source.where((item) {
      if (categories.isNotEmpty) {
        final matchesCategory = categories.any(
          (cat) => cat == 'Bridal Jewellery'
              ? (item.isBridal || item.category == cat)
              : item.category == cat,
        );
        if (!matchesCategory) return false;
      }

      if (materials.isNotEmpty) {
        final matLower = item.material.toLowerCase();
        if (!materials.any((m) => matLower.contains(m.toLowerCase()))) {
          return false;
        }
      }

      if (regions.isNotEmpty) {
        final regLower = '${item.region} ${item.origin}'.toLowerCase();
        if (!regions.any((r) => regLower.contains(r.toLowerCase()))) {
          return false;
        }
      }

      if (occasions.isNotEmpty) {
        final occLower = item.traditionalUses.join(' ').toLowerCase();
        if (!occasions.any((o) => occLower.contains(o.toLowerCase()))) {
          return false;
        }
      }

      return true;
    }).toList();

    switch (sort) {
      case OrnivaSortOption.alphabeticalAZ:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case OrnivaSortOption.alphabeticalZA:
        filtered.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
      case OrnivaSortOption.recentlyAdded:
        filtered.sort(
          (a, b) => (_addedOrder[b.id] ?? 0).compareTo(_addedOrder[a.id] ?? 0),
        );
    }

    return filtered;
  }
}
