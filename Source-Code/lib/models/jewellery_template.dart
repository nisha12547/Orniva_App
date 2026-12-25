import 'package:material_ui/material_ui.dart';

/// Immutable editable template preset for **CREATE YOUR OWN JEWELLERY**.
///
/// Every template describes layered vector parameters rendered live via
/// `CustomPainter` — never static photographs.
@immutable
class JewelleryTemplate {
  const JewelleryTemplate({
    required this.id,
    required this.jewelleryType,
    required this.variantIndex,
    required this.name,
    required this.subtitle,
    required this.regionOrigin,
    required this.metalIndex,
    required this.stoneIndex,
    required this.patternIndex,
    required this.finishIndex,
    required this.accentDrops,
    required this.dropCount,
    required this.ornateness,
    required this.layers,
  });

  final String id;
  final String jewelleryType; // Necklace, Earrings, Rings, Bangles, Anklets
  final int variantIndex; // 0..2 driving CustomPainter geometry variation
  final String name;
  final String subtitle;
  final String regionOrigin;
  final int metalIndex;
  final int stoneIndex;
  final int patternIndex;
  final int finishIndex;
  final bool accentDrops;
  final int dropCount;
  final double ornateness;
  final List<String> layers;
}

/// Shared metal, gemstone, pattern & finish palettes used by both the template
/// gallery previews and the interactive Design Studio editor.
abstract final class OrnivaTemplates {
  static const List<String> types = <String>[
    'Necklace',
    'Earrings',
    'Rings',
    'Bangles',
    'Anklets',
  ];

  static const List<
    ({
      String name,
      String purity,
      Color swatch,
      Color highlight,
      Color shadow,
      int baseInr,
    })
  >
  metals =
      <
        ({
          String name,
          String purity,
          Color swatch,
          Color highlight,
          Color shadow,
          int baseInr,
        })
      >[
        (
          name: 'Yellow Gold',
          purity: '22K',
          swatch: Color(0xFFD9AE48),
          highlight: Color(0xFFFFF1B8),
          shadow: Color(0xFF7C5A16),
          baseInr: 145000,
        ),
        (
          name: 'Rose Gold',
          purity: '18K',
          swatch: Color(0xFFC98C7E),
          highlight: Color(0xFFF5D6CE),
          shadow: Color(0xFF6E3F35),
          baseInr: 122000,
        ),
        (
          name: 'Silver',
          purity: '925',
          swatch: Color(0xFFC4C9CE),
          highlight: Color(0xFFF4F7FA),
          shadow: Color(0xFF5D646B),
          baseInr: 48000,
        ),
        (
          name: 'Antique Gold',
          purity: '22K',
          swatch: Color(0xFF9A7435),
          highlight: Color(0xFFDFC07F),
          shadow: Color(0xFF422E12),
          baseInr: 156000,
        ),
        (
          name: 'White Gold',
          purity: '18K',
          swatch: Color(0xFFDFE3E8),
          highlight: Color(0xFFFFFFFF),
          shadow: Color(0xFF737A82),
          baseInr: 138000,
        ),
      ];

  static const List<
    ({
      String name,
      Color swatch,
      List<({String label, Color color})> shades,
      int addInr,
    })
  >
  stones =
      <
        ({
          String name,
          Color swatch,
          List<({String label, Color color})> shades,
          int addInr,
        })
      >[
        (
          name: 'Ruby',
          swatch: Color(0xFF9C2935),
          shades: <({String label, Color color})>[
            (label: 'Pigeon Blood', color: Color(0xFF9C2935)),
            (label: 'Deep Crimson', color: Color(0xFF721C24)),
            (label: 'Rose Ruby', color: Color(0xFFC45265)),
          ],
          addInr: 36000,
        ),
        (
          name: 'Emerald',
          swatch: Color(0xFF2B6B4F),
          shades: <({String label, Color color})>[
            (label: 'Royal Green', color: Color(0xFF2B6B4F)),
            (label: 'Deep Forest', color: Color(0xFF1A4733)),
            (label: 'Mint Beryl', color: Color(0xFF5FA387)),
          ],
          addInr: 42000,
        ),
        (
          name: 'Sapphire',
          swatch: Color(0xFF2D4F7C),
          shades: <({String label, Color color})>[
            (label: 'Royal Blue', color: Color(0xFF2D4F7C)),
            (label: 'Midnight', color: Color(0xFF1A2F52)),
            (label: 'Peacock', color: Color(0xFF2C7A8C)),
          ],
          addInr: 44000,
        ),
        (
          name: 'Pearl',
          swatch: Color(0xFFECE4D6),
          shades: <({String label, Color color})>[
            (label: 'Ivory', color: Color(0xFFECE4D6)),
            (label: 'Champagne', color: Color(0xFFE4D0AF)),
            (label: 'Blush', color: Color(0xFFEAD4CF)),
          ],
          addInr: 22000,
        ),
        (
          name: 'Diamond',
          swatch: Color(0xFFF3F6FA),
          shades: <({String label, Color color})>[
            (label: 'Pure White', color: Color(0xFFF3F6FA)),
            (label: 'Champagne Ice', color: Color(0xFFF2E8D5)),
            (label: 'Warm Rose', color: Color(0xFFF4E4E2)),
          ],
          addInr: 58000,
        ),
      ];

