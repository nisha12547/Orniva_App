import 'package:material_ui/material_ui.dart';

import 'jewellery_item.dart';

/// Describes a traditional ornament indigenous to an Indian state/region.
@immutable
class RegionalOrnament {
  const RegionalOrnament({
    required this.name,
    required this.technique,
    required this.description,
    required this.imageAsset,
  });

  final String name;
  final String technique;
  final String description;
  final String imageAsset;
}

/// Accurate regional heritage profile for an Indian state.
@immutable
class IndianStateHeritage {
  const IndianStateHeritage({
    required this.id,
    required this.stateName,
    required this.zone,
    required this.motto,
    required this.primaryCraft,
    required this.summary,
    required this.history,
    required this.heroAsset,
    required this.signatureOrnaments,
    required this.catalogueItemIds,
  });

  final String id;
  final String stateName;
  final String zone;
  final String motto;
  final String primaryCraft;
  final String summary;
  final String history;
  final String heroAsset;
  final List<RegionalOrnament> signatureOrnaments;
  final List<String> catalogueItemIds;

  List<JewelleryItem> get matchingCatalogueItems => catalogueItemIds
      .map(OrnivaCatalogue.findById)
      .whereType<JewelleryItem>()
      .toList();
}

/// Curated offline heritage explorer covering 10 iconic Indian jewellery states
/// using only genuine, licensed Wikimedia Commons / museum photographs.
abstract final class OrnivaRegionalHeritage {
  static const List<String> zones = <String>[
    'All',
    'South',
    'West',
    'North',
    'East',
  ];

