import 'package:material_ui/material_ui.dart';

/// Difficulty tiers for the **ORNIVA** **Guess the Jewellery** photo game.
enum GuessDifficulty {
  easy(
    label: 'Easy',
    tagline: 'CLASSIC TYPES',
    subtitle: 'Spot iconic ornament categories from full museum photographs.',
    zoomScale: 1.0,
  ),
  medium(
    label: 'Medium',
    tagline: 'HERITAGE STYLES',
    subtitle: 'Name traditional Indian regional styles and heirloom designs.',
    zoomScale: 1.0,
  ),
  hard(
    label: 'Hard',
    tagline: 'ZOOM CHALLENGE',
    subtitle: 'Identify ornaments from close-up detail crops of real photos.',
    zoomScale: 1.48,
  );

  const GuessDifficulty({
    required this.label,
    required this.tagline,
    required this.subtitle,
    required this.zoomScale,
  });

  final String label;
  final String tagline;
  final String subtitle;
  final double zoomScale;
}

/// Immutable photo identification round using a genuine bundled photograph.
@immutable
class GuessJewelleryRound {
  const GuessJewelleryRound({
    required this.id,
    required this.difficulty,
    required this.imageAsset,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.hint,
    required this.fact,
    this.zoomAlignment = Alignment.center,
  });

  final String id;
  final GuessDifficulty difficulty;
  final String imageAsset;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String hint;
  final String fact;
  final Alignment zoomAlignment;
}