  static const List<String> stonePlacements = <String>[
    'All Around',
    'Center Only',
    'Alternating',
    'Halo Cluster',
  ];

  static const List<({String label, double scale, int addInr})> stoneSizes =
      <({String label, double scale, int addInr})>[
        (label: 'Petite', scale: 0.76, addInr: 0),
        (label: 'Classic', scale: 1.0, addInr: 8000),
        (label: 'Royal', scale: 1.24, addInr: 18000),
        (label: 'Statement', scale: 1.46, addInr: 32000),
      ];

  /// Optional Meenakari / enamel inlay accent colours.
  static const List<({String name, Color? color, int addInr})> enamelAccents =
      <({String name, Color? color, int addInr})>[
        (name: 'None', color: null, addInr: 0),
        (name: 'Crimson Meena', color: Color(0xFF8C1D2C), addInr: 6500),
        (name: 'Peacock Teal', color: Color(0xFF1F6F78), addInr: 7000),
        (name: 'Royal Cobalt', color: Color(0xFF213C7A), addInr: 7000),
        (name: 'Emerald Enamel', color: Color(0xFF1E5B43), addInr: 7500),
        (name: 'Ivory Lacquer', color: Color(0xFFEFE6D5), addInr: 5500),
      ];

  static const List<String> patterns = <String>[
    'Floral',
    'Geometric',
    'Peacock',
    'Minimal',
  ];

  static const List<String> finishes = <String>[
    'High Polish',
    'Matte Brushed',
    'Antique Patina',
  ];

