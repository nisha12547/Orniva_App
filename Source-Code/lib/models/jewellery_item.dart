import 'package:material_ui/material_ui.dart';

/// Immutable representation of a curated **ORNIVA** jewellery piece.
///
/// Stored purely in-memory / on-device with no backend dependency.
@immutable
class JewelleryItem {
  const JewelleryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.priceInr,
    required this.priceLabel,
    required this.weightLabel,
    required this.hallmark,
    required this.origin,
    required this.craftTechnique,
    required this.description,
    this.imageAsset,
    this.isFeatured = false,
    this.isRecommended = false,
    this.recommendationTag,
  });

  final String id;
  final String name;
  final String category;
  final int priceInr;
  final String priceLabel;
  final String weightLabel;
  final String hallmark;
  final String origin;
  final String craftTechnique;
  final String description;
  final String? imageAsset;
  final bool isFeatured;
  final bool isRecommended;
  final String? recommendationTag;
}

/// Curated editorial collection banner descriptor.
@immutable
class JewelleryCollection {
  const JewelleryCollection({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.categoryFilter,
    required this.pieceCount,
    required this.imageAsset,
    required this.badge,
  });

  final String id;
  final String title;
  final String subtitle;
  final String categoryFilter;
  final int pieceCount;
  final String imageAsset;
  final String badge;
}

/// Popular category shortcut with editorial photograph.
@immutable
class JewelleryCategory {
  const JewelleryCategory({
    required this.name,
    required this.filterKey,
    required this.imageAsset,
  });

  final String name;
  final String filterKey;
  final String imageAsset;
}

/// Daily fine-jewellery heritage fact shown on the Home screen.
@immutable
class JewelleryFact {
  const JewelleryFact({
    required this.title,
    required this.body,
    required this.origin,
    required this.tag,
  });

  final String title;
  final String body;
  final String origin;
  final String tag;
}

/// Curated offline collection shared across Home, Explore, and Saved tabs.
abstract final class OrnivaCatalogue {
  static const List<JewelleryItem> items = <JewelleryItem>[
    JewelleryItem(
      id: 'maharani-haar',
      name: 'Maharani Haar',
      category: 'Bridal',
      priceInr: 345000,
      priceLabel: '₹3,45,000',
      weightLabel: '42.6 g',
      hallmark: '22K BIS',
      origin: 'Jaipur, Rajasthan',
      craftTechnique: 'Kundan & Uncut Polki',
      description:
          'A regal bridal choker meticulously framed in 22K gold foil with hand-strung ivory pearls and luminous uncut Polki facets.',
      imageAsset: 'assets/images/jewellery/kundan_necklace.jpg',
      isFeatured: true,
    ),
    JewelleryItem(
      id: 'devika-temple-set',
      name: 'Devika Temple Haar',
      category: 'Temple',
      priceInr: 412000,
      priceLabel: '₹4,12,000',
      weightLabel: '54.1 g',
      hallmark: '22K BIS',
      origin: 'Coimbatore, Tamil Nadu',
      craftTechnique: 'Deep Nakshi Carving',
      description:
          'An heirloom temple necklace showcasing hand-sculpted antique gold motifs finished with delicate ruby cabochons and seed pearl drops.',
      imageAsset: 'assets/images/jewellery/temple_lakshmi.jpg',
      isFeatured: true,
      isRecommended: true,
      recommendationTag: 'Heirloom Pick',
    ),
    JewelleryItem(
      id: 'noor-polki-pendant',
      name: 'Noor Mughal Hansli',
      category: 'Polki',
      priceInr: 168500,
      priceLabel: '₹1,68,500',
      weightLabel: '21.4 g',
      hallmark: '22K BIS',
      origin: 'Bikaner, Rajasthan',
      craftTechnique: 'Bespoke Meenakari & Polki',
      description:
          'Inspired by 18th-century Bikaner court jewellery, uniting luminous uncut Polki facets with reversible hand-painted Meenakari enamel.',
      imageAsset: 'assets/images/jewellery/hansli_choker.jpg',
      isRecommended: true,
      recommendationTag: 'Studio Match',
    ),
    JewelleryItem(
      id: 'zoya-jhumkas',
      name: 'Dogri Gold Jhumkas',
      category: 'Polki',
      priceInr: 118500,
      priceLabel: '₹1,18,500',
      weightLabel: '18.2 g',
      hallmark: '22K BIS',
      origin: 'Jammu, North India',
      craftTechnique: 'Handcrafted Filigree Jhumka',
      description:
          'Traditional bell-shaped gold jhumkas with delicate ruby accents and dainty pearl droplets rooted in Dogra heritage.',
      imageAsset: 'assets/images/jewellery/gold_jhumka.jpg',
      isFeatured: true,
      isRecommended: true,
      recommendationTag: 'Trending Now',
    ),
    JewelleryItem(
      id: 'kaveri-kadas',
      name: 'Kaveri 916 Bangles',
      category: 'Bangles',
      priceInr: 224000,
      priceLabel: '₹2,24,000',
      weightLabel: '28.5 g',
      hallmark: '22K BIS',
      origin: 'South India',
      craftTechnique: 'Carved 916 Gold Finish',
      description:
          'A radiant stack of hallmarked 22K gold bangles sculpted with rhythmic floral filigree for festive poise and everyday warmth.',
      imageAsset: 'assets/images/jewellery/antique_bangle.jpg',
      isRecommended: true,
      recommendationTag: 'Editor Choice',
    ),
    JewelleryItem(
      id: 'rajwada-choker',
      name: 'Jasmine Bud Haar',
      category: 'Kundan',
      priceInr: 142000,
      priceLabel: '₹1,42,000',
      weightLabel: '31.8 g',
      hallmark: '22K BIS',
      origin: 'Tamil Nadu, South India',
      craftTechnique: 'Mullai Mottu Gold Craft',
      description:
          'An iconic jasmine-bud collar radiating golden petals accented by fine crimson stones in timeless South Indian tradition.',
      imageAsset: 'assets/images/jewellery/jasmine_necklace.jpg',
    ),
  ];