/// Curated rounds backed strictly by ORNIVA's verified Wikimedia Commons &
/// museum-archive photographs in `assets/images/`.
abstract final class OrnivaGuessGameBank {
  static const List<GuessJewelleryRound> all = <GuessJewelleryRound>[
    // ── Easy (5) ──────────────────────────────────────────────────────────────
    GuessJewelleryRound(
      id: 'g-easy-1',
      difficulty: GuessDifficulty.easy,
      imageAsset: 'assets/images/jewellery/gold_jhumka.jpg',
      prompt: 'Which traditional Indian ornament is shown here?',
      options: <String>[
        'Jhumka Earrings',
        'Maang Tikka',
        'Kamarbandh Waist Belt',
        'Bridal Anklet',
      ],
      correctIndex: 0,
      hint: 'Bell-shaped ornament worn on the earlobes, popular across India.',
      fact:
          'Dogri Gold Jhumkas combine a floral ear stud with a suspended dome bell fringed in rhythmic beads.',
    ),
    GuessJewelleryRound(
      id: 'g-easy-2',
      difficulty: GuessDifficulty.easy,
      imageAsset: 'assets/images/jewellery/nath_nose_ring.jpg',
      prompt: 'Identify this iconic bridal ornament from the photograph.',
      options: <String>[
        'Gold Bangle',
        'Bridal Nath (Nose Ring)',
        'Mughal Ring',
        'Temple Necklace',
      ],
      correctIndex: 1,
      hint: 'A delicate crescent ring framed in pearls and gemstones.',
      fact:
          'The Bridal Nath is cherished across Garhwal, Rajasthan, and Maharashtra as a symbol of auspicious celebration.',
    ),
    GuessJewelleryRound(
      id: 'g-easy-3',
      difficulty: GuessDifficulty.easy,
      imageAsset: 'assets/images/jewellery/maang_tikka.jpg',
      prompt: 'Where is this heirloom gold ornament traditionally worn?',
      options: <String>[
        'Around the ankle',
        'On the upper arm',
        'Along the hairline & forehead (Maang Tikka)',
        'On the thumb',
      ],
      correctIndex: 2,
      hint: 'A central pendant anchored along the hair parting.',
      fact:
          'The Shahi Jhela Maang Tikka crowns the forehead, symbolizing wisdom, poise, and marital blessing.',
    ),
    GuessJewelleryRound(
      id: 'g-easy-4',
      difficulty: GuessDifficulty.easy,
      imageAsset: 'assets/images/jewellery/waist_belt.jpg',
      prompt: 'Which ceremonial ornament is pictured above?',
      options: <String>[
        'Kamarbandh (Waist Belt)',
        'Choker Necklace',
        'Nose Stud',
        'Finger Ring',
      ],
      correctIndex: 0,
      hint: 'Articulated gold links draped gracefully around silk sarees.',
      fact:
          'The Riyasat Kamarbandh secures bridal silk pleats while framing the waist in sculpted antique gold.',
    ),
    GuessJewelleryRound(
      id: 'g-easy-5',
      difficulty: GuessDifficulty.easy,
      imageAsset: 'assets/images/jewellery/gold_anklet.jpg',
      prompt: 'Name the traditional Indian ornament shown in this photo.',
      options: <String>[
        'Kundan Haar',
        'Hair Pin',
        'Gold Anklet (Payal)',
        'Ear Cuff',
      ],
      correctIndex: 2,
      hint: 'Sculpted ornament worn around the ankles for festive steps.',
      fact:
          'Traditional Indian payals celebrate movement with repoussé links and rhythmic chime accents.',
    ),

    // ── Medium (6) ────────────────────────────────────────────────────────────
    GuessJewelleryRound(
      id: 'g-med-1',
      difficulty: GuessDifficulty.medium,
      imageAsset: 'assets/images/jewellery/kundan_necklace.jpg',
      prompt: 'Which royal necklace style is featured in this photograph?',
      options: <String>[
        'Kundan & Polki Choker',
        'Kerala Kasumala',
        'Silver Tarakasi Torque',
        'Bengali Shakha Collar',
      ],
      correctIndex: 0,
      hint: 'Jaipur craft uniting 24K gold foil, uncut diamonds, and pearl drops.',
      fact:
          'This Maharani Kundan Haar reflects Mughal-Rajput workshops where uncut Polki stones rest in pure gold collets.',
    ),
    GuessJewelleryRound(
      id: 'g-med-2',
      difficulty: GuessDifficulty.medium,
      imageAsset: 'assets/images/jewellery/temple_lakshmi.jpg',
      prompt: 'Identify this celebrated South Indian heirloom necklace.',
      options: <String>[
        'Bikaner Hansli',
        'Hyderabadi Satlada',
        'Temple Lakshmi Haar (Kasumala)',
        'Thewa Pendant',
      ],
      correctIndex: 2,
      hint: 'Die-struck 22K gold coins depicting Goddess Lakshmi.',
      fact:
          'Inspired by Chola and Pandya temple relief, Kasumala necklaces are treasured in Tamil Nadu and Kerala weddings.',
    ),
    GuessJewelleryRound(
      id: 'g-med-3',
      difficulty: GuessDifficulty.medium,
      imageAsset: 'assets/images/jewellery/hansli_choker.jpg',
      prompt: 'What is the traditional name of this rigid crescent torque?',
      options: <String>[
        'Manga Mala',
        'Mughal Hansli',
        'Borla',
        'Hathphool',
      ],
      correctIndex: 1,
      hint: 'An 18th-century Bikaner court collar often enamelled underneath.',
      fact:
          'Hinged pins allow a rigid Hansli collar to open seamlessly while protecting delicate hidden Meenakari enamel.',
    ),
    GuessJewelleryRound(
      id: 'g-med-4',
      difficulty: GuessDifficulty.medium,
      imageAsset: 'assets/images/jewellery/jasmine_necklace.jpg',
      prompt: 'Which nature-inspired gold necklace is pictured here?',
      options: <String>[
        'Jasmine Bud Haar (Mullai Mottu)',
        'Coral Pola Garland',
        'Kamarbandh Chain',
        'Navaratna Armlet',
      ],
      correctIndex: 0,
      hint: 'Repeating tapered floral buds inspired by fragrant South Indian garlands.',
      fact:
          'Jasmine Bud collars capture the delicacy of fresh jasmine blossoms in enduring 22K gold links.',
    ),
    GuessJewelleryRound(
      id: 'g-med-5',
      difficulty: GuessDifficulty.medium,
      imageAsset: 'assets/images/jewellery/antique_bangle.jpg',
      prompt: 'Identify this classic 916 gold ornament.',
      options: <String>[
        'Carved Antique Bangle (Kada)',
        'Hinged Nose Hoop',
        'Maang Tikka Chain',
        'Emerald Cocktail Ring',
      ],
      correctIndex: 0,
      hint: 'Solid sculpted circular wrist ornament from South India.',
      fact:
          'Kaveri 916 Bangles showcase deep hand-chased motifs forged in hallmarked 22K antique-finished gold.',
    ),
    GuessJewelleryRound(
      id: 'g-med-6',
      difficulty: GuessDifficulty.medium,
      imageAsset: 'assets/images/jewellery/mughal_ring.jpg',
      prompt: 'Which museum-archived piece is shown in this photograph?',
      options: <String>[
        'Temple Coin Stud',
        'Darbar Emerald Ring',
        'Silver Ghungroo Payal',
        'Pearl Nath',
      ],
      correctIndex: 1,
      hint: 'Royal Mughal-era bezel ring crafted in brushed gold.',
      fact:
          'Mughal court rings prized cabochon emeralds as emblems of renewal, harmony, and royal patronage.',
    ),

    // ── Hard (6) ──────────────────────────────────────────────────────────────
    GuessJewelleryRound(
      id: 'g-hard-1',
      difficulty: GuessDifficulty.hard,
      imageAsset: 'assets/images/jewellery/kundan_necklace.jpg',
      prompt: 'From this close-up detail, identify the exact catalogue piece.',
      options: <String>[
        'Arya Enamel Choker',
        'Maharani Kundan Haar',
        'Jasmine Bud Haar',
        'Devika Temple Haar',
      ],
      correctIndex: 1,
      hint: 'Look for pearl strands framing a central uncut Polki drop.',
      fact:
          'Maharani Kundan Haar blends hyper-pure gold foil collets with an emerald drop and hand-strung ivory pearls.',
      zoomAlignment: Alignment.center,
    ),
    GuessJewelleryRound(
      id: 'g-hard-2',
      difficulty: GuessDifficulty.hard,
      imageAsset: 'assets/images/jewellery/temple_lakshmi.jpg',
      prompt: 'Which heirloom piece matches this zoomed texture?',
      options: <String>[
        'Devika Temple Haar',
        'Riyasat Kamarbandh',
        'Kaveri 916 Bangles',
        'Thanjavur Royal Set',
      ],
      correctIndex: 0,
      hint: 'Notice the warm antique coins forged in Lakshmi Nakshi relief.',
      fact:
          'Each embossed coin on the Devika Temple Haar is hand-chased to sharpen its lotus throne detail.',
      zoomAlignment: Alignment(0.0, 0.25),
    ),
    GuessJewelleryRound(
      id: 'g-hard-3',
      difficulty: GuessDifficulty.hard,
      imageAsset: 'assets/images/jewellery/hansli_choker.jpg',
      prompt: 'Identify the heritage necklace revealed in this close-up crop.',
      options: <String>[
        'Maharani Kundan Haar',
        'Noor Mughal Hansli',
        'Shahi Jhela Tikka',
        'Mayur Bridal Nath',
      ],
      correctIndex: 1,
      hint: 'A Bikaner court collar with rigid sculptural geometry.',
      fact:
          'Noor Mughal Hansli pairs Polki brilliance with hidden polychrome Meenakari enamelling on its reverse.',
      zoomAlignment: Alignment(0.1, 0.15),
    ),
    GuessJewelleryRound(
      id: 'g-hard-4',
      difficulty: GuessDifficulty.hard,
      imageAsset: 'assets/images/onboarding/traditional.jpg',
      prompt: 'Spot the exact bridal archive set from this detail crop.',
      options: <String>[
        'Thanjavur Royal Set',
        'Jasmine Bud Haar',
        'Arya Enamel Choker',
        'Kesar Heirloom Anklet',
      ],
      correctIndex: 2,
      hint: 'Museum-inspired bridal piece showcasing vivid enamel artistry.',
      fact:
          'Arya Enamel Choker celebrates royal trousseau traditions marrying sculpted gold with luminous colour.',
      zoomAlignment: Alignment(0.0, -0.1),
    ),
    GuessJewelleryRound(
      id: 'g-hard-5',
      difficulty: GuessDifficulty.hard,
      imageAsset: 'assets/images/onboarding/heritage.jpg',
      prompt: 'Which curated heritage ensemble does this detail belong to?',
      options: <String>[
        'Dogri Gold Jhumkas',
        'Riyasat Kamarbandh',
        'Thanjavur Royal Set',
        'Darbar Emerald Ring',
      ],
      correctIndex: 2,
      hint: 'Opulent South Indian royal trousseau craftsmanship.',
      fact:
          'Thanjavur Royal Set showcases museum-grade ceremonial goldwork cherished across generations.',
      zoomAlignment: Alignment(0.0, 0.1),
    ),
    GuessJewelleryRound(
      id: 'g-hard-6',
      difficulty: GuessDifficulty.hard,
      imageAsset: 'assets/images/jewellery/waist_belt.jpg',
      prompt: 'From this intricate metal detail, identify the ornament.',
      options: <String>[
        'Kesar Heirloom Anklet',
        'Kaveri 916 Bangles',
        'Riyasat Kamarbandh',
        'Dogri Gold Jhumkas',
      ],
      correctIndex: 2,
      hint: 'Articulated antique links designed to drape over a saree waist.',
      fact:
          'Riyasat Kamarbandh joins sculpted heritage plates for fluid movement during ceremonial occasions.',
      zoomAlignment: Alignment(0.0, 0.0),
    ),
  ];

  static List<GuessJewelleryRound> forDifficulty(GuessDifficulty difficulty) {
    return all.where((r) => r.difficulty == difficulty).toList();
  }
}
