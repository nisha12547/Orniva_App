import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orniva/app.dart';
import 'package:orniva/core/design_system.dart';
import 'package:orniva/core/storage/orniva_preferences.dart';
import 'package:orniva/features/design_system_showcase/design_system_showcase_screen.dart';
import 'package:orniva/features/onboarding/onboarding_screen.dart';
import 'package:orniva/features/shell/main_shell_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Splash screen displays ORNIVA logo and brand identity',
      (WidgetTester tester) async {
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

    // Slide 1
    expect(find.text('Explore Traditional Jewellery'), findsOneWidget);
    expect(find.text('NEXT'), findsOneWidget);
    expect(find.text('SKIP'), findsWidgets);

    // Advance to Slide 2 via Next
    await tester.tap(find.text('NEXT'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Create Your Own Jewellery'), findsOneWidget);

    // Advance to Slide 3 via Next
    await tester.tap(find.text('NEXT'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Discover Indian Heritage'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);

    // Complete onboarding via Get Started -> opens MainShellScreen
    await tester.tap(find.text('GET STARTED'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(await prefs.isOnboardingCompleted(), isTrue);
    expect(find.byType(OrnivaBottomNavBar), findsOneWidget);
    expect(find.text('WELCOME BACK • ORNIVA'), findsOneWidget);
  });

  testWidgets('Onboarding Skip persists completion locally and opens shell',
      (WidgetTester tester) async {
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
    expect(find.text('WELCOME BACK • ORNIVA'), findsOneWidget);
  });

  testWidgets('Returning user skips onboarding and opens 5-tab MainShellScreen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'orniva_onboarding_completed': true,
    });
    final prefs = OrnivaPreferences();

    await tester.pumpWidget(
      OrnivaApp(
        preferences: prefs,
        splashDuration: const Duration(milliseconds: 150),
      ),
    );

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Explore Traditional Jewellery'), findsNothing);
    expect(find.byType(OrnivaBottomNavBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Design Studio'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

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

    // Home tab visible
    expect(find.text('The Royal Polki Edit'), findsOneWidget);

    // Switch to Explore and select 'Temple' filter
    await tester.tap(find.text('Explore'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Traditional Collections'), findsOneWidget);

    await tester.tap(find.text('Temple'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('1 creation'), findsOneWidget);

    // Switch to Design Studio and choose 'Ruby'
    await tester.tap(find.text('Design Studio'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Craft Your Own Piece'), findsOneWidget);

    await tester.ensureVisible(find.text('Ruby'));
    await tester.tap(find.text('Ruby'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Accent Stone: Ruby'), findsOneWidget);

    // Switch to Saved tab
    await tester.tap(find.text('Saved'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('SAVED COLLECTION'), findsOneWidget);

    // Switch to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('ORNIVA Patron'), findsOneWidget);

    // Return to Explore -> filter state MUST be preserved ('1 creation')
    await tester.tap(find.text('Explore'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('1 creation'), findsOneWidget);

    // Return to Design Studio -> gemstone state MUST be preserved ('Ruby')
    await tester.tap(find.text('Design Studio'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Accent Stone: Ruby'), findsOneWidget);
  });

  testWidgets('Bottom navigation renders cleanly on compact mobile viewport',
      (WidgetTester tester) async {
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

    expect(find.text('Design Studio'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Design system showcase renders core components and theme toggle',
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
      Theme.of(tester.element(find.byWidget(scaffold))).scaffoldBackgroundColor,
      OrnivaColors.darkScaffold,
    );
  });
}
