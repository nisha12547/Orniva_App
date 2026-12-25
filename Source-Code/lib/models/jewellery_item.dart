import 'package:material_ui/material_ui.dart';

/// Immutable representation of a curated **ORNIVA** jewellery piece.
///
/// Contains accurate origin, region, material, history, cultural significance,
/// traditional uses, and interesting facts — stored 100% offline.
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
    required this.region,
    required this.material,
    required this.craftTechnique,
    required this.description,
    required this.history,
    required this.culturalSignificance,
    required this.traditionalUses,
    required this.interestingFacts,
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
  final String region;
  final String material;
  final String craftTechnique;
  final String description;
  final String history;
  final String culturalSignificance;
  final List<String> traditionalUses;
  final List<String> interestingFacts;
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

/// Daily fine-jewellery heritage fact shown on the Home screen and in the
/// dedicated Jewellery Facts archive.
@immutable
class JewelleryFact {
  const JewelleryFact({
    required this.title,
    required this.body,
    required this.origin,
    required this.tag,
    this.id = '',
    this.category = 'History',
    this.imageAsset,
    this.sourceNote = 'ORNIVA Heritage Archive',
  });

  final String id;
  final String title;
  final String body;
  final String origin;
  final String tag;
  final String category;
  final String? imageAsset;
  final String sourceNote;

  String get stableId => id.isNotEmpty
      ? id
      : title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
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
    // ── Necklaces ─────────────────────────────────────────────────────────────
    JewelleryItem(
      id: 'maharani-haar',
      name: 'Maharani Kundan Haar',
      category: 'Necklaces',
      priceInr: 345000,
      priceLabel: '₹3,45,000',
      weightLabel: '42.6 g',
      hallmark: '22K BIS',
      origin: 'Jaipur, Rajasthan (Mughal-Rajput Tradition)',
      region: 'North-West India',
      material: '22K Gold, Kundan Foil, Uncut Polki Diamonds, Natural Pearls, Emerald Drop',
      craftTechnique: 'Kundan & Uncut Polki',
      description:
          'A regal bridal choker meticulously framed in 22K gold foil with hand-strung ivory pearls and a luminous emerald drop.',
      history:
          'Kundan setting flourished in the royal courts of Rajasthan and Gujarat between the 16th and 19th centuries, blending Mughal gemstone opulence with indigenous goldsmithing. Master artisans perfected the art of inserting flat-cut diamonds into hollow gold collets without prongs.',
      culturalSignificance:
          'Traditionally regarded as an emblem of royal grace, prosperity, and marital blessing, a Kundan choker with pearl strands anchors the bridal silhouette and is passed down across generations as a family heirloom.',
      traditionalUses: <String>[
        'Wedding Pheras',
        'Sangeet & Reception',
        'Diwali Galas',
        'Family Heirlooms',
      ],
      interestingFacts: <String>[
        'The word "Kundan" refers to hyper-pure molten 24K gold foil pressed between each stone and its frame to form an atomic bond.',
        'Natural pearls strung along the lower border soften the metallic gleam against candlelight and silk bridal drapes.',
        'Emerald drops were historically prized by Mughal emperors as symbols of renewal, harmony, and enduring fortune.',
      ],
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
      origin: 'Coimbatore, Tamil Nadu (South Indian Temple Tradition)',
      region: 'South India',
      material: '22K Antique Gold, Hand-Struck Lakshmi Coin Pendants, Gold Beads',
      craftTechnique: 'Lakshmi Coin Nakshi',
      description:
          'An heirloom temple necklace showcasing hand-sculpted Lakshmi coin motifs linked across warm 22K antique gold beads.',
      history:
          'Inspired by Chola and Pandya temple sculpture, sacred coin necklaces—known locally as Kasumala or Lakshmi Haar—originated as ceremonial adornments offered to deities in South Indian temples before becoming treasured bridal ornaments.',
      culturalSignificance:
          'Goddess Lakshmi embodies wealth, abundance, and auspicious beginnings. Wearing her likeness near the heart invokes divine protection and generational well-being during life milestones.',
      traditionalUses: <String>[
        'Muhurtham Ceremonies',
        'Bharatanatyam Recitals',
        'Pongal & Navaratri',
        'Blessing Rituals',
      ],
      interestingFacts: <String>[
        'Each embossed coin requires individual die-striking and hand-chasing to sharpen the lotus throne and petal relief.',
        'Traditional temple necklaces balance deep relief motifs with flexible beaded chains so substantial gold weight rests comfortably.',
      ],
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
      origin: 'Bikaner, Rajasthan (18th Century Mughal Court)',
      region: 'Rajasthan, North-West India',
      material: '22K Gold, Uncut Diamonds, Seed Pearls, Polychrome Meenakari Enamel',
      craftTechnique: 'Reversible Meenakari & Polki',
      description:
          'Inspired by 18th-century Bikaner court jewellery, uniting luminous uncut Polki facets with hidden hand-painted Meenakari enamel.',
      history:
          'The rigid crescent torque known as a Hansli originated from ancient collar ornaments across Rajasthan and Madhya Pradesh and reached extraordinary refinement in 18th-century Mughal workshops featuring hinged clasps and enamelled backs.',
      culturalSignificance:
          'A Hansli frames the collarbone like a protective golden halo, uniting bold sculptural authority with intimate artistry meant to be admired closely by the wearer.',
      traditionalUses: <String>[
        'Royal Weddings',
        'Heritage Portraits',
        'Festive Gatherings',
        'Collector Showcases',
      ],
      interestingFacts: <String>[
        'Many royal Hanslis are fully reversible: the underside carries vibrant floral Meenakari enamel fired layer by layer in a kiln.',
        'Hinged concealed pins allow the rigid crescent collar to open smoothly without bending the enamel.',
      ],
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
      origin: 'Tamil Nadu (Late 19th–Early 20th Century)',
      region: 'South India',
      material: '22K Gold, Red Semiprecious Cabochon Accents, Woven Gold Links',
      craftTechnique: 'Mullai Mottu Gold Craft',
      description:
          'An iconic jasmine-bud collar radiating golden petals accented by fine crimson stones in timeless South Indian tradition.',
      history:
          'Known traditionally as Mullai Mottu Malai, this celebrated South Indian design emerged in the late 19th century as a poetic gold interpretation of fresh jasmine garlands woven for weddings and temple festivals.',
      culturalSignificance:
          'Jasmine symbolizes purity, devotion, and fragrant joy in South Indian culture. Rendering delicate buds in eternal gold preserves the fleeting beauty of ceremonial blossoms forever.',
      traditionalUses: <String>[
        'Bridal Silk Pairing',
        'Temple Festivals',
        'Engagement Ceremonies',
        'Classical Performances',
      ],
      interestingFacts: <String>[
        'Each tapered jasmine bud is formed hollow in thin gold sheet to achieve bold visual volume without excessive weight.',
        'Crimson stones tucked between the radiating buds echo the auspicious palette of vermilion and turmeric.',
      ],
      imageAsset: 'assets/images/jewellery/jasmine_necklace.jpg',
      isBridal: true,
    ),

