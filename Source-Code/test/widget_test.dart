import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orniva/app.dart';
import 'package:orniva/core/design_system.dart';
import 'package:orniva/core/storage/orniva_preferences.dart';
import 'package:orniva/features/design_system_showcase/design_system_showcase_screen.dart';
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

    // Let splash timer complete cleanly before teardown.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 800));
  });

  testWidgets(
      'New user routes from splash to onboarding and saves completion locally',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = OrnivaPreferences();

    await tester.pumpWidget(
      OrnivaApp(
        preferences: prefs,
        splashDuration: const Duration(milliseconds: 150),
      ),
    );

    // Advance past splash timer + silk transition into onboarding.
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Timeless Indian Craft'), findsOneWidget);
    expect(await prefs.isOnboardingCompleted(), isFalse);

    // Skip onboarding -> persists completion locally and navigates to Home.
    await tester.tap(find.text('SKIP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(await prefs.isOnboardingCompleted(), isTrue);
    expect(find.text('WELCOME BACK • ORNIVA'), findsOneWidget);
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

    expect(find.text('Timeless Indian Craft'), findsNothing);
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
