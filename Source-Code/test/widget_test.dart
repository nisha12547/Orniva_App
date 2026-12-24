import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orniva/app.dart';
import 'package:orniva/core/design_system.dart';
import 'package:orniva/core/storage/orniva_preferences.dart';
import 'package:orniva/features/design_system_showcase/design_system_showcase_screen.dart';
import 'package:orniva/features/onboarding/onboarding_screen.dart';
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

    // Complete onboarding via Get Started
    await tester.tap(find.text('GET STARTED'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(await prefs.isOnboardingCompleted(), isTrue);
    expect(find.text('WELCOME BACK • ORNIVA'), findsOneWidget);
  });

  testWidgets('Onboarding Skip persists completion locally and opens Home',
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
    expect(find.text('WELCOME BACK • ORNIVA'), findsOneWidget);
  });

  testWidgets('Onboarding renders cleanly on compact mobile viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(
      MaterialApp(
        theme: OrnivaTheme.light,
        home: OnboardingScreen(
          preferences: OrnivaPreferences(),
          isDarkMode: false,
          onToggleTheme: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Explore Traditional Jewellery'), findsOneWidget);
    expect(find.text('NEXT'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Returning user skips onboarding and goes straight to Home',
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
    expect(find.text('WELCOME BACK • ORNIVA'), findsOneWidget);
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