    // ── Earrings ──────────────────────────────────────────────────────────────
    JewelleryItem(
      id: 'zoya-jhumkas',
      name: 'Dogri Gold Jhumkas',
      category: 'Earrings',
      priceInr: 118500,
      priceLabel: '₹1,18,500',
      weightLabel: '18.2 g',
      hallmark: '22K BIS',
      origin: 'Jammu (Dogra Cultural Heritage)',
      region: 'Jammu & Northern Foothills',
      material: '22K Gold, Ruby Accents, Seed Pearl Drops, Filigree Wirework',
      craftTechnique: 'Handcrafted Filigree Jhumka',
      description:
          'Traditional bell-shaped gold jhumkas with delicate ruby accents and dainty pearl droplets rooted in Dogra heritage.',
      history:
          'Bell-shaped jhumkas evolved from Chola temple sculptures into beloved northern ornaments across Jammu, Punjab, and Rajasthan. Dogra karigars distinguish their pieces through airy floral tops and softly chiming pearl fringes.',
      culturalSignificance:
          'Jhumkas frame the face with gentle rhythmic motion, symbolizing festive joy, hospitality, and regional cultural identity handed from mothers to daughters.',
      traditionalUses: <String>[
        'Wedding Festivities',
        'Lohri & Karwa Chauth',
        'Cultural Celebrations',
        'Festive Daywear',
      ],
      interestingFacts: <String>[
        'The Hindi word "jhumka" derives from the swinging movement of a bell, echoed by the tiny pearl clusters along the rim.',
        'Openwork floral filigree reduces drag on the earlobe while allowing sunlight to shimmer through the gold dome.',
      ],
      imageAsset: 'assets/images/jewellery/gold_jhumka.jpg',
      isFeatured: true,
      isRecommended: true,
      recommendationTag: 'Trending Now',
      isBridal: true,
    ),

