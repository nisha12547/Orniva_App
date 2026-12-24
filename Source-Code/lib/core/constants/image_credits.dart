/// Verified attribution metadata for genuine photographs bundled in
/// `Source-Code/assets/images/`.
///
/// Mirrors `assets/images/IMAGE_CREDITS.md` so licences remain transparent
/// both in the repository and inside the app UI.
class OrnivaImageCredit {
  const OrnivaImageCredit({
    required this.assetPath,
    required this.title,
    required this.author,
    required this.license,
    required this.sourceUrl,
  });

  final String assetPath;
  final String title;
  final String author;
  final String license;
  final String sourceUrl;
}

abstract final class OrnivaImageCredits {
  static const List<OrnivaImageCredit> all = <OrnivaImageCredit>[
    OrnivaImageCredit(
      assetPath: 'assets/images/onboarding/traditional.jpg',
      title: 'Arya necklace, 19th century India (HAA)',
      author: 'Hiart',
      license: 'CC0',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Arya_necklace_from_India,_19th_century,_gold,_rubies,_clear_stones,_pearls_and_emeralds,_HAA.JPG',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/onboarding/craft.jpg',
      title: 'Tools of a traditional goldsmith, Goa, India',
      author: 'SerChevalerie',
      license: 'CC0',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Tools_of_a_traditional_goldsmith,_used_to_make_bangles_and_rings,_Goa,_India.jpg',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/onboarding/heritage.jpg',
      title: 'Thanjavur necklace, 1800s (Dallas Museum of Art)',
      author: 'Daderot',
      license: 'Public domain',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Necklace,_Thanjavur,_Tamil_Nadu,_India,_1800s_AD,_gold,_pearl,_diamonds,_rubies,_emeralds_-_Dallas_Museum_of_Art_-_DSC04959.jpg',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/jewellery/kundan_necklace.jpg',
      title: 'Kundan Necklace, India (British Museum)',
      author: 'Vassil',
      license: 'CC0',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:British_Museum_The_Islamic_world_Necklace_Kundan_India_21022019_7703.jpg',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/jewellery/hansli_choker.jpg',
      title: 'Mughal Hansli necklace, 18th c. (Royal Ontario Museum)',
      author: 'Daderot',
      license: 'CC0',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Hansli_(necklace),_India,_possibly_Bikaner,_Rajasthan,_Mughal_period,_18th_century,_gold,_diamonds,_pearls,_enamel_-_Royal_Ontario_Museum_-_DSC04553.JPG',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/jewellery/temple_lakshmi.jpg',
      title: 'Lakshmi coin necklace, India (Fernbank Museum)',
      author: 'Daderot',
      license: 'CC0',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Lakshmi_necklace,_India,_20th_century,_gold_-_Fernbank_Museum_of_Natural_History_-_DSC00085.JPG',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/jewellery/gold_jhumka.jpg',
      title: 'Gold Jhumka, Dogra Culture, Jammu',
      author: 'SpeakingArch',
      license: 'CC BY-SA 4.0',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Gold_Jhumka,_Dogra_Culture,_Jammu.jpg',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/jewellery/antique_bangle.jpg',
      title: '916 Gold Bangles, India',
      author: 'Sri Veerabadra Jewellers',
      license: 'CC0',
      sourceUrl: 'https://commons.wikimedia.org/wiki/File:916_Bangles.jpg',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/jewellery/jasmine_necklace.jpg',
      title: 'Jasmine bud necklace, Tamil Nadu (Freer Gallery)',
      author: 'Daderot',
      license: 'Public domain',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Jasmine_bud_necklace,_late_19th_to_early_20_century,_Tamil_Nadu,_India,_gold_and_red_semiprecious_stones_-_Freer_Gallery_of_Art_-_DSC04487.jpg',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/jewellery/mughal_ring.jpg',
      title: 'Emerald & ruby ring, Mughal India, 18th c.',
      author: 'Unknown author',
      license: 'CC0',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Ring,_Mughal_India,_18th_century.jpg',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/jewellery/gold_anklet.jpg',
      title: 'Anklet, 19th c. India (HAA)',
      author: 'Hiart',
      license: 'CC0',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Anklet_from_India,_19th_century,_silver_with_gold_wash,_HAA.JPG',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/jewellery/nath_nose_ring.jpg',
      title: 'Nose ring, northern India, 20th c. (HAA)',
      author: 'Hiart',
      license: 'CC0',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Nose_ring,_northern_India,_early_20th_century,_gold,_rubies,_emeralds,_diamonds,_pearls_and_enamel,_HAA.JPG',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/jewellery/maang_tikka.jpg',
      title: 'Head Ornament (Jhela), India (MET)',
      author: 'Metropolitan Museum of Art',
      license: 'CC0',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Head_Ornament_(Jhela)_MET_DP-14795-006.jpg',
    ),
    OrnivaImageCredit(
      assetPath: 'assets/images/jewellery/waist_belt.jpg',
      title: 'Traditional linked waist belt, India (AM)',
      author: 'Unknown author',
      license: 'CC BY 4.0',
      sourceUrl:
          'https://commons.wikimedia.org/wiki/File:Belt_(AM_1932.233-1).jpg',
    ),
  ];
}
