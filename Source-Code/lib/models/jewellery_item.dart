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
    this.isBridal = false,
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
  final bool isBridal;
}

/// Curated editorial collection banner descriptor.
@immutable
class JewelleryCollection {
  const JewelleryCollection({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.categoryName,
    required this.pieceCount,
    required this.imageAsset,
    required this.badge,
  });

  final String id;
  final String title;
  final String subtitle;
  final String categoryName;
  final int pieceCount;
  final String imageAsset;
  final String badge;
}

/// Full jewellery category metadata with genuine photograph and description.
@immutable
class JewelleryCategory {
  const JewelleryCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.tagline,
    required this.originHint,
    required this.imageAsset,
  });

  final String id;
  final String name;
  final String description;
  final String tagline;
  final String originHint;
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

/// Curated offline collection shared across Home, Categories, Explore & Saved.
abstract final class OrnivaCatalogue {
  /// All 9 core traditional Indian jewellery categories.
  static const List<JewelleryCategory> categories = <JewelleryCategory>[
    JewelleryCategory(
      id: 'necklaces',
      name: 'Necklaces',
      description:
          'Regal Kundan chokers, Mughal hanslis, Lakshmi temple haars, and jasmine-bud collars.',
      tagline: 'SIGNATURE HAARS',
      originHint: 'Jaipur • Thanjavur • Bikaner',
      imageAsset: 'assets/images/jewellery/kundan_necklace.jpg',
    ),
    JewelleryCategory(
      id: 'earrings',
      name: 'Earrings',
      description:
          'Bell-shaped Dogri gold jhumkas, delicate pearl drops, and heirloom festive studs.',
      tagline: 'JADAU & JHUMKAS',
      originHint: 'Jammu • Hyderabad • Jaipur',
      imageAsset: 'assets/images/jewellery/gold_jhumka.jpg',
    ),
    JewelleryCategory(
      id: 'bangles',
      name: 'Bangles',
      description:
          'Hallmarked 22K carved gold bangles and ceremonial kadas shaped for rhythmic grace.',
      tagline: '916 GOLD STACKS',
      originHint: 'Kerala • Tamil Nadu • Gujarat',
      imageAsset: 'assets/images/jewellery/antique_bangle.jpg',
    ),
    JewelleryCategory(
      id: 'rings',
      name: 'Rings',
      description:
          'Mughal-inspired emerald, ruby, and uncut gemstone rings forged in brushed gold.',
      tagline: 'COURT HEIRLOOMS',
      originHint: 'Delhi • Agra • Jaipur',
      imageAsset: 'assets/images/jewellery/mughal_ring.jpg',
    ),
    JewelleryCategory(
      id: 'anklets',
      name: 'Anklets',
      description:
          'Sculpted heritage payals and gold-washed ceremonial anklets with intricate repoussé.',
      tagline: 'TRADITIONAL PAYALS',
      originHint: 'Rajasthan • Odisha • Bengal',
      imageAsset: 'assets/images/jewellery/gold_anklet.jpg',
    ),
    JewelleryCategory(
      id: 'nose-rings',
      name: 'Nose Rings',
      description:
          'Ornate bridal naths framed in delicate pearls, rubies, emeralds, and Meenakari enamel.',
      tagline: 'BRIDAL NATHS',
      originHint: 'Garhwal • Jaipur • Maharashtra',
      imageAsset: 'assets/images/jewellery/nath_nose_ring.jpg',
    ),
    JewelleryCategory(
      id: 'maang-tikka',
      name: 'Maang Tikka',
      description:
          'Graceful gold jhelas, mathapattis, and forehead pendants crowning every celebration.',
      tagline: 'HEAD ORNAMENTS',
      originHint: 'Rajasthan • Lucknow • Punjab',
      imageAsset: 'assets/images/jewellery/maang_tikka.jpg',
    ),
    JewelleryCategory(
      id: 'waist-belts',
      name: 'Waist Belts',
      description:
          'Articulated kamarbandhs and ceremonial antique linked belts sculpted to frame silk drapes.',
      tagline: 'KAMARBANDH ARCHIVE',
      originHint: 'South India • Rajasthan',
      imageAsset: 'assets/images/jewellery/waist_belt.jpg',
    ),
    JewelleryCategory(
      id: 'bridal-jewellery',
      name: 'Bridal Jewellery',
      description:
          'Museum-inspired wedding trousseaus uniting Meenakari, ruby haars, and royal gold sets.',
      tagline: 'ROYAL TROUSSEAU',
      originHint: 'Pan-India Heritage',
      imageAsset: 'assets/images/onboarding/traditional.jpg',
    ),
  ];