    // ── Bangles ───────────────────────────────────────────────────────────────
    JewelleryItem(
      id: 'kaveri-kadas',
      name: 'Kaveri 916 Bangles',
      category: 'Bangles',
      priceInr: 224000,
      priceLabel: '₹2,24,000',
      weightLabel: '28.5 g',
      hallmark: '22K BIS',
      origin: 'South India (916 Hallmarked Tradition)',
      region: 'South India',
      material: '22K BIS 916 Hallmarked Gold, Diamond-Cut Surface Facets',
      craftTechnique: 'Carved 916 Gold Finish',
      description:
          'A radiant stack of hallmarked 22K gold bangles sculpted with rhythmic floral filigree for festive poise and everyday warmth.',
      history:
          'Bangles have adorned Indian wrists since the Indus Valley Civilization over 4,000 years ago, evolving from terracotta and shell hoops into meticulously diamond-cut 22K gold stacks crafted across Kerala and Tamil Nadu.',
      culturalSignificance:
          'In Indian custom, gold bangles represent auspicious continuity, warmth, and marital grace—their soft metallic chime announcing presence during celebrations and household rituals.',
      traditionalUses: <String>[
        'Daily Gold Wear',
        'Bridal Chooda Stacks',
        'Akshaya Tritiya',
        'Milestone Gifting',
      ],
      interestingFacts: <String>[
        'The stamp "916" certifies 91.6% pure gold content (22 parts gold to 2 parts strengthening alloy for durability).',
        'Diamond-cutting tools carve crisp geometric facets that reflect light without adding extra gemstones.',
      ],
      imageAsset: 'assets/images/jewellery/antique_bangle.jpg',
      isRecommended: true,
      recommendationTag: 'Editor Choice',
      isBridal: true,
    ),

    // ── Rings ─────────────────────────────────────────────────────────────────
    JewelleryItem(
      id: 'mughal-emerald-ring',
      name: 'Darbar Emerald Ring',
      category: 'Rings',
      priceInr: 154000,
      priceLabel: '₹1,54,000',
      weightLabel: '12.4 g',
      hallmark: '18K GOLD',
      origin: 'Delhi & Agra (18th Century Mughal Court)',
      region: 'North India',
      material: 'High-Karat Gold, Octagonal Emerald, Cabochon Ruby Shoulders',
      craftTechnique: 'Mughal Table-Cut Setting',
      description:
          'An octagonal emerald crown flanked by cabochon ruby shoulders echoing 18th-century imperial court rings.',
      history:
          'Mughal emperors amassed prized emeralds from the Americas via maritime trade routes, commissioning imperial lapidaries to shape calm octagonal stones framed in warm gold bands accented with vibrant rubies.',
      culturalSignificance:
          'Emerald-and-ruby rings were treasured as personal talismans signifying wisdom, eloquence, vitality, and sovereign elegance in historic Indian courts.',
      traditionalUses: <String>[
        'Engagement Keepsakes',
        'Formal Eveningwear',
        'Heirloom Gifting',
        'Astrological Wear',
      ],
      interestingFacts: <String>[
        'Octagonal bezel cuts protect brittle emerald corners while magnifying deep velvety green saturation.',
        'Pairing cool emerald green with warm ruby shoulders was a signature chromatic harmony of Mughal court jewels.',
      ],
      imageAsset: 'assets/images/jewellery/mughal_ring.jpg',
      isRecommended: true,
      recommendationTag: 'Collector Piece',
    ),

