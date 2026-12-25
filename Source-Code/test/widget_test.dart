import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orniva/app.dart';
import 'package:orniva/core/design_system.dart';
import 'package:orniva/core/storage/orniva_preferences.dart';
import 'package:orniva/core/utils/orniva_filters.dart';
import 'package:orniva/core/utils/orniva_search.dart';
import 'package:orniva/features/comparison/jewellery_comparison_screen.dart';
import 'package:orniva/features/design_system_showcase/design_system_showcase_screen.dart';
import 'package:orniva/features/onboarding/onboarding_screen.dart';
import 'package:orniva/features/regional/regional_explorer_screen.dart';
import 'package:orniva/features/search/jewellery_search_screen.dart';
import 'package:orniva/features/shell/main_shell_screen.dart';
import 'package:orniva/models/jewellery_item.dart';
import 'package:orniva/core/utils/orniva_design_exporter.dart';
import 'package:orniva/features/guess_game/guess_jewellery_screen.dart';
import 'package:orniva/features/quiz/jewellery_quiz_screen.dart';
import 'package:orniva/models/guess_jewellery_game.dart';
import 'package:orniva/models/jewellery_quiz.dart';
import 'package:orniva/models/jewellery_template.dart';
import 'package:orniva/models/user_profile.dart';
import 'package:orniva/models/regional_heritage.dart';
import 'package:orniva/widgets/orniva_design_canvas.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Splash screen displays ORNIVA logo and brand identity', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(
      const OrnivaApp(splashDuration: Duration(milliseconds: 250)),
    );
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.byType(OrnivaLogoEmblem), findsOneWidget);
    expect(find.text('ORNIVA'), findsOneWidget);
    expect(find.text('FINE INDIAN JEWELLERY'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 800));
  });

  testWidgets(
    'New user navigates through all 3 onboarding slides with Next and Get Started',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = OrnivaPreferences();

      await tester.pumpWidget(
        OrnivaApp(
          preferences: prefs,
          splashDuration: const Duration(milliseconds: 150),
        ),
      );

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.text('Explore Traditional Jewellery'), findsOneWidget);
      expect(find.text('NEXT'), findsOneWidget);
      expect(find.text('SKIP'), findsWidgets);

      await tester.tap(find.text('NEXT'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('Create Your Own Jewellery'), findsOneWidget);

      await tester.tap(find.text('NEXT'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('Discover Indian Heritage'), findsOneWidget);
      expect(find.text('GET STARTED'), findsOneWidget);

      await tester.tap(find.text('GET STARTED'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));

      expect(await prefs.isOnboardingCompleted(), isTrue);
      expect(find.byType(OrnivaBottomNavBar), findsOneWidget);
      expect(find.text('Welcome, Guest'), findsOneWidget);
    },
  );

  testWidgets('Onboarding Skip persists completion locally and opens shell', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = OrnivaPreferences();

    await tester.pumpWidget(
      MaterialApp(
        theme: OrnivaTheme.light,
        home: OnboardingScreen(
          preferences: prefs,
          isDarkMode: false,
          onToggleTheme: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('SKIP').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(await prefs.isOnboardingCompleted(), isTrue);
    expect(find.byType(OrnivaBottomNavBar), findsOneWidget);
    expect(find.text('Welcome, Guest'), findsOneWidget);
  });

  testWidgets(
    'Home screen displays all premium sections and interacts cleanly',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{
        'orniva_onboarding_completed': true,
        'orniva_patron_name': 'Ananya',
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: OrnivaPreferences(),
            isDarkMode: false,
            onToggleTheme: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Personalized greeting & Featured Jewellery
      expect(find.text('Welcome, Ananya'), findsOneWidget);
      expect(find.text('Featured Jewellery'), findsOneWidget);

      // Scroll the main Home vertical CustomScrollView
      final homeScrollable = find.byType(Scrollable).first;

      await tester.scrollUntilVisible(
        find.text('Popular Categories'),
        200,
        scrollable: homeScrollable,
      );
      expect(find.text('Popular Categories'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Trending Collections'),
        200,
        scrollable: homeScrollable,
      );
      expect(find.text('Trending Collections'), findsOneWidget);

      // Daily Jewellery Fact interactive cycling
      await tester.scrollUntilVisible(
        find.text('Why Polki Glows Softly'),
        200,
        scrollable: homeScrollable,
      );
      expect(find.text('Why Polki Glows Softly'), findsOneWidget);
      await tester.drag(homeScrollable, const Offset(0, -140));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('NEXT FACT'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('The Secret of Kundan Foil'), findsOneWidget);

      // Recently Viewed & Recommended Designs
      await tester.scrollUntilVisible(
        find.text('Recently Viewed'),
        250,
        scrollable: homeScrollable,
      );
      expect(find.text('Recently Viewed'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Recommended Designs'),
        250,
        scrollable: homeScrollable,
      );
      expect(find.text('Recommended Designs'), findsOneWidget);
    },
  );

  testWidgets(
    'Bottom navigation opens every tab and preserves state across switches',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'orniva_onboarding_completed': true,
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: OrnivaPreferences(),
            isDarkMode: false,
            onToggleTheme: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Featured Jewellery'), findsOneWidget);

      // Switch to Explore and select 'Anklets' filter
      await tester.tap(find.text('Explore'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Jewellery Catalogue'), findsOneWidget);

      await tester.tap(find.text('Anklets').first);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('1 creation'), findsOneWidget);

      // Switch to Design Studio and choose 'Ruby'
      await tester.tap(find.text('Design Studio'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Create Your Own Jewellery'), findsOneWidget);

      await tester.ensureVisible(find.text('Ruby'));
      await tester.tap(find.text('Ruby'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.textContaining('RUBY'), findsWidgets);

      // Switch to Saved tab
      await tester.tap(find.text('Saved'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('FAVOURITES COLLECTION'), findsOneWidget);

      // Switch to Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('ORNIVA Patron'), findsOneWidget);

      // Return to Explore -> filter state MUST be preserved
      await tester.tap(find.text('Explore'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('1 creation'), findsOneWidget);

      // Return to Design Studio -> gemstone state MUST be preserved
      await tester.tap(find.text('Design Studio'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('RUBY'), findsWidgets);
    },
  );

  testWidgets('Home and bottom navigation render cleanly on 360x640 phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'orniva_onboarding_completed': true,
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: OrnivaTheme.light,
        home: MainShellScreen(
          preferences: OrnivaPreferences(),
          isDarkMode: false,
          onToggleTheme: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Featured Jewellery'), findsOneWidget);
    expect(find.text('Design Studio'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Design system showcase renders core components and theme toggle',
    (WidgetTester tester) async {
      bool isDark = false;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              theme: OrnivaTheme.light,
              darkTheme: OrnivaTheme.dark,
              themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
              home: DesignSystemShowcaseScreen(
                isDarkMode: isDark,
                onToggleTheme: () => setState(() => isDark = !isDark),
              ),
            );
          },
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('The Royal Polki Edit'), findsOneWidget);
      expect(find.text('Maharani Haar'), findsOneWidget);

      await tester.tap(find.byTooltip('Switch to Velvet Dark'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(
        Theme.of(tester.element(find.byWidget(scaffold)))
            .scaffoldBackgroundColor,
        OrnivaColors.darkScaffold,
      );
    },
  );

  testWidgets('OrnivaJewelleryImage shows luxury fallback for missing assets', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: OrnivaTheme.light,
        home: const Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              height: 120,
              child: OrnivaJewelleryImage(
                assetPath: 'assets/images/does_not_exist.jpg',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(OrnivaLogoEmblem), findsOneWidget);
  });

  testWidgets('All 9 jewellery categories exist and open their collection', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'orniva_onboarding_completed': true,
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: OrnivaTheme.light,
        home: MainShellScreen(
          preferences: OrnivaPreferences(),
          isDarkMode: false,
          onToggleTheme: () {},
          initialIndex: 1,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    final expectedNames = <String>[
      'Necklaces',
      'Earrings',
      'Bangles',
      'Rings',
      'Anklets',
      'Nose Rings',
      'Maang Tikka',
      'Waist Belts',
      'Bridal Jewellery',
    ];
    for (final name in expectedNames) {
      expect(
        OrnivaCatalogue.categories.any((c) => c.name == name),
        isTrue,
        reason: 'Missing category: $name',
      );
      expect(
        OrnivaCatalogue.itemsForCategory(name),
        isNotEmpty,
        reason: 'Category $name should have at least one piece',
      );
    }

    // Switch to Categories view inside Explore
    await tester.tap(find.text('CATEGORIES'));
    await tester.pump(const Duration(milliseconds: 300));

    // Tap 'Necklaces' category card -> navigates to CategoryCollectionScreen
    final necklacesCard = find.text('SIGNATURE HAARS');
    await tester.scrollUntilVisible(
      necklacesCard,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(necklacesCard);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('NECKLACES'), findsWidgets);
    expect(find.text('4 creations in Necklaces'), findsOneWidget);
  });

  testWidgets(
    'Catalogue two-column grid opens individual JewelleryDetailScreen',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{
        'orniva_onboarding_completed': true,
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: OrnivaPreferences(),
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 1,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      // Verify 2-column catalogue card shows name, category, region
      expect(find.byType(OrnivaCatalogueCard), findsWidgets);
      final exploreScroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Maharani Kundan Haar'),
        200,
        scrollable: exploreScroll,
      );
      await tester.drag(exploreScroll, const Offset(0, -180));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Maharani Kundan Haar'), findsOneWidget);
      expect(
        find.text('Jaipur, Rajasthan (Mughal-Rajput Tradition)'),
        findsOneWidget,
      );

      // Tap card -> navigates to full individual JewelleryDetailScreen
      await tester.tap(find.text('Maharani Kundan Haar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));

      final detailScroll = find.byType(Scrollable).last;
      expect(find.text('TAP TO ZOOM'), findsOneWidget);
      expect(find.text('ORIGIN, REGION & MATERIAL'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('HISTORY'),
        200,
        scrollable: detailScroll,
      );
      expect(find.text('HISTORY'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('CULTURAL SIGNIFICANCE'),
        200,
        scrollable: detailScroll,
      );
      expect(find.text('CULTURAL SIGNIFICANCE'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('TRADITIONAL USES & OCCASIONS'),
        200,
        scrollable: detailScroll,
      );
      expect(find.text('TRADITIONAL USES & OCCASIONS'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('INTERESTING FACTS'),
        200,
        scrollable: detailScroll,
      );
      expect(find.text('INTERESTING FACTS'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Related Jewellery'),
        220,
        scrollable: detailScroll,
      );
      expect(find.text('Related Jewellery'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Similar Designs'),
        220,
        scrollable: detailScroll,
      );
      expect(find.text('Similar Designs'), findsOneWidget);
    },
  );

  testWidgets(
    'Search matches name, category, material, region with recent & clear',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'orniva_recent_searches': <String>['Polki'],
      });
      final prefs = OrnivaPreferences();

      // Unit checks on OrnivaSearch multi-field matching
      expect(
        OrnivaSearch.search('Maharani', scope: SearchScope.name),
        isNotEmpty,
      );
      expect(
        OrnivaSearch.search('Anklets', scope: SearchScope.category),
        isNotEmpty,
      );
      expect(
        OrnivaSearch.search('Emerald', scope: SearchScope.material),
        isNotEmpty,
      );
      expect(
        OrnivaSearch.search('South India', scope: SearchScope.region),
        isNotEmpty,
      );
      expect(OrnivaSearch.suggestionsFor('Eme'), isNotEmpty);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: JewellerySearchScreen(
            preferences: prefs,
            savedIds: const <String>{},
            onToggleSave: (_) {},
            onOpenItem: (_, {heroTag}) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // Recent search chip & popular suggestions appear before typing
      expect(find.text('Recent Searches'), findsOneWidget);
      expect(find.text('Polki'), findsOneWidget);
      expect(find.text('Popular Searches'), findsOneWidget);

      // Instant search by material
      await tester.enterText(find.byType(TextField), 'Emerald');
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Results for "Emerald"'), findsOneWidget);
      expect(find.text('Darbar Emerald Ring'), findsWidgets);

      // Clear search button resets cleanly back to recent searches
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Recent Searches'), findsOneWidget);
      expect(find.text('Results for "Emerald"'), findsNothing);
    },
  );

  testWidgets(
    'Multi-filters (category, material, region, occasion), sort and clear all work',
    (WidgetTester tester) async {
      // Unit verification of multi-filter + sort logic
      const combined = OrnivaFilterState(
        categories: <String>{'Necklaces'},
        materials: <String>{'Emerald'},
        regions: <String>{'North-West India'},
        occasions: <String>{'Wedding'},
      );
      final matched = combined.apply(OrnivaCatalogue.items);
      expect(matched.length, 1);
      expect(matched.first.name, 'Maharani Kundan Haar');

      final sortedAZ = const OrnivaFilterState(
        sort: OrnivaSortOption.alphabeticalAZ,
      ).apply(OrnivaCatalogue.items);
      expect(sortedAZ.first.name, 'Arya Enamel Choker');

      final sortedZA = const OrnivaFilterState(
        sort: OrnivaSortOption.alphabeticalZA,
      ).apply(OrnivaCatalogue.items);
      expect(sortedZA.first.name, 'Thanjavur Royal Set');

      final cleared = combined.clearAll();
      expect(cleared.hasActiveFilters, isFalse);
      expect(
        cleared.apply(OrnivaCatalogue.items).length,
        OrnivaCatalogue.items.length,
      );

      // Interactive sheet test inside ExploreTab
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{
        'orniva_onboarding_completed': true,
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: OrnivaPreferences(),
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 1,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      // Toggle sort pill immediately from Recently Added -> A–Z
      expect(find.text('RECENTLY ADDED'), findsOneWidget);
      await tester.tap(find.text('RECENTLY ADDED'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('A–Z'), findsOneWidget);

      // Open Filters sheet, select 'Emerald', verify live count update
      await tester.tap(find.text('FILTERS'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Filters & Sorting'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Emerald'),
        160,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Emerald'));
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.textContaining('SHOW '));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('FILTERS (1)'), findsOneWidget);

      // Clear all selections immediately restores all creations
      await tester.tap(find.text('CLEAR'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('FILTERS'), findsOneWidget);
      expect(find.text('13 creations'), findsOneWidget);
    },
  );

  testWidgets(
    'Regional Jewellery Explorer covers all required states and opens state detail',
    (WidgetTester tester) async {
      final requiredStates = <String>[
        'Tamil Nadu',
        'Kerala',
        'Karnataka',
        'Rajasthan',
        'Gujarat',
        'Maharashtra',
        'West Bengal',
      ];
      for (final state in requiredStates) {
        expect(
          OrnivaRegionalHeritage.states.any((s) => s.stateName == state),
          isTrue,
          reason: 'Missing state: $state',
        );
      }

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: RegionalExplorerScreen(
            savedIds: const <String>{},
            onToggleSave: (_) {},
            onOpenItem: (_, {heroTag}) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      // Zone filter updates state list cleanly
      await tester.tap(find.text('West'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Rajasthan'), findsWidgets);
      expect(find.text('Gujarat'), findsWidgets);
      expect(find.text('Maharashtra'), findsWidgets);

      // Open Rajasthan state detail page via spotlight button
      await tester.tap(find.text('EXPLORE RAJASTHAN'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('REGIONAL HERITAGE'), findsOneWidget);
      expect(find.text('Signature Ornaments'), findsOneWidget);
      expect(find.text('Jaipur Kundan Choker'), findsOneWidget);
    },
  );

  testWidgets(
    'Jewellery comparison displays side-by-side specs with selection & removal',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: JewelleryComparisonScreen(
            savedIds: const <String>{},
            onToggleSave: (_) {},
            onOpenItem: (_, {heroTag}) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      // Pre-loaded dual comparison
      expect(find.text('Maharani Kundan Haar'), findsOneWidget);
      expect(find.text('Devika Temple Haar'), findsOneWidget);
      expect(find.text('ORIGIN & REGION'), findsOneWidget);
      expect(find.text('MATERIALS'), findsOneWidget);
      expect(find.text('DESIGN CHARACTERISTICS'), findsOneWidget);
      expect(find.text('CULTURAL SIGNIFICANCE'), findsOneWidget);

      // Remove Piece 2 -> empty slot prompt appears
      await tester.tap(find.byTooltip('Remove PIECE 2'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text('Select two pieces to unlock comparison'),
        findsOneWidget,
      );

      // Open picker for Slot 2 and choose Dogri Gold Jhumkas
      await tester.tap(find.text('PIECE 2'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Choose an Ornament'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Dogri Gold Jhumkas'),
        160,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Dogri Gold Jhumkas'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Dogri Gold Jhumkas'), findsOneWidget);
      expect(find.text('ORIGIN & REGION'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Favourites persist locally across restart, toggle Grid/List and show empty state',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'orniva_favourite_ids': <String>['maharani-haar', 'zoya-jhumkas'],
      });
      final prefs = OrnivaPreferences();
      expect(
        await prefs.getFavouriteIds(),
        equals(<String>['maharani-haar', 'zoya-jhumkas']),
      );

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: prefs,
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 3,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Persisted favourites hydrated cleanly
      expect(find.text('Maharani Kundan Haar'), findsOneWidget);
      expect(find.text('Dogri Gold Jhumkas'), findsOneWidget);
      expect(find.text('2 pieces • Saved locally'), findsOneWidget);

      // Switch List -> Grid view
      await tester.tap(find.text('GRID'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(OrnivaCatalogueCard), findsNWidgets(2));

      // Clear all -> confirms & saves empty list locally + shows helpful empty state
      await tester.tap(find.text('CLEAR'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Clear All'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(await prefs.getFavouriteIds(), isEmpty);
      expect(find.text('No Favourites Saved Yet'), findsOneWidget);
      expect(find.text('EXPLORE CATALOGUE'), findsOneWidget);
      expect(find.text('BROWSE BY INDIAN STATE'), findsOneWidget);
    },
  );

  testWidgets(
    'Personal collections support create, add, remove, rename, delete and local persistence',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = OrnivaPreferences();

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: prefs,
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 3,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Switch to Collections section inside Saved
      await tester.tap(find.textContaining('COLLECTIONS ('));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Personal Collections'), findsOneWidget);
      expect(find.text('Bridal Trousseau'), findsOneWidget);
      expect(find.text('3 ITEMS'), findsOneWidget);

      // 1. Create a new collection
      await tester.tap(find.text('CREATE NEW COLLECTION'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.enterText(find.byType(TextField), 'Diwali Classics');
      await tester.tap(find.text('Create'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Diwali Classics'), findsOneWidget);
      expect(find.text('0 ITEMS'), findsOneWidget);
      var stored = await prefs.getPersonalCollections();
      expect(stored!.any((c) => c.name == 'Diwali Classics'), isTrue);

      // 2. Open collection & Add Jewellery
      await tester.tap(find.text('Diwali Classics'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('This collection is empty'), findsOneWidget);

      await tester.tap(find.text('ADD JEWELLERY'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      await tester.tap(find.text('Maharani Kundan Haar'));
      await tester.pump(const Duration(milliseconds: 250));
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Maharani Kundan Haar'), findsOneWidget);
      stored = await prefs.getPersonalCollections();
      expect(
        stored!.firstWhere((c) => c.name == 'Diwali Classics').itemIds,
        contains('maharani-haar'),
      );

      // 3. Rename collection
      await tester.tap(find.byTooltip('Rename collection'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.enterText(find.byType(TextField), 'Diwali Heirlooms');
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Diwali Heirlooms'), findsOneWidget);

      // 4. Remove item from collection
      await tester.tap(find.byTooltip('Remove from collection'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('This collection is empty'), findsOneWidget);

      // 5. Delete collection
      await tester.tap(find.byTooltip('Delete collection'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      stored = await prefs.getPersonalCollections();
      expect(stored!.any((c) => c.name == 'Diwali Heirlooms'), isFalse);
    },
  );

  testWidgets(
    'Recently viewed records without duplicates, shows History page and clears locally',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'orniva_recently_viewed_ids': <String>['zoya-jhumkas', 'kaveri-kadas'],
      });
      final prefs = OrnivaPreferences();

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: prefs,
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 1,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Filter to 'Bangles' and open 'Kaveri 916 Bangles' detail page -> should deduplicate
      await tester.ensureVisible(find.text('Bangles').first);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Bangles').first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Kaveri 916 Bangles'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.tap(find.byTooltip('Back'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final recorded = await prefs.getRecentlyViewedIds();
      expect(recorded, isNotNull);
      expect(recorded!.first, 'kaveri-kadas');
      expect(recorded.where((id) => id == 'kaveri-kadas').length, 1);

      // Open dedicated Recently Viewed History screen from Profile
      await tester.tap(find.text('Profile'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(
        find.text('Recently Viewed History'),
        160,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Recently Viewed History'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('HISTORY'), findsOneWidget);
      expect(find.text('LATEST'), findsOneWidget);
      expect(find.text('Kaveri 916 Bangles'), findsOneWidget);

      // Clear History -> persists empty list locally and renders empty state
      await tester.tap(find.text('CLEAR'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Clear History'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(await prefs.getRecentlyViewedIds(), isEmpty);
      expect(find.text('No Recently Viewed Items'), findsOneWidget);
    },
  );

  testWidgets(
    'User profile supports name edit, photo options, preferences, designs & quiz achievements',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'orniva_patron_name': 'Meera',
        'orniva_quiz_completed_count': 1,
        'orniva_quiz_best_score': 4,
      });
      final prefs = OrnivaPreferences();

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: prefs,
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 4,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Profile name & live stat cards
      expect(find.text('Meera'), findsOneWidget);
      expect(find.text('Favourites'), findsOneWidget);
      expect(find.text('Collections'), findsOneWidget);
      expect(find.text('Created Designs'), findsOneWidget);
      expect(find.text('4/5'), findsOneWidget);
      expect(find.text('GOLD CONNOISSEUR'), findsOneWidget);

      // Edit Name saves locally
      await tester.tap(find.byTooltip('Edit name'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.enterText(find.byType(TextField), 'Kavya');
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Kavya'), findsOneWidget);
      expect(await prefs.getPatronName(), 'Kavya');

      // Open profile photo picker options sheet
      await tester.tap(find.text('CHANGE PHOTO'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Choose from Gallery'), findsOneWidget);
      expect(find.text('Take a Photograph'), findsOneWidget);
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // Customize preference saves locally
      final tamilNaduPref = find.text('Tamil Nadu');
      await tester.scrollUntilVisible(
        tamilNaduPref,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(tamilNaduPref);
      await tester.pump(const Duration(milliseconds: 250));
      final savedPrefs = await prefs.getUserPreferences();
      expect(savedPrefs.preferredRegion, 'Tamil Nadu');
    },
  );

  testWidgets(
    'CREATE YOUR OWN JEWELLERY supports all 5 types, templates and saving locally',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = OrnivaPreferences();

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: prefs,
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 2,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Create Your Own Jewellery'), findsOneWidget);
      for (final type in <String>[
        'Necklace',
        'Earrings',
        'Rings',
        'Bangles',
        'Anklets',
      ]) {
        expect(find.text(type), findsOneWidget);
      }

      // Switch to Earrings -> templates update to Bell Jhumka / Chandbali Drop
      await tester.tap(find.text('Earrings'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Bell Jhumka'), findsOneWidget);
      expect(find.text('Chandbali Drop'), findsOneWidget);

      await tester.ensureVisible(find.text('Chandbali Drop'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Chandbali Drop'));
      await tester.pump(const Duration(milliseconds: 250));

      // Switch backdrop to Blueprint
      await tester.ensureVisible(find.text('BLUEPRINT'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('BLUEPRINT'));
      await tester.pump(const Duration(milliseconds: 200));

      // Enter custom title & save design locally to Profile
      final nameField = find.byType(TextFormField);
      await tester.scrollUntilVisible(
        nameField,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(nameField, 'Priya Chandbalis');
      await tester.pump(const Duration(milliseconds: 200));

      final saveBtn = find.text('SAVE DESIGN TO PROFILE');
      await tester.scrollUntilVisible(
        saveBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(saveBtn);
      await tester.pump(const Duration(milliseconds: 300));

      final savedDesigns = await prefs.getCreatedDesigns();
      expect(savedDesigns, isNotEmpty);
      expect(savedDesigns.first.title, 'Priya Chandbalis');
      expect(savedDesigns.first.silhouette, 'Earrings');
      expect(savedDesigns.first.templateName, 'Chandbali Drop');
    },
  );

  testWidgets(
    'Jewellery Templates gallery shows 20 editable vector templates and opens selection in editor',
    (WidgetTester tester) async {
      expect(OrnivaTemplates.all.length, 20);
      for (final type in OrnivaTemplates.types) {
        expect(OrnivaTemplates.forType(type).length, 4);
      }

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{});
      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: OrnivaPreferences(),
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 2,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Open full 20-template vector gallery from Design Studio
      await tester.tap(find.byTooltip('Browse all templates'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('Jewellery Templates'), findsOneWidget);
      expect(find.byType(OrnivaDesignCanvas), findsWidgets);
      expect(find.text('Pearl Satlada'), findsOneWidget);

      // Select 'Pearl Satlada' -> returns & loads its vector layers into editor
      await tester.tap(find.text('Pearl Satlada'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('SEED FRINGE'), findsOneWidget);
      expect(find.textContaining('Loaded "Pearl Satlada"'), findsOneWidget);
    },
  );

  testWidgets(
    'Metal color customization supports all 5 metals and updates live canvas immediately',
    (WidgetTester tester) async {
      final requiredMetals = <String>[
        'Yellow Gold',
        'Rose Gold',
        'Silver',
        'Antique Gold',
        'White Gold',
      ];
      expect(
        OrnivaTemplates.metals.map((m) => m.name).toList(),
        equals(requiredMetals),
      );

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{});
      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: OrnivaPreferences(),
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 2,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Tap 'White Gold' and verify canvas metalColor updates immediately
      await tester.ensureVisible(find.text('White Gold'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('White Gold'));
      await tester.pump(const Duration(milliseconds: 250));

      final mainCanvas = tester.widget<OrnivaDesignCanvas>(
        find.byType(OrnivaDesignCanvas).first,
      );
      expect(mainCanvas.metalColor, OrnivaTemplates.metals[4].swatch);
      expect(find.text('White Gold (18K)'), findsOneWidget);

      // Tap 'Silver' and verify immediate canvas update
      await tester.ensureVisible(find.text('Silver'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Silver'));
      await tester.pump(const Duration(milliseconds: 250));
      final updatedCanvas = tester.widget<OrnivaDesignCanvas>(
        find.byType(OrnivaDesignCanvas).first,
      );
      expect(updatedCanvas.metalColor, OrnivaTemplates.metals[2].swatch);
      expect(find.text('Silver (925)'), findsOneWidget);
    },
  );

  testWidgets(
    'Gemstone customization supports all 5 gems, colour shades, placement and sizes live',
    (WidgetTester tester) async {
      final requiredStones = <String>[
        'Ruby',
        'Emerald',
        'Sapphire',
        'Pearl',
        'Diamond',
      ];
      expect(
        OrnivaTemplates.stones.map((s) => s.name).toList(),
        equals(requiredStones),
      );
      expect(
        OrnivaTemplates.stonePlacements,
        equals(<String>[
          'All Around',
          'Center Only',
          'Alternating',
          'Halo Cluster',
        ]),
      );
      expect(
        OrnivaTemplates.stoneSizes.map((s) => s.label).toList(),
        equals(<String>['Petite', 'Classic', 'Royal', 'Statement']),
      );

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{});
      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: OrnivaPreferences(),
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 2,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Verify all 5 gemstone options are visible when scrolling to Gemstone section
      await tester.scrollUntilVisible(
        find.text('Emerald'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      for (final gem in requiredStones) {
        expect(find.text(gem), findsOneWidget);
      }

      // Select Emerald -> pick Deep Forest shade
      await tester.tap(find.text('Emerald'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.scrollUntilVisible(
        find.text('Deep Forest'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Deep Forest'));
      await tester.pump(const Duration(milliseconds: 250));

      // Select placement: Halo Cluster
      await tester.scrollUntilVisible(
        find.text('Halo Cluster'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Halo Cluster'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Halo Cluster'));
      await tester.pump(const Duration(milliseconds: 250));

      // Select size: Statement
      await tester.scrollUntilVisible(
        find.text('Statement'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Statement'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Statement'));
      await tester.pump(const Duration(milliseconds: 250));

      final mainCanvas = tester.widget<OrnivaDesignCanvas>(
        find.byType(OrnivaDesignCanvas).first,
      );
      expect(mainCanvas.stoneColor, OrnivaTemplates.stones[1].shades[1].color);
      expect(mainCanvas.stonePlacement, 'Halo Cluster');
      expect(mainCanvas.stoneScale, OrnivaTemplates.stoneSizes[3].scale);
      expect(find.text('Emerald • Statement'), findsOneWidget);

      // Switch to Diamond -> Warm Rose shade updates canvas immediately
      await tester.ensureVisible(find.text('Diamond'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Diamond'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.ensureVisible(find.text('Warm Rose'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Warm Rose'));
      await tester.pump(const Duration(milliseconds: 250));

      final updatedCanvas = tester.widget<OrnivaDesignCanvas>(
        find.byType(OrnivaDesignCanvas).first,
      );
      expect(
        updatedCanvas.stoneColor,
        OrnivaTemplates.stones[4].shades[2].color,
      );
      expect(updatedCanvas.stonePlacement, 'Halo Cluster');
      expect(updatedCanvas.stoneScale, OrnivaTemplates.stoneSizes[3].scale);
    },
  );

  testWidgets(
    'Interactive design editor supports colours, decorative elements, patterns, undo, redo, reset, save and cancel',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = OrnivaPreferences();

      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: prefs,
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 2,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Starts clean / SAVED
      expect(find.text('SAVED'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      expect(find.text('Redo'), findsOneWidget);
      expect(find.text('Reset'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final initialCanvas = tester.widget<OrnivaDesignCanvas>(
        find.byType(OrnivaDesignCanvas).first,
      );
      final initialEnamel = initialCanvas.enamelColor;
      final initialPattern = initialCanvas.pattern;
      final initialFiligree = initialCanvas.filigreeTrim;

      // 1. Change enamel accent colour -> Peacock Teal
      await tester.scrollUntilVisible(
        find.text('Peacock Teal'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Peacock Teal'));
      await tester.pump(const Duration(milliseconds: 250));

      // 2. Change motif pattern -> Peacock
      await tester.scrollUntilVisible(
        find.text('Peacock'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Peacock'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Peacock'));
      await tester.pump(const Duration(milliseconds: 250));

      // 3. Toggle decorative element -> Filigree Halo Trim ON
      await tester.scrollUntilVisible(
        find.text('Filigree Halo Trim'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byType(Switch).at(1));
      await tester.pump(const Duration(milliseconds: 250));

      final editedCanvas = tester.widget<OrnivaDesignCanvas>(
        find.byType(OrnivaDesignCanvas).first,
      );
      expect(editedCanvas.enamelColor, OrnivaTemplates.enamelAccents[2].color);
      expect(editedCanvas.pattern, 'Peacock');
      expect(editedCanvas.filigreeTrim, isTrue);

      // Scroll back up to toolbar & check UNSAVED badge
      await tester.scrollUntilVisible(
        find.text('Undo'),
        -220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('UNSAVED'), findsOneWidget);

      // 4. Undo reverts Filigree Halo Trim, then Redo restores it
      await tester.tap(find.text('Undo'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester
            .widget<OrnivaDesignCanvas>(find.byType(OrnivaDesignCanvas).first)
            .filigreeTrim,
        initialFiligree,
      );

      await tester.tap(find.text('Redo'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester
            .widget<OrnivaDesignCanvas>(find.byType(OrnivaDesignCanvas).first)
            .filigreeTrim,
        isTrue,
      );

      // 5. Reset restores defaults (and Undo can restore the edited design)
      await tester.tap(find.text('Reset'));
      await tester.pump(const Duration(milliseconds: 250));
      final resetCanvas = tester.widget<OrnivaDesignCanvas>(
        find.byType(OrnivaDesignCanvas).first,
      );
      expect(resetCanvas.enamelColor, initialEnamel);
      expect(resetCanvas.pattern, initialPattern);
      expect(resetCanvas.filigreeTrim, initialFiligree);

      await tester.tap(find.text('Undo'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester
            .widget<OrnivaDesignCanvas>(find.byType(OrnivaDesignCanvas).first)
            .filigreeTrim,
        isTrue,
      );

      // 6. Save persists design locally and marks SAVED
      await tester.scrollUntilVisible(
        find.text('SAVE DESIGN TO PROFILE'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('SAVE DESIGN TO PROFILE'));
      await tester.pump(const Duration(milliseconds: 300));
      final saved = await prefs.getCreatedDesigns();
      expect(saved, isNotEmpty);
      expect(saved.first.pattern, 'Peacock');

      await tester.scrollUntilVisible(
        find.text('SAVED'),
        -220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('SAVED'), findsOneWidget);

      // 7. Make another edit then Cancel -> discards back to saved baseline
      await tester.scrollUntilVisible(
        find.text('Minimal'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Minimal'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Minimal'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester
            .widget<OrnivaDesignCanvas>(find.byType(OrnivaDesignCanvas).first)
            .pattern,
        'Minimal',
      );

      await tester.scrollUntilVisible(
        find.text('CANCEL CHANGES'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('CANCEL CHANGES'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        tester
            .widget<OrnivaDesignCanvas>(find.byType(OrnivaDesignCanvas).first)
            .pattern,
        'Peacock',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'My Designs gallery saves, views, exports PNG, reopens to edit in place, and deletes locally',
    (WidgetTester tester) async {
      // 1. Verify full CreatedDesign round-trip + filename sanitization
      const full = CreatedDesign(
        id: 'dsn_test_1',
        silhouette: 'Necklace',
        metalName: 'Rose Gold',
        purity: '18K',
        stoneName: 'Emerald',
        templateId: 'tpl-royal-choker',
        templateName: 'Royal Choker',
        enamelName: 'Peacock Teal',
        stoneShadeLabel: 'Deep Forest',
        stonePlacement: 'Halo Cluster',
        stoneSizeLabel: 'Royal',
        finish: 'Antique Patina',
        pattern: 'Peacock',
        customName: 'Ananya Bridal Haar',
        estimatedPriceInr: 245000,
        hasPearlDrops: true,
        dropCount: 9,
        filigreeTrim: true,
        kundanBeads: true,
        ornateness: 1.12,
        backdropName: 'Blueprint',
        createdAtIso: '2026-12-25T11:30:00Z',
      );
      final decoded = CreatedDesign.fromJson(full.toJson());
      expect(decoded.templateId, 'tpl-royal-choker');
      expect(decoded.enamelName, 'Peacock Teal');
      expect(decoded.stoneShadeLabel, 'Deep Forest');
      expect(decoded.stonePlacement, 'Halo Cluster');
      expect(decoded.stoneSizeLabel, 'Royal');
      expect(decoded.filigreeTrim, isTrue);
      expect(decoded.dropCount, 9);
      expect(decoded.backdropName, 'Blueprint');
      expect(
        OrnivaDesignExporter.buildFileName('Ananya Bridal Haar!'),
        'orniva_ananya_bridal_haar.png',
      );

      // 2. Verify high-res PNG capture helper produces valid PNG bytes
      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 240,
                height: 296,
                child: RepaintBoundary(
                  key: boundaryKey,
                  child: const OrnivaDesignCanvas(
                    jewelleryType: 'Necklace',
                    templateIndex: 0,
                    metalColor: Color(0xFFD9AE48),
                    stoneColor: Color(0xFF2B6B4F),
                    accentDrops: true,
                    dropCount: 7,
                    ornateness: 1.0,
                    finish: 'High Polish',
                    pattern: 'Peacock',
                    backdrop: StudioBackdrop.velvet,
                    title: 'Test Haar',
                    subtitle: '22K Gold',
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      final pngBytes = await tester.runAsync(
        () => OrnivaDesignExporter.captureBoundaryAsPng(
          boundaryKey,
          pixelRatio: 2.0,
        ),
      );
      expect(pngBytes, isNotNull);
      expect(pngBytes!.length, greaterThan(100));
      // PNG magic bytes: 89 50 4E 47
      expect(pngBytes.sublist(0, 4), equals(<int>[0x89, 0x50, 0x4E, 0x47]));

      // 3. Full My Designs gallery flow inside MainShellScreen
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = OrnivaPreferences();
      await prefs.setCreatedDesigns(<CreatedDesign>[full]);

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: prefs,
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 2,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Open My Designs gallery from Design Studio
      await tester.tap(find.textContaining('MY DESIGNS'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('My Designs'), findsOneWidget);
      expect(find.text('Ananya Bridal Haar'), findsOneWidget);

      // Tap card to open preview & export sheet
      await tester.tap(find.text('Ananya Bridal Haar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('EXPORT & SHARE PNG'), findsOneWidget);
      expect(find.text('PEACOCK TEAL'), findsOneWidget);
      expect(find.text('FILIGREE TRIM'), findsOneWidget);

      // Reopen design in Design Studio for editing
      await tester.tap(find.text('EDIT').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(
        find.text('Editing saved design — Save updates it in My Designs.'),
        findsOneWidget,
      );
      expect(find.text('Ananya Bridal Haar'), findsWidgets);

      // Save updates existing design in place (no duplicate created)
      await tester.scrollUntilVisible(
        find.text('UPDATE SAVED DESIGN'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('UPDATE SAVED DESIGN'));
      await tester.pump(const Duration(milliseconds: 300));
      final afterUpdate = await prefs.getCreatedDesigns();
      expect(afterUpdate.length, 1);
      expect(afterUpdate.first.id, 'dsn_test_1');

      // Reopen gallery and delete with confirmation
      await tester.scrollUntilVisible(
        find.textContaining('MY DESIGNS'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.textContaining('MY DESIGNS'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      await tester.tap(find.byTooltip('Delete design'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Delete Design?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(await prefs.getCreatedDesigns(), isEmpty);
      expect(find.text('No Saved Designs Yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Jewellery Quiz supports 3 difficulties, 4 options, instant feedback, progress and results page',
    (WidgetTester tester) async {
      // 1. Validate bank structure across all difficulties & topics
      expect(OrnivaQuizBank.all.length, 15);
      for (final level in QuizDifficulty.values) {
        final qs = OrnivaQuizBank.forDifficulty(level);
        expect(qs.length, 5);
        for (final q in qs) {
          expect(q.options.length, 4);
          expect(q.explanation.trim(), isNotEmpty);
        }
      }
      final topics = OrnivaQuizBank.all.map((q) => q.topic).toSet();
      expect(
        topics,
        containsAll(<String>[
          'Traditional Jewellery',
          'Materials',
          'History',
          'Regional Styles',
        ]),
      );

      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      int? returnedScore;
      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    returnedScore = await Navigator.of(context).push<int>(
                      MaterialPageRoute<int>(
                        builder: (_) => const JewelleryQuizScreen(),
                      ),
                    );
                  },
                  child: const Text('OPEN QUIZ'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('OPEN QUIZ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Difficulty picker renders all 3 levels cleanly at 360x640
      expect(find.text('Beginner'), findsOneWidget);
      expect(find.text('Intermediate'), findsOneWidget);
      expect(find.text('Connoisseur'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Choose Intermediate & start
      await tester.ensureVisible(find.text('Intermediate'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Intermediate'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.ensureVisible(find.text('START INTERMEDIATE QUIZ'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('START INTERMEDIATE QUIZ'));
      await tester.pump(const Duration(milliseconds: 300));

      final questions = OrnivaQuizBank.forDifficulty(
        QuizDifficulty.intermediate,
      );
      expect(find.text('QUESTION 1 OF 5'), findsOneWidget);
      expect(find.text('SCORE 0'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      // Answer Q1 correctly -> instant feedback & score 1
      await tester.tap(
        find.text(questions[0].options[questions[0].correctIndex]),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Correct! Well done.'), findsOneWidget);
      expect(find.text('SCORE 1'), findsOneWidget);
      await tester.ensureVisible(find.text('NEXT QUESTION'));
      await tester.tap(find.text('NEXT QUESTION'));
      await tester.pump(const Duration(milliseconds: 250));

      // Answer Q2 incorrectly -> instant feedback shows explanation
      final wrongIdx = (questions[1].correctIndex + 1) % 4;
      await tester.tap(find.text(questions[1].options[wrongIdx]));
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        find.textContaining('Incorrect — Correct answer:'),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('NEXT QUESTION'));
      await tester.tap(find.text('NEXT QUESTION'));
      await tester.pump(const Duration(milliseconds: 250));

      // Answer Q3..Q5 correctly
      for (int i = 2; i < questions.length; i++) {
        await tester.tap(
          find.text(questions[i].options[questions[i].correctIndex]),
        );
        await tester.pump(const Duration(milliseconds: 200));
        final btnLabel = i == questions.length - 1
            ? 'VIEW FINAL RESULTS'
            : 'NEXT QUESTION';
        await tester.ensureVisible(find.text(btnLabel));
        await tester.tap(find.text(btnLabel));
        await tester.pump(const Duration(milliseconds: 250));
      }

      // Final results page
      expect(find.text('4/5'), findsOneWidget);
      expect(find.text('80%'), findsWidgets);
      expect(find.text('Gold Connoisseur'), findsOneWidget);
      expect(find.text('Question Review'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Finish & return score to caller
      await tester.ensureVisible(find.text('DONE & SAVE SCORE'));
      await tester.tap(find.text('DONE & SAVE SCORE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(returnedScore, 4);
    },
  );

  testWidgets(
    'Guess the Jewellery uses real photos, 4 options, 3 difficulties, feedback, progress and results page',
    (WidgetTester tester) async {
      expect(OrnivaGuessGameBank.all.length, 17);
      for (final level in GuessDifficulty.values) {
        final rounds = OrnivaGuessGameBank.forDifficulty(level);
        expect(rounds.length, greaterThanOrEqualTo(5));
        for (final r in rounds) {
          expect(r.imageAsset.startsWith('assets/images/'), isTrue);
          expect(r.options.length, 4);
          expect(r.fact.trim(), isNotEmpty);
        }
      }

      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: const GuessJewelleryScreen(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      // All 3 difficulty levels visible cleanly at 360x640
      expect(find.text('Easy'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('Hard'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Select Hard (close-up zoom challenge) and start
      await tester.ensureVisible(find.text('Hard'));
      await tester.tap(find.text('Hard'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.ensureVisible(find.text('START HARD GAME'));
      await tester.tap(find.text('START HARD GAME'));
      await tester.pump(const Duration(milliseconds: 300));

      final rounds = OrnivaGuessGameBank.forDifficulty(GuessDifficulty.hard);
      expect(find.text('ROUND 1 OF 6'), findsOneWidget);
      expect(find.text('SCORE 0'), findsOneWidget);
      expect(find.text('CLOSE-UP CROP'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      // Toggle hint pill cleanly
      await tester.ensureVisible(find.text('SHOW HINT'));
      await tester.tap(find.text('SHOW HINT'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text(rounds[0].hint), findsOneWidget);

      // Answer Round 1 correctly -> instant feedback & score 1
      await tester.ensureVisible(
        find.text(rounds[0].options[rounds[0].correctIndex]),
      );
      await tester.tap(find.text(rounds[0].options[rounds[0].correctIndex]));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Correct! Great eye.'), findsOneWidget);
      expect(find.text('SCORE 1'), findsOneWidget);
      await tester.ensureVisible(find.text('NEXT PHOTO'));
      await tester.tap(find.text('NEXT PHOTO'));
      await tester.pump(const Duration(milliseconds: 250));

      // Answer Round 2 incorrectly -> instant feedback reveals correct answer
      final wrongIdx = (rounds[1].correctIndex + 1) % 4;
      await tester.ensureVisible(find.text(rounds[1].options[wrongIdx]));
      await tester.tap(find.text(rounds[1].options[wrongIdx]));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.textContaining('Incorrect — It is '), findsOneWidget);
      await tester.ensureVisible(find.text('NEXT PHOTO'));
      await tester.tap(find.text('NEXT PHOTO'));
      await tester.pump(const Duration(milliseconds: 250));

      // Complete remaining rounds correctly
      for (int i = 2; i < rounds.length; i++) {
        await tester.ensureVisible(
          find.text(rounds[i].options[rounds[i].correctIndex]),
        );
        await tester.tap(find.text(rounds[i].options[rounds[i].correctIndex]));
        await tester.pump(const Duration(milliseconds: 200));
        final btn = i == rounds.length - 1
            ? 'VIEW FINAL RESULTS'
            : 'NEXT PHOTO';
        await tester.ensureVisible(find.text(btn));
        await tester.tap(find.text(btn));
        await tester.pump(const Duration(milliseconds: 250));
      }

      // Final results page
      expect(find.text('5/6'), findsOneWidget);
      expect(find.text('83%'), findsWidgets);
      expect(find.text('Heritage Spotter'), findsOneWidget);
      expect(find.text('Round Review'), findsOneWidget);
      expect(find.text('PLAY AGAIN'), findsOneWidget);
      expect(find.text('LEVELS'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Daily Jewellery Facts section displays verified photo facts, filters, saves locally and supports share',
    (WidgetTester tester) async {
      expect(OrnivaCatalogue.dailyFacts.length, 12);
      final categories = OrnivaCatalogue.dailyFacts
          .map((f) => f.category)
          .toSet();
      expect(
        categories,
        containsAll(<String>[
          'History',
          'Materials',
          'Cultural Significance',
          'Craftsmanship',
        ]),
      );
      for (final fact in OrnivaCatalogue.dailyFacts) {
        expect(fact.imageAsset, isNotNull);
        expect(fact.imageAsset!.startsWith('assets/images/'), isTrue);
        expect(fact.sourceNote.trim(), isNotEmpty);
      }

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = OrnivaPreferences();

      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.light,
          home: MainShellScreen(
            preferences: prefs,
            isDarkMode: false,
            onToggleTheme: () {},
            initialIndex: 0,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Scroll to Daily Fact card on Home & open full Jewellery Facts archive
      await tester.scrollUntilVisible(
        find.text('ALL FACTS'),
        260,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('ALL FACTS'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('ALL FACTS'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('Daily Jewellery Facts'), findsOneWidget);
      expect(find.text('Why Polki Glows Softly'), findsOneWidget);
      expect(find.byTooltip('Share fact'), findsWidgets);
      expect(tester.takeException(), isNull);

      // Save first fact locally
      await tester.tap(find.byTooltip('Save fact').first);
      await tester.pump(const Duration(milliseconds: 250));
      final saved = await prefs.getSavedFactIds();
      expect(saved, contains('fact-polki-glow'));

      // Filter by Saved -> displays bookmarked fact
      await tester.ensureVisible(find.text('Saved').first);
      await tester.tap(find.text('Saved').first);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Why Polki Glows Softly'), findsOneWidget);

      // Unsave -> persists empty & renders helpful empty state
      await tester.tap(find.byTooltip('Remove saved fact').first);
      await tester.pump(const Duration(milliseconds: 250));
      expect(await prefs.getSavedFactIds(), isEmpty);
      expect(find.text('No Saved Facts Yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Dark mode persists locally and all essential data stays accessible offline',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'orniva_onboarding_completed': true,
        'orniva_dark_mode': true,
        'orniva_favourite_ids': <String>['maharani-haar'],
        'orniva_quiz_completed_count': 2,
        'orniva_quiz_best_score': 5,
        'orniva_saved_fact_ids': <String>['fact-polki-glow'],
      });
      final prefs = OrnivaPreferences();
      await prefs.setCreatedDesigns(<CreatedDesign>[
        const CreatedDesign(
          id: 'offline-dsn-1',
          silhouette: 'Necklace',
          metalName: 'Yellow Gold',
          purity: '22K',
          stoneName: 'Ruby',
          customName: 'Offline Heirloom Choker',
          createdAtIso: '2026-12-25T11:55:00Z',
        ),
      ]);

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        OrnivaApp(
          preferences: prefs,
          splashDuration: const Duration(milliseconds: 50),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 800));

      // App boots directly in persisted Dark Mode
      expect(find.byTooltip('Switch to Ivory Light'), findsOneWidget);

      // Toggle Dark -> Light live & verify local persistence
      await tester.tap(find.byTooltip('Switch to Ivory Light'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(await prefs.getDarkMode(), isFalse);
      expect(find.byTooltip('Switch to Velvet Dark'), findsOneWidget);

      // Toggle Light -> Dark back via Profile Appearance switch (live context.isDarkMode)
      await tester.tap(find.text('Profile'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.scrollUntilVisible(
        find.text('Appearance'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Warm Ivory (Light Mode)'), findsOneWidget);
      await tester.tap(find.text('Appearance'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(await prefs.getDarkMode(), isTrue);
      expect(find.text('Velvet Espresso (Dark Mode)'), findsOneWidget);

      // Verify 100% offline data banner & persisted state
      await tester.scrollUntilVisible(
        find.text('100% Offline Support'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('100% Offline Support'), findsOneWidget);
      expect(await prefs.getFavouriteIds(), equals(<String>['maharani-haar']));
      expect((await prefs.getQuizAchievements()).bestScore, 5);
      expect(
        await prefs.getSavedFactIds(),
        equals(<String>['fact-polki-glow']),
      );
      expect(
        (await prefs.getCreatedDesigns()).first.customName,
        'Offline Heirloom Choker',
      );
      expect(OrnivaCatalogue.items.length, 13);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Full 5-tab smoke test in Dark Mode at 360x640 reports zero runtime or overflow errors',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'orniva_favourite_ids': <String>['maharani-haar', 'devika-temple-set'],
        'orniva_recently_viewed_ids': <String>['kaveri-kadas'],
        'orniva_quiz_completed_count': 1,
        'orniva_quiz_best_score': 4,
      });
      final prefs = OrnivaPreferences();

      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrnivaTheme.dark,
          home: MainShellScreen(
            preferences: prefs,
            isDarkMode: true,
            onToggleTheme: () {},
            initialIndex: 0,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);

      // Visit every single bottom navigation tab on narrow 360x640 phone
      for (final tab in <String>[
        'Explore',
        'Design Studio',
        'Saved',
        'Profile',
        'Home',
      ]) {
        await tester.tap(find.text(tab).last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(
          tester.takeException(),
          isNull,
          reason:
              'Unexpected error or overflow on $tab tab (360x640 dark mode)',
        );
      }
    },
  );
}