  static const List<JewelleryCollection> trendingCollections =
      <JewelleryCollection>[
    JewelleryCollection(
      id: 'royal-polki',
      title: 'The Royal Polki Edit',
      subtitle: 'Uncut brilliance in warm ivory gold',
      categoryFilter: 'Polki',
      pieceCount: 14,
      imageAsset: 'assets/images/jewellery/kundan_necklace.jpg',
      badge: 'TRENDING',
    ),
    JewelleryCollection(
      id: 'temple-archive',
      title: 'Sacred Temple Gold',
      subtitle: 'Centuries-old Nakshi heritage motifs',
      categoryFilter: 'Temple',
      pieceCount: 11,
      imageAsset: 'assets/images/onboarding/heritage.jpg',
      badge: 'HERITAGE',
    ),
    JewelleryCollection(
      id: 'festive-kadas',
      title: 'Heirloom 916 Bangles',
      subtitle: 'Hand-finished traditional gold stacks',
      categoryFilter: 'Bangles',
      pieceCount: 9,
      imageAsset: 'assets/images/jewellery/antique_bangle.jpg',
      badge: 'NEW EDIT',
    ),
  ];

  static const List<JewelleryCategory> popularCategories = <JewelleryCategory>[
    JewelleryCategory(
      name: 'Bridal',
      filterKey: 'Bridal',
      imageAsset: 'assets/images/onboarding/traditional.jpg',
    ),
    JewelleryCategory(
      name: 'Polki',
      filterKey: 'Polki',
      imageAsset: 'assets/images/jewellery/hansli_choker.jpg',
    ),
    JewelleryCategory(
      name: 'Temple',
      filterKey: 'Temple',
      imageAsset: 'assets/images/jewellery/temple_lakshmi.jpg',
    ),
    JewelleryCategory(
      name: 'Earrings',
      filterKey: 'Polki',
      imageAsset: 'assets/images/jewellery/gold_jhumka.jpg',
    ),
    JewelleryCategory(
      name: 'Bangles',
      filterKey: 'Bangles',
      imageAsset: 'assets/images/jewellery/antique_bangle.jpg',
    ),
    JewelleryCategory(
      name: 'Kundan',
      filterKey: 'Kundan',
      imageAsset: 'assets/images/jewellery/jasmine_necklace.jpg',
    ),
  ];

  static const List<JewelleryFact> dailyFacts = <JewelleryFact>[
    JewelleryFact(
      title: 'Why Polki Glows Softly',
      body:
          'Unlike modern faceted diamonds, uncut Polki diamonds retain their natural flat cleavage, catching candlelight with a warm, velvety radiance treasured by Rajput royalty.',
      origin: 'Rajasthan • 16th Century',
      tag: 'GEM LORE',
    ),
    JewelleryFact(
      title: 'The Secret of Kundan Foil',
      body:
          'Traditional Kundan sets stones without prongs by hand-burnishing hyper-pure 24K gold foil between each gem and its frame until both fuse seamlessly.',
      origin: 'Jaipur & Bikaner',
      tag: 'CRAFTSMANSHIP',
    ),
    JewelleryFact(
      title: 'What BIS 916 Guarantees',
      body:
          'The 916 hallmark verifies 91.6% pure gold — 22 karats — paired with a unique 6-digit HUID laser code so every heirloom piece stays authentically traceable.',
      origin: 'Indian Hallmark Standard',
      tag: 'PURITY GUIDE',
    ),
    JewelleryFact(
      title: 'Hidden Meenakari Artistry',
      body:
          'Master karigars often enamel the reverse side of bridal necklaces in jewel-toned Meenakari, making the hidden craftsmanship as poetic as the front.',
      origin: 'Varanasi & Jaipur',
      tag: 'HERITAGE NOTE',
    ),
  ];

  static JewelleryItem? findById(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Formats an integer INR amount using Indian digit grouping (e.g. `₹3,45,000`).
  static String formatInr(int amount) {
    final digits = amount.toString();
    if (digits.length <= 3) return '₹$digits';
    final lastThree = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) {
      groups.insert(0, rest);
    }
    return '₹${groups.join(',')},$lastThree';
  }
}