    // ── Anklets ───────────────────────────────────────────────────────────────
    JewelleryItem(
      id: 'royal-payal',
      name: 'Kesar Heirloom Anklet',
      category: 'Anklets',
      priceInr: 86500,
      priceLabel: '₹86,500',
      weightLabel: '64.0 g',
      hallmark: '22K WASH',
      origin: 'Rajasthan (19th Century Ceremonial Craft)',
      region: 'Western & Northern India',
      material: 'Sterling Silver Core with Traditional 22K Gold Wash, Repoussé Floral Relief',
      craftTechnique: 'Sculpted Floral Repoussé',
      description:
          'A bold ceremonial anklet cast in silver with warm heritage gold wash and hand-chased lotus finials.',
      history:
          'Heavy sculpted anklets—known as Kada Payal or Toda—were crafted across 19th-century Rajasthan, Gujarat, and Odisha using thick silver cores finished with rich gold wash to honor traditional reverence for feet.',
      culturalSignificance:
          'In many Indian traditions, gold is reserved above the waist while silver grounds energy at the feet; gold-washed anklets gracefully bridge both customs during bridal blessings.',
      traditionalUses: <String>[
        'Bridal Entrance Rituals',
        'Griha Pravesh',
        'Folk & Classical Dance',
        'Festival Processions',
      ],
      interestingFacts: <String>[
        'Conical hollow terminals interlock with a removable screw pin, allowing solid weight to wrap securely around the ankle.',
        'Repoussé artisans hammer the silver from the inside outward to raise crisp floral vines without casting seams.',
      ],
      imageAsset: 'assets/images/jewellery/gold_anklet.jpg',
    ),

    // ── Nose Rings ────────────────────────────────────────────────────────────
    JewelleryItem(
      id: 'mayur-nath',
      name: 'Mayur Bridal Nath',
      category: 'Nose Rings',
      priceInr: 72000,
      priceLabel: '₹72,000',
      weightLabel: '9.8 g',
      hallmark: '22K BIS',
      origin: 'Northern India (Early 20th Century Heritage)',
      region: 'North India & Himalayan Belt',
      material: '22K Gold, Uncut Diamonds, Rubies, Emeralds, Natural Pearls, Enamel',
      craftTechnique: 'Peacock Enamel & Pearl',
      description:
          'An intricate circular nath uniting ruby-eyed peacock motifs, uncut Polki diamonds, and cascading seed pearl drops.',
      history:
          'Elaborate bridal naths became iconic across Rajput, Garhwali, Maharashtrian, and Mughal traditions from the 16th century onward, evolving into miniature canvases for peacock motifs and delicate enamel.',
      culturalSignificance:
          'Worn prominently during weddings, the nath marks a bride’s transition into auspicious married life and honors the sacred peacock motif of beauty, grace, and rain-blessed abundance.',
      traditionalUses: <String>[
        'Wedding Ceremonies',
        'Bridal Portraits',
        'Karwa Chauth',
        'Regional Cultural Wear',
      ],
      interestingFacts: <String>[
        'Larger ceremonial naths include a delicate pearl or gold chain (sahara) that pins to the hair to eliminate weight pull.',
        'Peacock enamel details appear even along the inner arc visible only to the wearer in a mirror.',
      ],
      imageAsset: 'assets/images/jewellery/nath_nose_ring.jpg',
      isBridal: true,
    ),

    // ── Maang Tikka ───────────────────────────────────────────────────────────
    JewelleryItem(
      id: 'jhela-maang-tikka',
      name: 'Shahi Jhela Tikka',
      category: 'Maang Tikka',
      priceInr: 138000,
      priceLabel: '₹1,38,000',
      weightLabel: '22.6 g',
      hallmark: '22K BIS',
      origin: 'North India (Metropolitan Museum Archive Tradition)',
      region: 'North India',
      material: '22K Gold, Uncut Diamond Crown, Hand-Strung Gold Bead Strands, Jhumka Drops',
      craftTechnique: 'Cascading Gold Granulation',
      description:
          'A regal forehead ornament draped in shimmering gold bead strands leading into delicately fringed temple jhumkas.',
      history:
          'Known historically as a Jhela or Mathapatti, multi-strand head ornaments evolved from ancient forehead jewels worn by noblewomen to frame hair partings with symmetric golden drapery.',
      culturalSignificance:
          'Resting near the ajna (third eye) chakra, the maang tikka honors clarity, calm wisdom, and auspicious union between bride and groom.',
      traditionalUses: <String>[
        'Bridal Hair Styling',
        'Roka & Engagement',
        'Sangeet Evenings',
        'Traditional Festivals',
      ],
      interestingFacts: <String>[
        'The side strands cascade gently over the temples into miniature jhumka bells, visually framing cheekbones without heavy earlobes.',
        'Hundreds of tiny hollow gold beads are individually linked so the drape moves fluidly like liquid fabric.',
      ],
      imageAsset: 'assets/images/jewellery/maang_tikka.jpg',
      isBridal: true,
    ),