  /// 20 curated editable vector templates (4 per jewellery type).
  static const List<JewelleryTemplate> all = <JewelleryTemplate>[
    // ── Necklaces (4) ─────────────────────────────────────────────────────────
    JewelleryTemplate(
      id: 'tpl-royal-choker',
      jewelleryType: 'Necklace',
      variantIndex: 0,
      name: 'Royal Choker',
      subtitle: 'Jaipur Kundan collar',
      regionOrigin: 'Rajasthan',
      metalIndex: 0,
      stoneIndex: 0,
      patternIndex: 1,
      finishIndex: 0,
      accentDrops: true,
      dropCount: 7,
      ornateness: 1.05,
      layers: <String>[
        'Collar Band',
        'Kundan Stones',
        'Center Pendant',
        'Pearl Fringe',
      ],
    ),
    JewelleryTemplate(
      id: 'tpl-temple-haar',
      jewelleryType: 'Necklace',
      variantIndex: 1,
      name: 'Temple Haar',
      subtitle: 'Sculpted bridal drop',
      regionOrigin: 'Tamil Nadu',
      metalIndex: 1,
      stoneIndex: 1,
      patternIndex: 0,
      finishIndex: 2,
      accentDrops: true,
      dropCount: 9,
      ornateness: 1.18,
      layers: <String>[
        'Arc Frame',
        'Ruby Relief',
        'Lakshmi Pendant',
        'Bead Fringe',
      ],
    ),
    JewelleryTemplate(
      id: 'tpl-crescent-hansli',
      jewelleryType: 'Necklace',
      variantIndex: 2,
      name: 'Crescent Hansli',
      subtitle: 'Minimalist court torque',
      regionOrigin: 'Bikaner',
      metalIndex: 3,
      stoneIndex: 2,
      patternIndex: 2,
      finishIndex: 1,
      accentDrops: false,
      dropCount: 5,
      ornateness: 0.94,
      layers: <String>['Rigid Torque', 'Emerald Crown', 'Enamel Rim'],
    ),
    JewelleryTemplate(
      id: 'tpl-pearl-satlada',
      jewelleryType: 'Necklace',
      variantIndex: 1,
      name: 'Pearl Satlada',
      subtitle: 'Luminous Deccan collar',
      regionOrigin: 'Hyderabad',
      metalIndex: 2,
      stoneIndex: 4,
      patternIndex: 0,
      finishIndex: 0,
      accentDrops: true,
      dropCount: 11,
      ornateness: 1.08,
      layers: <String>[
        'Rose Chain',
        'Pearl Stations',
        'Drop Pendant',
        'Seed Fringe',
      ],
    ),

    // ── Earrings (4) ──────────────────────────────────────────────────────────
    JewelleryTemplate(
      id: 'tpl-bell-jhumka',
      jewelleryType: 'Earrings',
      variantIndex: 0,
      name: 'Bell Jhumka',
      subtitle: 'Dogra filigree dome',
      regionOrigin: 'Jammu',
      metalIndex: 0,
      stoneIndex: 1,
      patternIndex: 0,
      finishIndex: 0,
      accentDrops: true,
      dropCount: 6,
      ornateness: 1.0,
      layers: <String>[
        'Floral Stud',
        'Bell Dome',
        'Ruby Center',
        'Pearl Drops',
      ],
    ),
    JewelleryTemplate(
      id: 'tpl-chandbali-drop',
      jewelleryType: 'Earrings',
      variantIndex: 1,
      name: 'Chandbali Drop',
      subtitle: 'Crescent pearl halo',
      regionOrigin: 'Hyderabad',
      metalIndex: 2,
      stoneIndex: 0,
      patternIndex: 2,
      finishIndex: 0,
      accentDrops: true,
      dropCount: 8,
      ornateness: 1.1,
      layers: <String>[
        'Top Stud',
        'Crescent Arc',
        'Polki Inlay',
        'Pearl Fringe',
      ],
    ),
    JewelleryTemplate(
      id: 'tpl-lotus-stud',
      jewelleryType: 'Earrings',
      variantIndex: 2,
      name: 'Lotus Stud',
      subtitle: 'Compact heirloom drop',
      regionOrigin: 'Kerala',
      metalIndex: 1,
      stoneIndex: 2,
      patternIndex: 3,
      finishIndex: 1,
      accentDrops: false,
      dropCount: 4,
      ornateness: 0.88,
      layers: <String>['Gold Bezel', 'Emerald Core', 'Matte Dome'],
    ),
    JewelleryTemplate(
      id: 'tpl-cascading-bali',
      jewelleryType: 'Earrings',
      variantIndex: 1,
      name: 'Cascading Bali',
      subtitle: 'Royal sapphire crescent',
      regionOrigin: 'Rajasthan',
      metalIndex: 3,
      stoneIndex: 3,
      patternIndex: 1,
      finishIndex: 2,
      accentDrops: true,
      dropCount: 10,
      ornateness: 1.04,
      layers: <String>[
        'Crown Stud',
        'Antique Arc',
        'Sapphire Drop',
        'Pearl Cluster',
      ],
    ),

    // ── Rings (4) ─────────────────────────────────────────────────────────────
    JewelleryTemplate(
      id: 'tpl-mughal-octagon',
      jewelleryType: 'Rings',
      variantIndex: 0,
      name: 'Mughal Octagon',
      subtitle: 'Table-cut royal crown',
      regionOrigin: 'Delhi & Agra',
      metalIndex: 0,
      stoneIndex: 2,
      patternIndex: 1,
      finishIndex: 0,
      accentDrops: false,
      dropCount: 6,
      ornateness: 1.05,
      layers: <String>['Gold Shank', 'Octagon Bezel', 'Emerald Crown'],
    ),
    JewelleryTemplate(
      id: 'tpl-polki-halo',
      jewelleryType: 'Rings',
      variantIndex: 1,
      name: 'Polki Halo',
      subtitle: 'Seed pearl statement',
      regionOrigin: 'Jaipur',
      metalIndex: 0,
      stoneIndex: 0,
      patternIndex: 0,
      finishIndex: 1,
      accentDrops: true,
      dropCount: 10,
      ornateness: 1.12,
      layers: <String>['Champagne Band', 'Polki Center', 'Pearl Halo'],
    ),
    JewelleryTemplate(
      id: 'tpl-navratna-band',
      jewelleryType: 'Rings',
      variantIndex: 2,
      name: 'Navratna Band',
      subtitle: 'Sculpted daily ring',
      regionOrigin: 'South India',
      metalIndex: 2,
      stoneIndex: 1,
      patternIndex: 3,
      finishIndex: 2,
      accentDrops: true,
      dropCount: 8,
      ornateness: 0.90,
      layers: <String>['Rose Band', 'Ruby Crown', 'Accent Beads'],
    ),
    JewelleryTemplate(
      id: 'tpl-peacock-signet',
      jewelleryType: 'Rings',
      variantIndex: 0,
      name: 'Peacock Signet',
      subtitle: 'Royal sapphire crest',
      regionOrigin: 'Rajasthan',
      metalIndex: 3,
      stoneIndex: 3,
      patternIndex: 2,
      finishIndex: 2,
      accentDrops: true,
      dropCount: 8,
      ornateness: 1.02,
      layers: <String>['Carved Shank', 'Sapphire Seat', 'Halo Pearls'],
    ),

    // ── Bangles (4) ───────────────────────────────────────────────────────────
    JewelleryTemplate(
      id: 'tpl-carved-kada',
      jewelleryType: 'Bangles',
      variantIndex: 0,
      name: 'Carved Kada',
      subtitle: 'Antique floral cuff',
      regionOrigin: 'Karnataka',
      metalIndex: 3,
      stoneIndex: 1,
      patternIndex: 0,
      finishIndex: 2,
      accentDrops: true,
      dropCount: 8,
      ornateness: 1.06,
      layers: <String>['Thick Cuff', 'Ruby Cabochons', 'Pearl Trim'],
    ),
    JewelleryTemplate(
      id: 'tpl-pearl-stack',
      jewelleryType: 'Bangles',
      variantIndex: 1,
      name: 'Pearl Stack',
      subtitle: 'Paired festive duo',
      regionOrigin: 'Kerala',
      metalIndex: 0,
      stoneIndex: 0,
      patternIndex: 3,
      finishIndex: 0,
      accentDrops: true,
      dropCount: 10,
      ornateness: 0.96,
      layers: <String>['Twin Bands', 'Polki Accents', 'Pearl Beading'],
    ),
    JewelleryTemplate(
      id: 'tpl-filigree-cuff',
      jewelleryType: 'Bangles',
      variantIndex: 2,
      name: 'Filigree Cuff',
      subtitle: 'Light diamond-cut arc',
      regionOrigin: 'West Bengal',
      metalIndex: 1,
      stoneIndex: 2,
      patternIndex: 1,
      finishIndex: 1,
      accentDrops: false,
      dropCount: 6,
      ornateness: 0.92,
      layers: <String>['Oval Frame', 'Emerald Dots', 'Matte Finish'],
    ),
    JewelleryTemplate(
      id: 'tpl-temple-duo',
      jewelleryType: 'Bangles',
      variantIndex: 1,
      name: 'Temple Duo',
      subtitle: 'Ceremonial ruby pair',
      regionOrigin: 'Tamil Nadu',
      metalIndex: 1,
      stoneIndex: 1,
      patternIndex: 2,
      finishIndex: 2,
      accentDrops: true,
      dropCount: 8,
      ornateness: 1.08,
      layers: <String>['Double Hoops', 'Ruby Studs', 'Gold Beads'],
    ),

    // ── Anklets (4) ───────────────────────────────────────────────────────────
    JewelleryTemplate(
      id: 'tpl-repousse-payal',
      jewelleryType: 'Anklets',
      variantIndex: 0,
      name: 'Repoussé Payal',
      subtitle: 'Sculpted floral drape',
      regionOrigin: 'Gujarat',
      metalIndex: 4,
      stoneIndex: 1,
      patternIndex: 0,
      finishIndex: 2,
      accentDrops: true,
      dropCount: 9,
      ornateness: 1.05,
      layers: <String>['Silver Arch', 'Ruby Links', 'Pearl Drops'],
    ),
    JewelleryTemplate(
      id: 'tpl-ghungroo-chain',
      jewelleryType: 'Anklets',
      variantIndex: 1,
      name: 'Ghungroo Chain',
      subtitle: 'Melodic bridal bells',
      regionOrigin: 'Rajasthan',
      metalIndex: 0,
      stoneIndex: 4,
      patternIndex: 2,
      finishIndex: 0,
      accentDrops: true,
      dropCount: 11,
      ornateness: 1.12,
      layers: <String>['Gold Chain', 'Pearl Studs', 'Ghungroo Fringe'],
    ),
    JewelleryTemplate(
      id: 'tpl-lotus-kada',
      jewelleryType: 'Anklets',
      variantIndex: 2,
      name: 'Lotus Kada',
      subtitle: 'Minimal festive band',
      regionOrigin: 'Odisha',
      metalIndex: 1,
      stoneIndex: 3,
      patternIndex: 3,
      finishIndex: 1,
      accentDrops: false,
      dropCount: 5,
      ornateness: 0.88,
      layers: <String>['Curved Band', 'Sapphire Nodes', 'Matte Polish'],
    ),
    JewelleryTemplate(
      id: 'tpl-layered-jhanjhar',
      jewelleryType: 'Anklets',
      variantIndex: 0,
      name: 'Layered Jhanjhar',
      subtitle: 'Festive rose drape',
      regionOrigin: 'Maharashtra',
      metalIndex: 2,
      stoneIndex: 2,
      patternIndex: 1,
      finishIndex: 0,
      accentDrops: true,
      dropCount: 10,
      ornateness: 1.02,
      layers: <String>['Rose Arc', 'Emerald Drops', 'Pearl Fringe'],
    ),
  ];

  static List<JewelleryTemplate> forType(String type) {
    if (type == 'All') return all;
    return all.where((t) => t.jewelleryType == type).toList();
  }
}
