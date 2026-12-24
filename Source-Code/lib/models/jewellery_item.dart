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
    this.imageAsset,
  });

  final String id;
  final String name;
  final String category;
  final int priceInr;
  final String priceLabel;
  final String weightLabel;
  final String hallmark;
  final String? imageAsset;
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
      imageAsset: 'assets/images/onboarding_traditional.jpg',
    ),
    JewelleryItem(
      id: 'devika-temple-set',
      name: 'Devika Temple Haar',
      category: 'Temple',
      priceInr: 412000,
      priceLabel: '₹4,12,000',
      weightLabel: '54.1 g',
      hallmark: '22K BIS',
      imageAsset: 'assets/images/onboarding_heritage.jpg',
    ),
    JewelleryItem(
      id: 'noor-polki-pendant',
      name: 'Noor Polki Pendant',
      category: 'Polki',
      priceInr: 168500,
      priceLabel: '₹1,68,500',
      weightLabel: '21.4 g',
      hallmark: '22K BIS',
      imageAsset: 'assets/images/onboarding_custom.jpg',
    ),
    JewelleryItem(
      id: 'rajwada-choker',
      name: 'Rajwada Choker',
      category: 'Kundan',
      priceInr: 289000,
      priceLabel: '₹2,89,000',
      weightLabel: '36.0 g',
      hallmark: '22K BIS',
      imageAsset: 'assets/images/onboarding_traditional.jpg',
    ),
    JewelleryItem(
      id: 'kaveri-kadas',
      name: 'Kaveri Gold Kadas',
      category: 'Bangles',
      priceInr: 224000,
      priceLabel: '₹2,24,000',
      weightLabel: '28.5 g',
      hallmark: '22K BIS',
      imageAsset: 'assets/images/onboarding_heritage.jpg',
    ),
    JewelleryItem(
      id: 'zoya-jhumkas',
      name: 'Zoya Chandbalis',
      category: 'Polki',
      priceInr: 118500,
      priceLabel: '₹1,18,500',
      weightLabel: '18.2 g',
      hallmark: '18K GOLD',
      imageAsset: 'assets/images/onboarding_traditional.jpg',
    ),
  ];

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