    // ── Waist Belts ───────────────────────────────────────────────────────────
    JewelleryItem(
      id: 'rajput-kamarbandh',
      name: 'Riyasat Kamarbandh',
      category: 'Waist Belts',
      priceInr: 196000,
      priceLabel: '₹1,96,000',
      weightLabel: '88.5 g',
      hallmark: 'HERITAGE',
      origin: 'India (Antique Ceremonial Belt Tradition)',
      region: 'Deccan & Rajasthan',
      material: 'Antique Metal Alloy, Engraved Floral Panels, Multi-Strand Linked Chains',
      craftTechnique: 'Articulated Chain Links',
      description:
          'An antique ceremonial waist belt featuring engraved rectangular panels woven between supple multi-strand chains.',
      history:
          'From ancient Mauryan and Gupta sculptures to royal courts of Rajasthan and the Deccan, ornate waist belts—called Kamarbandh or Oddiyanam—have anchored ceremonial textiles for over two millennia.',
      culturalSignificance:
          'Practical yet regal, a kamarbandh secures heavy heirloom sarees and lehengas during celebrations while symbolizing poise, dignity, and prosperity.',
      traditionalUses: <String>[
        'Bridal Saree Draping',
        'Classical Dance Attire',
        'Royal Ceremonies',
        'Heritage Displays',
      ],
      interestingFacts: <String>[
        'Articulated hinge bars connect rigid chased panels with flexible woven chains so the belt contours naturally to motion.',
        'The ornate central clasp traditionally carries the most intricate floral relief as the focal point at the waist.',
      ],
      imageAsset: 'assets/images/jewellery/waist_belt.jpg',
      isBridal: true,
    ),