  static const List<JewelleryItem> items = <JewelleryItem>[
    // Necklaces
    JewelleryItem(
      id: 'maharani-haar',
      name: 'Maharani Kundan Haar',
      category: 'Necklaces',
      priceInr: 345000,
      priceLabel: '₹3,45,000',
      weightLabel: '42.6 g',
      hallmark: '22K BIS',
      origin: 'Jaipur, Rajasthan',
      craftTechnique: 'Kundan & Uncut Polki',
      description:
          'A regal bridal choker meticulously framed in 22K gold foil with hand-strung ivory pearls and a luminous emerald drop.',
      imageAsset: 'assets/images/jewellery/kundan_necklace.jpg',
      isFeatured: true,
      isBridal: true,
    ),
    JewelleryItem(
      id: 'devika-temple-set',
      name: 'Devika Temple Haar',
      category: 'Necklaces',
      priceInr: 412000,
      priceLabel: '₹4,12,000',
      weightLabel: '54.1 g',
      hallmark: '22K BIS',
      origin: 'Coimbatore, Tamil Nadu',
      craftTechnique: 'Lakshmi Coin Nakshi',
      description:
          'An heirloom temple necklace showcasing hand-sculpted Lakshmi coin motifs linked across warm 22K antique gold beads.',
      imageAsset: 'assets/images/jewellery/temple_lakshmi.jpg',
      isFeatured: true,
      isRecommended: true,
      recommendationTag: 'Heirloom Pick',
      isBridal: true,
    ),
    JewelleryItem(
      id: 'noor-polki-pendant',
      name: 'Noor Mughal Hansli',
      category: 'Necklaces',
      priceInr: 268500,
      priceLabel: '₹2,68,500',
      weightLabel: '33.4 g',
      hallmark: '22K BIS',
      origin: 'Bikaner, Rajasthan',
      craftTechnique: 'Reversible Meenakari & Polki',
      description:
          'Inspired by 18th-century Bikaner court jewellery, uniting luminous uncut Polki facets with hidden hand-painted Meenakari enamel.',
      imageAsset: 'assets/images/jewellery/hansli_choker.jpg',
      isRecommended: true,
      recommendationTag: 'Studio Match',
      isBridal: true,
    ),
    JewelleryItem(
      id: 'rajwada-choker',
      name: 'Jasmine Bud Haar',
      category: 'Necklaces',
      priceInr: 182000,
      priceLabel: '₹1,82,000',
      weightLabel: '31.8 g',
      hallmark: '22K BIS',
      origin: 'Tamil Nadu, South India',
      craftTechnique: 'Mullai Mottu Gold Craft',
      description:
          'An iconic jasmine-bud collar radiating golden petals accented by fine crimson stones in timeless South Indian tradition.',
      imageAsset: 'assets/images/jewellery/jasmine_necklace.jpg',
      isBridal: true,
    ),

    // Earrings
    JewelleryItem(
      id: 'zoya-jhumkas',
      name: 'Dogri Gold Jhumkas',
      category: 'Earrings',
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
      isBridal: true,
    ),

    // Bangles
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
      isBridal: true,
    ),

    // Rings
    JewelleryItem(
      id: 'mughal-emerald-ring',
      name: 'Darbar Emerald Ring',
      category: 'Rings',
      priceInr: 154000,
      priceLabel: '₹1,54,000',
      weightLabel: '12.4 g',
      hallmark: '18K GOLD',
      origin: 'Delhi & Agra',
      craftTechnique: 'Mughal Table-Cut Setting',
      description:
          'An octagonal emerald crown flanked by cabochon ruby shoulders echoing 18th-century imperial court rings.',
      imageAsset: 'assets/images/jewellery/mughal_ring.jpg',
      isRecommended: true,
      recommendationTag: 'Collector Piece',
    ),

    // Anklets
    JewelleryItem(
      id: 'royal-payal',
      name: 'Kesar Heirloom Anklet',
      category: 'Anklets',
      priceInr: 86500,
      priceLabel: '₹86,500',
      weightLabel: '64.0 g',
      hallmark: '22K WASH',
      origin: 'Rajasthan',
      craftTechnique: 'Sculpted Floral Repoussé',
      description:
          'A bold ceremonial anklet cast in silver with warm heritage gold wash and hand-chased lotus finials.',
      imageAsset: 'assets/images/jewellery/gold_anklet.jpg',
    ),

    // Nose Rings
    JewelleryItem(
      id: 'mayur-nath',
      name: 'Mayur Bridal Nath',
      category: 'Nose Rings',
      priceInr: 72000,
      priceLabel: '₹72,000',
      weightLabel: '9.8 g',
      hallmark: '22K BIS',
      origin: 'Northern India',
      craftTechnique: 'Peacock Enamel & Pearl',
      description:
          'An intricate circular nath uniting ruby-eyed peacock motifs, uncut Polki diamonds, and cascading seed pearl drops.',
      imageAsset: 'assets/images/jewellery/nath_nose_ring.jpg',
      isBridal: true,
    ),