  static const List<IndianStateHeritage> states = <IndianStateHeritage>[
    IndianStateHeritage(
      id: 'tamil-nadu',
      stateName: 'Tamil Nadu',
      zone: 'South',
      motto: 'Sacred Temple Gold',
      primaryCraft: 'Temple Nakshi & Kemp Setting',
      summary:
          'Home to Kasumala coin haars, Mullai Mottu jasmine collars, and sculpted Lakshmi temple gold rooted in Chola artistry.',
      history:
          'Temple jewellery evolved across Thanjavur, Madurai, and Coimbatore as divine offerings adorning deities during the Chola and Pandya eras. Richly embossed 22K motifs paired with glowing red cabochon Kemp stones remain indispensable to Kanjeevaram bridal trousseaus and classical Bharatanatyam.',
      heroAsset: 'assets/images/onboarding/heritage.jpg',
      signatureOrnaments: <RegionalOrnament>[
        RegionalOrnament(
          name: 'Lakshmi Kasumala',
          technique: 'Die-Struck Coin Relief',
          description:
              'Overlapping gold coins bearing seated Goddess Lakshmi motifs strung into an auspicious collar.',
          imageAsset: 'assets/images/jewellery/temple_lakshmi.jpg',
        ),
        RegionalOrnament(
          name: 'Mullai Mottu Malai',
          technique: 'Hollow Gold Bud Forming',
          description:
              'Radiating tapered jasmine buds finished with crimson stones honoring ceremonial flower garlands.',
          imageAsset: 'assets/images/jewellery/jasmine_necklace.jpg',
        ),
        RegionalOrnament(
          name: 'Thanjavur Cabochon Haar',
          technique: 'Multi-Strand Pearl & Ruby',
          description:
              'Parallel natural pearl strands suspending a ruby-set gold pendant edged with golden spheres.',
          imageAsset: 'assets/images/onboarding/heritage.jpg',
        ),
      ],
      catalogueItemIds: <String>[
        'devika-temple-set',
        'rajwada-choker',
        'thanjavur-bridal-haar',
      ],
    ),
    IndianStateHeritage(
      id: 'kerala',
      stateName: 'Kerala',
      zone: 'South',
      motto: 'Luminous 916 Tradition',
      primaryCraft: 'Diamond-Cut 22K Gold & Palakka',
      summary:
          'Celebrated for Kasu Mala, Palakka Mala, Nagapadam hoods, and diamond-cut 916 gold bangles prized for everyday warmth.',
      history:
          'Kerala’s coastal goldsmiths in Thrissur and Kozhikode perfected extraordinarily pure 22K jewellery paired with crisp ivory-and-gold Kasavu sarees. Motifs draw directly from tropical flora—mango buds (Manga Mala), cobra hoods (Nagapadam), and leaf-shaped Palakka enamels.',
      heroAsset: 'assets/images/jewellery/antique_bangle.jpg',
      signatureOrnaments: <RegionalOrnament>[
        RegionalOrnament(
          name: 'Thrissur 916 Bangles',
          technique: 'Geometric Diamond Cutting',
          description:
              'High-purity hallmarked gold bangles carved with light-catching facets for rhythmic daily elegance.',
          imageAsset: 'assets/images/jewellery/antique_bangle.jpg',
        ),
        RegionalOrnament(
          name: 'Kasumala Heritage Chain',
          technique: 'Layered Gold Coins',
          description:
              'Graceful coin necklaces reflecting Kerala’s ancient maritime spice-trade prosperity.',
          imageAsset: 'assets/images/jewellery/temple_lakshmi.jpg',
        ),
      ],
      catalogueItemIds: <String>['kaveri-kadas', 'devika-temple-set'],
    ),
    IndianStateHeritage(
      id: 'karnataka',
      stateName: 'Karnataka',
      zone: 'South',
      motto: 'Mysore & Coastal Splendour',
      primaryCraft: 'Kemp, Temple Gold & Kasina Sara',
      summary:
          'Blends regal Mysore court aesthetics, deep red Kemp necklaces, Jomale beadwork, and antique temple bangles.',
      history:
          'Under the patronage of the Wodeyar rulers of Mysore and Vijayanagara artisans, Karnataka developed refined coin chains (Kasina Sara), bold Lakshmi pendants, and pearl-framed temple sets complementing luminous Mysore silk sarees.',
      heroAsset: 'assets/images/jewellery/temple_lakshmi.jpg',
      signatureOrnaments: <RegionalOrnament>[
        RegionalOrnament(
          name: 'Kasina Sara',
          technique: 'Hand-Chased Coin Linking',
          description:
              'An auspicious gold coin necklace worn alongside silk sarees during weddings and Mysuru Dasara.',
          imageAsset: 'assets/images/jewellery/temple_lakshmi.jpg',
        ),
        RegionalOrnament(
          name: 'Carved Temple Kada',
          technique: 'Deep Embossed Gold',
          description:
              'Sculpted floral wrist bands finished in warm antique patina for bridal layering.',
          imageAsset: 'assets/images/jewellery/antique_bangle.jpg',
        ),
      ],
      catalogueItemIds: <String>['devika-temple-set', 'kaveri-kadas'],
    ),
    IndianStateHeritage(
      id: 'rajasthan',
      stateName: 'Rajasthan',
      zone: 'West',
      motto: 'Kundan, Polki & Meenakari',
      primaryCraft: 'Jadau Setting & Kiln Enamel',
      summary:
          'Cradle of Jaipur Kundan chokers, Bikaner reversible Hanslis, uncut Polki diamonds, bridal naths, and sculpted payals.',
      history:
          'Between the 16th and 19th centuries, Jaipur and Bikaner became India’s premier royal jewellery capitals. Master karigars united uncut Polki diamonds with hyper-pure 24K Kundan foil on the front and polychrome kiln-fired Meenakari enamel on the hidden reverse.',
      heroAsset: 'assets/images/jewellery/kundan_necklace.jpg',
      signatureOrnaments: <RegionalOrnament>[
        RegionalOrnament(
          name: 'Jaipur Kundan Choker',
          technique: '24K Foil Jadau Setting',
          description:
              'Uncut Polki diamonds fused into hollow gold collets edged with ivory seed pearls and emerald drops.',
          imageAsset: 'assets/images/jewellery/kundan_necklace.jpg',
        ),
        RegionalOrnament(
          name: 'Bikaner Mughal Hansli',
          technique: 'Reversible Meenakari',
          description:
              'Rigid hinged crescent collar showcasing polychrome floral enamel hidden along the reverse arc.',
          imageAsset: 'assets/images/jewellery/hansli_choker.jpg',
        ),
        RegionalOrnament(
          name: 'Arya Enamel Choker',
          technique: 'Peacock Meenakari Fringe',
          description:
              'Paired enamel peacocks amidst crimson flowers framed by hand-knotted pearl tassels.',
          imageAsset: 'assets/images/onboarding/traditional.jpg',
        ),
      ],
      catalogueItemIds: <String>[
        'maharani-haar',
        'noor-polki-pendant',
        'arya-bridal-choker',
        'royal-payal',
      ],
    ),
    IndianStateHeritage(
      id: 'gujarat',
      stateName: 'Gujarat',
      zone: 'West',
      motto: 'Pachchikam & Festive Silver',
      primaryCraft: 'Kutch Silverwork & Gold Repoussé',
      summary:
          'Known for sculptural Toda anklets, antique gold bangles, delicate Pachchikam stone setting, and ceremonial bridal haars.',
      history:
          'Gujarat’s maritime trade ports fostered centuries of gold and silver mastery across Ahmedabad, Surat, and Kutch. Traditional Pachchikam mounts uncut stones inside sculpted silver-gold claws, while bold repoussé anklets anchor Garba and wedding attire.',
      heroAsset: 'assets/images/jewellery/gold_anklet.jpg',
      signatureOrnaments: <RegionalOrnament>[
        RegionalOrnament(
          name: 'Sculpted Kada Payal',
          technique: 'Hollow Floral Repoussé',
          description:
              'Substantial gold-washed ceremonial anklets secured by intricate interlocking floral terminals.',
          imageAsset: 'assets/images/jewellery/gold_anklet.jpg',
        ),
        RegionalOrnament(
          name: 'Festive Gold Stack',
          technique: 'Hand-Cut Gold Filigree',
          description:
              'Warm 22K bangles designed to catch rhythmic movement during Navaratri and family celebrations.',
          imageAsset: 'assets/images/jewellery/antique_bangle.jpg',
        ),
      ],
      catalogueItemIds: <String>['royal-payal', 'kaveri-kadas'],
    ),
    IndianStateHeritage(
      id: 'maharashtra',
      stateName: 'Maharashtra',
      zone: 'West',
      motto: 'Peshwai Pearl Elegance',
      primaryCraft: 'Nath Pearl Work & Articulated Belts',
      summary:
          'Iconic for pearl-framed Peshwai naths, Kolhapuri Saaj garlands, braided Thushi chokers, and ceremonial kamarbandhs.',
      history:
          'Shaped by Maratha royal heritage in Pune and Kolhapur, Maharashtrian jewellery prizes warm antique gold paired with delicate natural seed pearls—balancing auspicious symbolism with refined, poised proportions.',
      heroAsset: 'assets/images/jewellery/nath_nose_ring.jpg',
      signatureOrnaments: <RegionalOrnament>[
        RegionalOrnament(
          name: 'Peshwai Bridal Nath',
          technique: 'Pearl & Ruby Enamel',
          description:
              'Ornate circular nose ornament celebrated as the unmistakable crown jewel of Maharashtrian brides.',
          imageAsset: 'assets/images/jewellery/nath_nose_ring.jpg',
        ),
        RegionalOrnament(
          name: 'Ceremonial Kamarbandh',
          technique: 'Articulated Linked Panels',
          description:
              'Supple waist belt crafted to secure richly bordered Paithani silk sarees during wedding rituals.',
          imageAsset: 'assets/images/jewellery/waist_belt.jpg',
        ),
      ],
      catalogueItemIds: <String>['mayur-nath', 'rajput-kamarbandh'],
    ),
    IndianStateHeritage(
      id: 'west-bengal',
      stateName: 'West Bengal',
      zone: 'East',
      motto: 'Filigree & Poetic Gold',
      primaryCraft: 'Delicate Gold Filigree & Bridal Sets',
      summary:
          'Renowned for Sitahar necklaces, Mantasha cuffs, golden Chur bangles, and airy hand-twisted filigree motifs.',
      history:
          'Bengali goldsmiths of Kolkata and Bankura transformed fine gold wire into featherlight botanical lacework—creating heirloom bridal sets like Sitahar, Chik chokers, and intricately detailed forehead ornaments worn during Shubho Drishti.',
      heroAsset: 'assets/images/jewellery/maang_tikka.jpg',
      signatureOrnaments: <RegionalOrnament>[
        RegionalOrnament(
          name: 'Shahi Jhela Ornament',
          technique: 'Fine Gold Bead Granulation',
          description:
              'Delicate multi-strand golden drapery crowning the bride’s parting with fluid shimmer.',
          imageAsset: 'assets/images/jewellery/maang_tikka.jpg',
        ),
        RegionalOrnament(
          name: 'Heirloom Gold Bangles',
          technique: 'Fine Wire & Faceting',
          description:
              'Luminous gold stacks paired alongside traditional coral-and-shell Shakha Pola bangles.',
          imageAsset: 'assets/images/jewellery/antique_bangle.jpg',
        ),
      ],
      catalogueItemIds: <String>['jhela-maang-tikka', 'kaveri-kadas'],
    ),
    IndianStateHeritage(
      id: 'jammu-kashmir',
      stateName: 'Jammu & Kashmir',
      zone: 'North',
      motto: 'Dogra Bell Filigree',
      primaryCraft: 'Openwork Gold Jhumkas & Pearl Fringe',
      summary:
          'Distinctive for swinging Dogra gold jhumkas, delicate ruby highlights, and dainty seed-pearl fringes.',
      history:
          'Across the foothills of Jammu and the valleys of Kashmir, jewellers developed airy floral goldwork pairing lightweight bell domes with rhythmic pearl clusters and crimson gem accents.',
      heroAsset: 'assets/images/jewellery/gold_jhumka.jpg',
      signatureOrnaments: <RegionalOrnament>[
        RegionalOrnament(
          name: 'Dogri Gold Jhumkas',
          technique: 'Openwork Filigree Bell',
          description:
              'Traditional bell-shaped earrings crowned with ruby-lit floral studs and shimmering pearl drops.',
          imageAsset: 'assets/images/jewellery/gold_jhumka.jpg',
        ),
      ],
      catalogueItemIds: <String>['zoya-jhumkas'],
    ),
    IndianStateHeritage(
      id: 'uttar-pradesh',
      stateName: 'Uttar Pradesh & Delhi',
      zone: 'North',
      motto: 'Imperial Mughal Courts',
      primaryCraft: 'Table-Cut Emeralds & Jadau Drapes',
      summary:
          'Treasured for octagonal Mughal emerald rings, cascading Jhela tikkas, and royal court gem palettes.',
      history:
          'Imperial ateliers of Agra, Delhi, and Lucknow fostered iconic combinations of deep green emeralds, warm cabochon rubies, and gold granulation that defined classic North Indian courtly jewellery.',
      heroAsset: 'assets/images/jewellery/mughal_ring.jpg',
      signatureOrnaments: <RegionalOrnament>[
        RegionalOrnament(
          name: 'Darbar Emerald Ring',
          technique: 'Mughal Table-Cut Bezel',
          description:
              'Velvety octagonal emerald flanked by cabochon ruby shoulders echoing 18th-century royal signets.',
          imageAsset: 'assets/images/jewellery/mughal_ring.jpg',
        ),
        RegionalOrnament(
          name: 'Jhela Head Ornament',
          technique: 'Gold Strand Drapery',
          description:
              'Layered gold beads cascading symmetrically over the temples into miniature jhumka drops.',
          imageAsset: 'assets/images/jewellery/maang_tikka.jpg',
        ),
      ],
      catalogueItemIds: <String>['mughal-emerald-ring', 'jhela-maang-tikka'],
    ),
    IndianStateHeritage(
      id: 'telangana',
      stateName: 'Telangana & Deccan',
      zone: 'South',
      motto: 'Nizami Pearl Grace',
      primaryCraft: 'Deccan Chains, Pearls & Kamarbandhs',
      summary:
          'Famed for luminous pearls, multi-strand ceremonial chains, sculpted waist belts, and regal court heritage.',
      history:
          'Historic pearl-trading centers of Hyderabad and the Deccan fostered opulent layered necklaces, finely linked ceremonial waist belts, and timeless antique collars celebrating heirloom poise.',
      heroAsset: 'assets/images/jewellery/waist_belt.jpg',
      signatureOrnaments: <RegionalOrnament>[
        RegionalOrnament(
          name: 'Deccan Kamarbandh',
          technique: 'Engraved Panel Linking',
          description:
              'Multi-strand antique waist chain anchored by a sculpted floral clasp.',
          imageAsset: 'assets/images/jewellery/waist_belt.jpg',
        ),
        RegionalOrnament(
          name: 'Pearl-Trimmed Hansli',
          technique: 'Uncut Polki & Pearl',
          description:
              'Sculptural crescent collar blending Deccan pearl finesse with royal enamel.',
          imageAsset: 'assets/images/jewellery/hansli_choker.jpg',
        ),
      ],
      catalogueItemIds: <String>['rajput-kamarbandh', 'noor-polki-pendant'],
    ),
  ];
}
