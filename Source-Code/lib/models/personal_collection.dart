import 'package:material_ui/material_ui.dart';

import 'jewellery_item.dart';

/// User-created personal jewellery collection stored entirely on-device.
@immutable
class PersonalCollection {
  const PersonalCollection({
    required this.id,
    required this.name,
    required this.itemIds,
    required this.createdAtIso,
  });

  final String id;
  final String name;
  final List<String> itemIds;
  final String createdAtIso;

  int get itemCount => itemIds.length;

  /// Resolves existing [JewelleryItem]s inside this collection.
  List<JewelleryItem> get items =>
      itemIds.map(OrnivaCatalogue.findById).whereType<JewelleryItem>().toList();

  /// Up to 4 genuine photograph asset paths used for the collection thumbnail.
  List<String> get thumbnailAssets => items
      .map((item) => item.imageAsset)
      .whereType<String>()
      .where((path) => path.isNotEmpty)
      .take(4)
      .toList();

  /// Combined estimated value across all pieces in this collection.
  int get totalValuationInr =>
      items.fold<int>(0, (sum, item) => sum + item.priceInr);

  PersonalCollection copyWith({
    String? name,
    List<String>? itemIds,
  }) {
    return PersonalCollection(
      id: id,
      name: name ?? this.name,
      itemIds: itemIds ?? this.itemIds,
      createdAtIso: createdAtIso,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'itemIds': itemIds,
        'createdAtIso': createdAtIso,
      };

  factory PersonalCollection.fromJson(Map<String, dynamic> json) {
    final rawIds = json['itemIds'];
    return PersonalCollection(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Collection',
      itemIds: rawIds is List
          ? rawIds.whereType<String>().toList()
          : const <String>[],
      createdAtIso: json['createdAtIso'] as String? ?? '',
    );
  }

  /// Default curated starter collections shown only on very first launch.
  static List<PersonalCollection> get starterCollections =>
      <PersonalCollection>[
        const PersonalCollection(
          id: 'bridal-trousseau',
          name: 'Bridal Trousseau',
          itemIds: <String>[
            'maharani-haar',
            'mayur-nath',
            'jhela-maang-tikka',
          ],
          createdAtIso: '2026-12-24T00:00:00Z',
        ),
        const PersonalCollection(
          id: 'festive-picks',
          name: 'Festive Picks',
          itemIds: <String>[
            'zoya-jhumkas',
            'kaveri-kadas',
          ],
          createdAtIso: '2026-12-24T00:01:00Z',
        ),
      ];
}