    // ── Bridal Jewellery exclusives ───────────────────────────────────────────
    JewelleryItem(
      id: 'arya-bridal-choker',
      name: 'Arya Enamel Choker',
      category: 'Bridal Jewellery',
      priceInr: 495000,
      priceLabel: '₹4,95,000',
      weightLabel: '58.4 g',
      hallmark: '22K BIS',
      origin: 'Jaipur, Rajasthan (19th Century Arya Tradition)',
      region: 'North-West India',
      material: '22K Gold, Rubies, Emeralds, Clear Stones, Seed Pearls, Polychrome Enamel',
      craftTechnique: 'Peacock Meenakari & Pearl',
      description:
          'A museum-worthy 19th-century inspired bridal choker with crimson floral enamel, emerald trims, and lush pearl fringe.',
      history:
          'Modeled after 19th-century Indian museum examples of Arya chokers, this design showcases the pinnacle of Jaipur’s enamel workshops, where paired peacocks dance amid crimson blossoms framed in seed pearl tassels.',
      culturalSignificance:
          'Peacocks facing one another celebrate eternal devotion and harmony, making this richly enamelled collar an unforgettable centerpiece for heirloom bridal trousseaus.',
      traditionalUses: <String>[
        'Wedding Trousseau',
        'Bridal Reception',
        'Anniversary Keepsake',
        'Heirloom Archive',
      ],
      interestingFacts: <String>[
        'Each enamel color requires a separate kiln firing sequenced from hardest-melting white to delicate ruby red.',
        'Tasseled pearl fringes are hand-knotted onto fine gold wires to create cascading shimmer with every turn.',
      ],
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
      origin: 'Thanjavur, Tamil Nadu (1800s Royal Archive)',
      region: 'South India',
      material: '22K Gold, Multi-Strand Natural Pearls, Rubies, Diamonds, Emeralds',
      craftTechnique: 'Ruby Cabochon & Pearl Cord',
      description:
          'A multi-strand pearl heirloom suspending an ornate ruby-studded gold pendant ringed with gleaming golden bells.',
      history:
          'Crafted in the celebrated heritage style of 19th-century Thanjavur—once the artistic seat of Chola and Nayak patronage—this regal necklace pairs luminous multi-strand pearls with richly set crimson cabochons.',
      culturalSignificance:
          'Golden spheres suspended along the lower pendant recall auspicious temple bells, symbolizing sacred blessings, rhythmic celebration, and enduring lineage.',
      traditionalUses: <String>[
        'South Indian Weddings',
        'Kanjeevaram Silk Styling',
        'Milestone Celebrations',
        'Family Collections',
      ],
      interestingFacts: <String>[
        'Square gold spacer stations set with rubies and emeralds keep the parallel pearl strands evenly draped across the neckline.',
        'South Indian ruby setting traditionally places glowing cabochon stones close together to achieve a rich velvet carpet effect.',
      ],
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
      id: 'fact-polki-glow',
      title: 'Why Polki Glows Softly',
      body:
          'Unlike modern faceted diamonds, uncut Polki diamonds retain their natural flat cleavage, catching candlelight with a warm, velvety radiance treasured by Rajput royalty.',
      origin: 'Rajasthan • 16th Century',
      tag: 'GEM LORE',
      category: 'Materials',
      imageAsset: 'assets/images/jewellery/kundan_necklace.jpg',
      sourceNote: 'Mughal-Rajput Gemological Tradition',
    ),
    JewelleryFact(
      id: 'fact-kundan-foil',
      title: 'The Secret of Kundan Foil',
      body:
          'Traditional Kundan sets stones without prongs by hand-burnishing hyper-pure 24K gold foil between each gem and its frame until both fuse seamlessly.',
      origin: 'Jaipur & Bikaner',
      tag: 'CRAFTSMANSHIP',
      category: 'Craftsmanship',
      imageAsset: 'assets/images/jewellery/hansli_choker.jpg',
      sourceNote: 'Rajasthani Jadau Guild Records',
    ),
    JewelleryFact(
      id: 'fact-bis-916',
      title: 'What BIS 916 Guarantees',
      body:
          'The 916 hallmark verifies 91.6% pure gold — 22 karats — paired with a unique 6-digit HUID laser code so every heirloom piece stays authentically traceable.',
      origin: 'Indian Hallmark Standard',
      tag: 'PURITY GUIDE',
      category: 'Materials',
      imageAsset: 'assets/images/jewellery/antique_bangle.jpg',
      sourceNote: 'Bureau of Indian Standards (BIS)',
    ),
    JewelleryFact(
      id: 'fact-hidden-meenakari',
      title: 'Hidden Meenakari Artistry',
      body:
          'Master karigars often enamel the reverse side of bridal necklaces in jewel-toned Meenakari, making the hidden craftsmanship as poetic as the front.',
      origin: 'Varanasi & Jaipur',
      tag: 'HERITAGE NOTE',
      category: 'History',
      imageAsset: 'assets/images/onboarding/traditional.jpg',
      sourceNote: 'Historical Court Enamel Archives',
    ),
    JewelleryFact(
      id: 'fact-kasumala-coins',
      title: 'Temple Gold Coin Garlands',
      body:
          'South Indian Kasumala necklaces overlap hand-struck gold coins depicting Goddess Lakshmi, historically presented as offerings in Chola and Pandya temples.',
      origin: 'Tamil Nadu & Kerala',
      tag: 'TEMPLE HERITAGE',
      category: 'Cultural Significance',
      imageAsset: 'assets/images/jewellery/temple_lakshmi.jpg',
      sourceNote: 'South Indian Temple Relief Tradition',
    ),
    JewelleryFact(
      id: 'fact-shakha-pola',
      title: 'Bengal’s Auspicious Shakha-Pola',
      body:
          'Paired white conch-shell Shakha bangles and crimson Pola bangles mark a Bengali bride’s marital blessing, uniting maritime purity with vibrant ceremonial colour.',
      origin: 'West Bengal',
      tag: 'BRIDAL SYMBOLISM',
      category: 'Cultural Significance',
      imageAsset: 'assets/images/onboarding/heritage.jpg',
      sourceNote: 'Eastern India Cultural Archive',
    ),
    JewelleryFact(
      id: 'fact-jhumka-origins',
      title: 'The Bell Architecture of Jhumkas',
      body:
          'Derived from Chola temple sculptures, suspended dome Jhumkas evolved across Mughal and Dogri courts to sway musically with every movement.',
      origin: 'Tamil Nadu & Jammu',
      tag: 'DESIGN HISTORY',
      category: 'History',
      imageAsset: 'assets/images/jewellery/gold_jhumka.jpg',
      sourceNote: 'Indian Ornament Lineage Notes',
    ),
    JewelleryFact(
      id: 'fact-nath-tradition',
      title: 'Royal Crescent Bridal Naths',
      body:
          'First popularized in 16th-century royal courts, the pearl-framed bridal Nath became a cherished emblem of regional identity from Garhwal to Maharashtra.',
      origin: 'Garhwal & Maharashtra',
      tag: 'REGIONAL ICON',
      category: 'Cultural Significance',
      imageAsset: 'assets/images/jewellery/nath_nose_ring.jpg',
      sourceNote: 'Regional Bridal Craft Survey',
    ),
    JewelleryFact(
      id: 'fact-mughal-emeralds',
      title: 'Mughal Love for Cabochon Emeralds',
      body:
          'Mughal emperors prized un-faceted cabochon emeralds carved with florals and inscriptions as symbols of paradise, renewal, and tranquil authority.',
      origin: 'Delhi & Agra • 17th Century',
      tag: 'GEM LORE',
      category: 'History',
      imageAsset: 'assets/images/jewellery/mughal_ring.jpg',
      sourceNote: 'Imperial Treasury Catalogues',
    ),
    JewelleryFact(
      id: 'fact-maang-tikka-chakra',
      title: 'Meaning of the Maang Tikka',
      body:
          'Resting over the centre of the forehead — traditionally linked to the Ajna chakra — the Maang Tikka symbolizes intuition, grace, and equilibrium.',
      origin: 'Pan-India Bridal Tradition',
      tag: 'SYMBOLISM',
      category: 'Cultural Significance',
      imageAsset: 'assets/images/jewellery/maang_tikka.jpg',
      sourceNote: 'Classical Indian Adornment Texts',
    ),
    JewelleryFact(
      id: 'fact-kamarbandh-drape',
      title: 'Sculpted Utility of the Kamarbandh',
      body:
          'Beyond ornament, articulated waist belts historically anchored silk bridal pleats cleanly while balancing movement during temple rituals and classical dance.',
      origin: 'South India & Rajasthan',
      tag: 'CRAFTSMANSHIP',
      category: 'Craftsmanship',
      imageAsset: 'assets/images/jewellery/waist_belt.jpg',
      sourceNote: 'Classical Dance Costume Archive',
    ),
    JewelleryFact(
      id: 'fact-payal-chime',
      title: 'Rhythmic Ghungroos on Payals',
      body:
          'Tiny hollow silver and gold ankle bells (ghungroos) are cast with a minuscule pebble inside so each step carries a gentle, celebratory melody.',
      origin: 'Rajasthan & Odisha',
      tag: 'CRAFT NOTE',
      category: 'Materials',
      imageAsset: 'assets/images/jewellery/gold_anklet.jpg',
      sourceNote: 'Traditional Metalsmith Archive',
    ),
  ];

  /// Returns all items belonging to a specific category.
  static List<JewelleryItem> itemsForCategory(String categoryName) {
    if (categoryName == 'All') return items;
    if (categoryName == 'Bridal Jewellery') {
      return items.where((i) => i.isBridal || i.category == categoryName).toList();
    }
    return items.where((i) => i.category == categoryName).toList();
  }

  /// Complementary ornaments from *other* categories to pair into an ensemble.
  static List<JewelleryItem> relatedJewelleryFor(JewelleryItem item) {
    return items
        .where((other) => other.id != item.id && other.category != item.category)
        .where((other) => !item.isBridal || other.isBridal)
        .take(5)
        .toList();
  }

  /// Stylistically similar creations sharing category, region, or bridal tier.
  static List<JewelleryItem> similarDesignsFor(JewelleryItem item) {
    final sameCategory = items
        .where((other) => other.id != item.id && other.category == item.category)
        .toList();
    if (sameCategory.length >= 2) {
      return sameCategory.take(4).toList();
    }
    final extras = items.where(
      (other) =>
          other.id != item.id &&
          other.category != item.category &&
          (other.region == item.region || other.hallmark == item.hallmark),
    );
    return <JewelleryItem>[...sameCategory, ...extras].take(4).toList();
  }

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