    // Maang Tikka
    JewelleryItem(
      id: 'jhela-maang-tikka',
      name: 'Shahi Jhela Tikka',
      category: 'Maang Tikka',
      priceInr: 138000,
      priceLabel: '₹1,38,000',
      weightLabel: '22.6 g',
      hallmark: '22K BIS',
      origin: 'North India',
      craftTechnique: 'Cascading Gold Granulation',
      description:
          'A regal forehead ornament draped in shimmering gold bead strands leading into delicately fringed temple jhumkas.',
      imageAsset: 'assets/images/jewellery/maang_tikka.jpg',
      isBridal: true,
    ),

    // Waist Belts
    JewelleryItem(
      id: 'rajput-kamarbandh',
      name: 'Riyasat Kamarbandh',
      category: 'Waist Belts',
      priceInr: 196000,
      priceLabel: '₹1,96,000',
      weightLabel: '88.5 g',
      hallmark: 'HERITAGE',
      origin: 'Rajasthan & Deccan',
      craftTechnique: 'Articulated Chain Links',
      description:
          'An antique ceremonial waist belt featuring engraved rectangular panels woven between supple multi-strand chains.',
      imageAsset: 'assets/images/jewellery/waist_belt.jpg',
      isBridal: true,
    ),

    // Bridal Jewellery exclusives
    JewelleryItem(
      id: 'arya-bridal-choker',
      name: 'Arya Enamel Choker',
      category: 'Bridal Jewellery',
      priceInr: 495000,
      priceLabel: '₹4,95,000',
      weightLabel: '58.4 g',
      hallmark: '22K BIS',
      origin: 'Jaipur, Rajasthan',
      craftTechnique: 'Peacock Meenakari & Pearl',
      description:
          'A museum-worthy 19th-century inspired bridal choker with crimson floral enamel, emerald trims, and lush pearl fringe.',
      imageAsset: 'assets/images/onboarding/traditional.jpg',
      isBridal: true,
      isRecommended: true,
      recommendationTag: 'Bridal Icon',
    ),
    JewelleryItem(
      id: 'thanjavur-bridal-haar',
      name: 'Thanjavur Royal Set',
      category: 'Bridal Jewellery',
      priceInr: 540000,
      priceLabel: '₹5,40,000',
      weightLabel: '66.2 g',
      hallmark: '22K BIS',
      origin: 'Thanjavur, Tamil Nadu',
      craftTechnique: 'Ruby Cabochon & Pearl Cord',
      description:
          'A multi-strand pearl heirloom suspending an ornate ruby-studded gold pendant ringed with gleaming golden bells.',
      imageAsset: 'assets/images/onboarding/heritage.jpg',
      isBridal: true,
    ),
  ];

  static const List<JewelleryCollection> trendingCollections =
      <JewelleryCollection>[
    JewelleryCollection(
      id: 'royal-polki',
      title: 'The Royal Polki Edit',
      subtitle: 'Uncut brilliance in warm ivory gold',
      categoryName: 'Necklaces',
      pieceCount: 4,
      imageAsset: 'assets/images/jewellery/kundan_necklace.jpg',
      badge: 'TRENDING',
    ),
    JewelleryCollection(
      id: 'temple-archive',
      title: 'Royal Bridal Trousseau',
      subtitle: 'Museum-inspired wedding heirlooms',
      categoryName: 'Bridal Jewellery',
      pieceCount: 9,
      imageAsset: 'assets/images/onboarding/heritage.jpg',
      badge: 'HERITAGE',
    ),
    JewelleryCollection(
      id: 'festive-kadas',
      title: 'Ornate Maang Tikka',
      subtitle: 'Graceful golden forehead ornaments',
      categoryName: 'Maang Tikka',
      pieceCount: 1,
      imageAsset: 'assets/images/jewellery/maang_tikka.jpg',
      badge: 'NEW EDIT',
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

  /// Returns all items belonging to a specific category (Bridal Jewellery
  /// includes every bridal-tagged creation across the maison).
  static List<JewelleryItem> itemsForCategory(String categoryName) {
    if (categoryName == 'All') return items;
    if (categoryName == 'Bridal Jewellery') {
      return items.where((i) => i.isBridal || i.category == categoryName).toList();
    }
    return items.where((i) => i.category == categoryName).toList();
  }

  /// Finds a [JewelleryCategory] by exact display name.
  static JewelleryCategory? findCategoryByName(String name) {
    for (final cat in categories) {
      if (cat.name == name) return cat;
    }
    return null;
  }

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
