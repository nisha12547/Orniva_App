import 'package:material_ui/material_ui.dart';

/// Difficulty tiers for the interactive **ORNIVA** Indian Jewellery Quiz.
enum QuizDifficulty {
  beginner(
    label: 'Beginner',
    subtitle: 'Hallmarks, icons & classic regional crafts',
    tagline: 'FOUNDATIONS',
  ),
  intermediate(
    label: 'Intermediate',
    subtitle: 'Regional bridal traditions, enamel & gemstones',
    tagline: 'HERITAGE',
  ),
  connoisseur(
    label: 'Connoisseur',
    subtitle: 'Royal court lineages, metalwork & rare archives',
    tagline: 'MASTER',
  );

  const QuizDifficulty({
    required this.label,
    required this.subtitle,
    required this.tagline,
  });

  final String label;
  final String subtitle;
  final String tagline;
}

/// Immutable multiple-choice question with four options and instant-feedback
/// educational explanation.
@immutable
class JewelleryQuizQuestion {
  const JewelleryQuizQuestion({
    required this.id,
    required this.difficulty,
    required this.topic,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final QuizDifficulty difficulty;
  final String topic;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// Curated offline question bank covering traditional Indian jewellery,
/// materials, history, and regional styles across 3 difficulty levels.
abstract final class OrnivaQuizBank {
  static const List<JewelleryQuizQuestion> all = <JewelleryQuizQuestion>[
    // ── Beginner (5) ──────────────────────────────────────────────────────────
    JewelleryQuizQuestion(
      id: 'beg-1',
      difficulty: QuizDifficulty.beginner,
      topic: 'Materials',
      prompt: 'What does the BIS "916" hallmark certify on Indian gold jewellery?',
      options: <String>[
        '91.6% pure gold (22K)',
        '18K rose gold plating',
        '91.6% silver alloy weight',
        'Synthetic diamond purity',
      ],
      correctIndex: 0,
      explanation:
          '916 means 91.6 parts of pure gold out of 100 — the standard purity of 22-karat Indian heirloom gold.',
    ),
    JewelleryQuizQuestion(
      id: 'beg-2',
      difficulty: QuizDifficulty.beginner,
      topic: 'Traditional Jewellery',
      prompt: 'Which traditional craft sets gemstones using pure 24K gold foil without prongs?',
      options: <String>[
        'Wire Filigree',
        'Kundan',
        'Bead Crochet',
        'Lac Turning',
      ],
      correctIndex: 1,
      explanation:
          'Kundan artisans hammer hyper-pure 24K gold foil ("kundan") around gemstones so they bond seamlessly without claw prongs.',
    ),
    JewelleryQuizQuestion(
      id: 'beg-3',
      difficulty: QuizDifficulty.beginner,
      topic: 'Regional Styles',
      prompt: 'Which state is celebrated for Kasumala gold coin temple necklaces?',
      options: <String>[
        'Punjab',
        'Tamil Nadu',
        'Assam',
        'Himachal Pradesh',
      ],
      correctIndex: 1,
      explanation:
          'Kasumala (overlapping gold coins bearing goddess Lakshmi motifs) is an iconic heirloom of Tamil Nadu and Kerala temple gold.',
    ),
    JewelleryQuizQuestion(
      id: 'beg-4',
      difficulty: QuizDifficulty.beginner,
      topic: 'History',
      prompt: 'Where is traditional reversible Meenakari enamel typically painted on Kundan pieces?',
      options: <String>[
        'On the reverse side facing the wearer',
        'Only along the clasp hook',
        'Inside pearl cores',
        'Over the diamond table facet',
      ],
      correctIndex: 0,
      explanation:
          'Mughal and Rajasthani karigars painted vivid enamel birds and florals on the hidden reverse side as an intimate secret beauty.',
    ),
    JewelleryQuizQuestion(
      id: 'beg-5',
      difficulty: QuizDifficulty.beginner,
      topic: 'Materials',
      prompt: 'What gives uncut Polki diamonds their signature warm, mirror-like glow?',
      options: <String>[
        'Coloured plastic backing',
        'Natural flat cleavage facets without modern bruting',
        'Acid-etched copper foil',
        'Laser-cut 57-facet brilliance',
      ],
      correctIndex: 1,
      explanation:
          'Polki diamonds retain their natural flat shape and subtle lustre, prized in heritage bridal sets for their soft candlelight sparkle.',
    ),

    // ── Intermediate (5) ──────────────────────────────────────────────────────
    JewelleryQuizQuestion(
      id: 'int-1',
      difficulty: QuizDifficulty.intermediate,
      topic: 'Regional Styles',
      prompt: 'What do the traditional Bengali bridal bangles "Shakha" and "Pola" consist of?',
      options: <String>[
        'Green glass and brass',
        'White conch shell and red coral',
        'Ivory and turquoise',
        'Black onyx and silver',
      ],
      correctIndex: 1,
      explanation:
          'Married Bengali women traditionally pair white conch-shell Shakha bangles with crimson Pola bangles symbolizing auspicious union.',
    ),
    JewelleryQuizQuestion(
      id: 'int-2',
      difficulty: QuizDifficulty.intermediate,
      topic: 'Traditional Jewellery',
      prompt: 'Which curved pearl-and-gem nose ring is a signature bridal ornament of Maharashtra?',
      options: <String>[
        'Laung',
        'Brahmani Nath',
        'Bulak',
        'Mukkuthi',
      ],
      correctIndex: 1,
      explanation:
          'The crescent-shaped Maharashtrian (Brahmani) Nath blends Basra-style pearls with a ruby or emerald centerpiece in a paisley curve.',
    ),
    JewelleryQuizQuestion(
      id: 'int-3',
      difficulty: QuizDifficulty.intermediate,
      topic: 'Regional Styles',
      prompt: 'The intricate Kerala bridal necklace featuring cascading mango-shaped motifs is called:',
      options: <String>[
        'Manga Mala',
        'Satlada',
        'Hansli',
        'Borla',
      ],
      correctIndex: 0,
      explanation:
          'Manga Mala translates to "mango garland" — a classic South Indian gold necklace crafted with paisley-shaped mango pendants.',
    ),
    JewelleryQuizQuestion(
      id: 'int-4',
      difficulty: QuizDifficulty.intermediate,
      topic: 'Materials',
      prompt: 'Which sacred Indian jewellery style combines nine gemstones representing celestial bodies?',
      options: <String>[
        'Pachikari',
        'Navaratna',
        'Rava Work',
        'Ghungroo',
      ],
      correctIndex: 1,
      explanation:
          'Navaratna ("nine gems") sets ruby, pearl, coral, emerald, yellow sapphire, diamond, blue sapphire, hessonite, and cat’s eye together.',
    ),
    JewelleryQuizQuestion(
      id: 'int-5',
      difficulty: QuizDifficulty.intermediate,
      topic: 'History',
      prompt: 'Pratapgarh in Rajasthan is historically famous for which gold-on-glass craft?',
      options: <String>[
        'Thewa',
        'Tarakasi',
        'Bidriware',
        'Kemp',
      ],
      correctIndex: 0,
      explanation:
          'Originating in the 18th century, Thewa fuses lacy 23K gold storytelling motifs directly onto jewel-toned molten glass.',
    ),

    // ── Connoisseur (5) ───────────────────────────────────────────────────────
    JewelleryQuizQuestion(
      id: 'con-1',
      difficulty: QuizDifficulty.connoisseur,
      topic: 'History',
      prompt: 'How many graduated strands of pearls define a traditional Hyderabadi Satlada?',
      options: <String>[
        'Three strands',
        'Five strands',
        'Seven strands',
        'Eleven strands',
      ],
      correctIndex: 2,
      explanation:
          'Meaning "seven strings", the royal Satlada was favoured by the Nizams of Hyderabad and holds over 400 lustrous pearls with gem spacers.',
    ),
    JewelleryQuizQuestion(
      id: 'con-2',
      difficulty: QuizDifficulty.connoisseur,
      topic: 'Regional Styles',
      prompt: 'Cuttack in Odisha is globally renowned for which delicate silver filigree art?',
      options: <String>[
        'Rupa Tarakasi',
        'Kundan Meena',
        'Nakshi Casting',
        'Pachikari Inlay',
      ],
      correctIndex: 0,
      explanation:
          'Rupa Tarakasi twists paper-thin pure silver wires into gossamer lacework for anklets, bridal crowns, and ceremonial ornaments.',
    ),
    JewelleryQuizQuestion(
      id: 'con-3',
      difficulty: QuizDifficulty.connoisseur,
      topic: 'Traditional Jewellery',
      prompt: 'In classical South Indian dance jewellery, which deep crimson cabochon stones dominate Kemp work?',
      options: <String>[
        'Spinels and rubies (or glass) in carved gold',
        'Blue chalcedony and moonstone',
        'Amber and rose quartz',
        'Black tourmaline and steel',
      ],
      correctIndex: 0,
      explanation:
          'Kemp ("red") jewellery of Nagercoil and Tamil Nadu pairs deep red and forest green stones with sculpted deities for temple and Bharatanatyam attire.',
    ),
    JewelleryQuizQuestion(
      id: 'con-4',
      difficulty: QuizDifficulty.connoisseur,
      topic: 'History',
      prompt: 'What does the historical Rajasthani & Gujarati umbrella technique "Jadau" refer to?',
      options: <String>[
        'A rigid silver torque bangle',
        'The complete embedded setting craft uniting Kundan, Polki & Meenakari',
        'Electroplated brass casting',
        'Beaded cotton tassels used in anklets',
      ],
      correctIndex: 1,
      explanation:
          'Jadau literally means "to embed" — a collaborative craft combining the chiteria (designer), ghatia (goldsmith), meenakar (enameller), and jadia (setter).',
    ),
    JewelleryQuizQuestion(
      id: 'con-5',
      difficulty: QuizDifficulty.connoisseur,
      topic: 'Traditional Jewellery',
      prompt: 'Which traditional bridal ornament connects rings across the back of the hand to a wrist bracelet?',
      options: <String>[
        'Kamarbandh',
        'Hathphool (Panja)',
        'Bazuband',
        'Payal',
      ],
      correctIndex: 1,
      explanation:
          'Hathphool ("hand flower") drapes delicate gem-set chains from the wrist across the knuckles to one or five finger rings.',
    ),
  ];

  static List<JewelleryQuizQuestion> forDifficulty(QuizDifficulty difficulty) {
    return all.where((q) => q.difficulty == difficulty).toList();
  }
}
