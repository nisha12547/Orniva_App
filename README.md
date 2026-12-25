# ORNIVA — Traditional Indian Jewellery Heritage & Design App

**ORNIVA** is a Flutter-based, 100% offline-first luxury mobile application for exploring traditional Indian jewellery, discovering regional craftsmanship across Indian states, designing bespoke ornaments with live vector customization, testing heritage knowledge through interactive games, and managing personal collections locally on-device.

---

## Application Details

| Detail | Value |
| :--- | :--- |
| **Application Name** | **ORNIVA** |
| **Application ID** | `com.example.orniva` |
| **Flutter Project Name** | `orniva` |
| **Version** | `1.0.0+1` |
| **Platform Targets** | Android, Web |
| **Framework & Language** | Flutter `3.50.3` (stable) • Dart `3.14.3` |
| **Architecture & Backend** | 100% Offline-First (Local `SharedPreferences` — no MongoDB, Node.js, Express, or remote backend) |
| **Release APK Path** | `Source-Code/build/app/outputs/flutter-apk/app-release.apk` (`57.35 MB`) |
| **Release APK SHA-256** | `9B3D8608B0445C5A85647F9B3DD83C55986695036764D852525368AEE0807409` |

---

## Target End Users

ORNIVA is designed for a diverse audience interested in traditional Indian jewellery and design:

- **Jewellery Enthusiasts & Admirers** — Users who want to explore classic ornaments, purity hallmarks (BIS 916), gemstone lore, and cultural symbolism in a calm, editorial experience.
- **Brides, Grooms & Families** — Wedding shoppers comparing traditional ornaments side by side, curating bridal trousseau collections, saving favourites, and planning regional pairings (e.g., Kundan, Temple Gold, Nath, Kasumala).
- **Aspiring Designers & Creative Users** — Users who want to design their own necklaces, earrings, rings, bangles, and anklets using editable layered vector templates, live metal/enamel/gemstone customization, and high-resolution PNG export.
- **Students, Educators & Heritage Researchers** — Learners studying Indian craftsmanship, metallurgy, Mughal/Rajput/Chola court lineages, and state-wise regional jewellery traditions through verified facts, quizzes, and photo-identification games.
- **Gift Buyers & Collectors** — Users seeking organized offline references to compare designs, track recently viewed pieces, and bookmark favourite heirlooms without needing an internet connection or login account.

---

## Features

### 1. Luxury Design System, Branding & Navigation
- **Premium Aesthetic**: Champagne gold, warm ivory, cream, beige, and espresso brown palette inspired by heritage Indian jewellery houses, paired with **Velvet Espresso Dark Mode**.
- **Typography**: Editorial pairing of `Cormorant Garamond` (display & headings) and `Plus Jakarta Sans` (UI, body copy & specifications).
- **Animated Splash Screen**: Custom self-drawing metallic ORNIVA emblem, halo rings, shimmer reveal, and seamless native Android launch splash (`#140D09` velvet backdrop) with zero white flash.
- **Responsive Onboarding**: 3-slide visual introduction explaining *Explore Traditional Jewellery*, *Create Your Own Jewellery*, and *Discover Indian Heritage*, with **Skip**, **Next**, and **Get Started** controls and local completion persistence.
- **5-Tab Persistent Bottom Navigation**: `IndexedStack`-powered navigation across **Home**, **Explore**, **Design Studio**, **Saved**, and **Profile**, preserving scroll position and active state when switching tabs.

### 2. Home Dashboard & Curated Discovery
- Personalized time-of-day greeting (editable and saved locally).
- Quick search bar routing directly to the instant search screen.
- Featured Jewellery editorial carousel with wishlist heart toggle.
- Popular Categories strip covering all **9 traditional categories**.
- Trending Collections banners.
- Regional Jewellery Atlas invitation card.
- Daily Jewellery Fact card with genuine photograph, local bookmark toggle, share button, **All Facts**, and **Next Fact** cycling.
- Recently Viewed strip with **View All** and **Clear History**.
- Recommended Designs curated grid and quick shortcuts to Design Studio & Comparison.

### 3. Genuine Photographs & Asset Attribution
- Uses **14 genuine, verified Wikimedia Commons & museum-archive photographs** organized locally in `Source-Code/assets/images/onboarding/` (3) and `Source-Code/assets/images/jewellery/` (11).
- Zero AI-generated/synthetic images and zero broken or remote image URLs.
- Complete attribution, licence, and source records maintained in `Source-Code/assets/images/IMAGE_CREDITS.md` and viewable in-app under **Profile → Image Credits & Licences**.
- Unified `OrnivaJewelleryImage` widget with `gaplessPlayback`, shimmer loading placeholder, smooth fade-in, and `OrnivaLogoEmblem` fallback.

### 4. Categories, Catalogue & Detailed Heritage Pages
- **9 Jewellery Categories**: *Necklaces*, *Earrings*, *Bangles*, *Rings*, *Anklets*, *Nose Rings*, *Maang Tikka*, *Waist Belts*, and *Bridal Jewellery*.
- **Two-Column Catalogue**: 13 curated traditional Indian ornaments displaying genuine photos, name, category, region, hallmark, and price/weight details.
- **Jewellery Detail Screen**: Zoomable `Hero` lightbox viewer (`InteractiveViewer`), origin, region, material, craft technique, history, cultural significance, traditional uses, interesting facts, favourite sync, share, **Compare**, **Add to Collection**, related jewellery, and similar designs.

### 5. Search, Multi-Filters & Sorting
- **Instant Local Search**: Search by jewellery name, category, material, and region, with live suggestions, scope chips, persisted recent searches, and one-tap clear (`×`).
- **Multi-Select Filters & Sorting**: Combine filters for category, material, region, and occasion; sort by *Recently Added*, *A–Z*, or *Z–A*; view active filter badges; and clear all selections immediately.

### 6. Regional Jewellery Explorer & Side-by-Side Comparison
- **Regional Heritage Atlas**: Covers **10 Indian states/regions** (*Tamil Nadu*, *Kerala*, *Karnataka*, *Rajasthan*, *Gujarat*, *Maharashtra*, *West Bengal*, *Jammu & Kashmir*, *Uttar Pradesh & Delhi*, and *Telangana & Deccan*) with zone filters and state detail pages.
- **Jewellery Comparison**: Select any two ornaments side by side with aligned comparison cards covering photographs, origin & region, materials, design characteristics, and cultural significance — plus swap, remove, and searchable picker controls.

### 7. Favourites, Personal Collections & Recently Viewed History
- **Favourites**: Persistent local wishlist with **Grid/List** view switcher, undo removal, compare pair shortcut, and empty states.
- **Personal Jewellery Collections**: Create named collections, add/remove pieces, rename, and delete collections — stored locally as JSON with 2×2 photo collage thumbnails and item counts.
- **Recently Viewed History**: Automatically records unique viewed items (deduplicated, latest first, capped at 20), shown on Home and a dedicated History screen with a **Clear History** confirmation flow.

### 8. User Profile
- Editable patron display name persisted locally.
- Real profile photograph selection via device **Gallery** or **Camera** (`image_picker`), stored locally as base64.
- Customizable preferences for preferred style, favourite region, and preferred metal tone.
- Live stat cards for **Favourites**, **Collections**, **Created Designs**, and **Quiz Best Score**.
- Quick shortcuts to **My Designs**, **Heritage Quiz**, **Guess the Jewellery**, **Recently Viewed History**, **Regional Explorer**, **Comparison**, **Design System Showcase**, **Image Credits**, and **Appearance** toggle.

### 9. Bespoke Design Studio (*Create Your Own Jewellery*)
- **5 Ornament Types**: *Necklace*, *Earrings*, *Rings*, *Bangles*, and *Anklets*.
- **20 Editable Layered Vector Templates** (4 per type), rendered live via `CustomPainter` (not static photographs), plus a browsable full-screen Templates gallery.
- **Metal & Enamel Colour Customization**:
  - 5 metallic shader finishes: *Yellow Gold (22K)*, *Rose Gold (18K)*, *Silver (925)*, *Antique Gold (22K)*, and *White Gold (18K)*.
  - 6 Meenakari/enamel inlay accents: *None*, *Crimson Meena*, *Peacock Teal*, *Royal Cobalt*, *Emerald Enamel*, and *Ivory Lacquer*.
- **Gemstone Customization**:
  - 5 gemstones: *Ruby*, *Emerald*, *Sapphire*, *Pearl*, and *Diamond* — each with **3 selectable colour shades**.
  - 4 placement modes: *All Around*, *Center Only*, *Alternating*, and *Halo Cluster*.
  - 4 supported sizes: *Petite*, *Classic*, *Royal*, and *Statement*.
- **Patterns, Finishes & Decorative Elements**:
  - 4 distinct vector motif patterns: *Floral*, *Geometric*, *Peacock*, and *Minimal*.
  - 3 surface finishes: *High Polish*, *Matte Brushed*, and *Antique Patina*.
  - Toggles & sliders for *Accent Pearl Drops*, *Gem / Pearl Density*, *Filigree Halo Trim*, *Kundan Granulation Beads*, and *Ornateness Scale*.
  - 3 drafting backdrops: *Velvet*, *Ivory*, and *Blueprint*.
- **Interactive Editing Controls**: Full 40-step **Undo / Redo** history stack, **Reset**, **Save** (create or update existing design in place), **Cancel Changes**, live `UNSAVED`/`SAVED` badge, custom title/engraving input, **Surprise Me** randomizer, and live INR artisan estimate.
- **My Designs Gallery & High-Res PNG Export**: Filter saved creations by type, inspect full previews, reopen & edit in place, delete with confirmation, capture `3.0×` high-resolution PNG images (`RepaintBoundary`), and share via the native mobile share sheet (`share_plus`).

### 10. Interactive Learning & Games
- **Indian Jewellery Quiz**: 15 curated questions across **3 difficulty levels** (*Beginner*, *Intermediate*, *Connoisseur*), covering *Traditional Jewellery*, *Materials*, *History*, and *Regional Styles*. Includes 4 answer options (`A`–`D`), instant colour/icon feedback with educational explanations, live progress bar and score, final results medallion, rank title, question review, and local achievement badges.
- **Guess the Jewellery (Photo Game)**: 17 rounds powered by ORNIVA's genuine bundled museum/Wikimedia photographs across **3 difficulty levels** (*Easy*, *Medium*, and *Hard* with `1.48×` close-up detail crops that zoom out on reveal). Includes optional **Show Hint** toggle, 4 options, instant feedback, live score/progress, and a final photo round review page.
- **Daily Jewellery Facts Archive**: 12 verified facts across *History*, *Materials*, *Cultural Significance*, and *Craftsmanship* paired with genuine photographs, source notes, category filter chips (including *Saved*), local bookmark persistence, and native share sheet export.

### 11. Light/Dark Theme & Full Offline Support
- Complete Material 3 **Warm Ivory (Light)** and **Velvet Espresso (Dark)** themes with live `context.isDarkMode` synchronization across Home, Profile, and pushed screens.
- Selected theme persists locally across app restarts.
- **Zero network dependency**: All catalogue records, 14 photographs, favourites, personal collections, recently viewed history, profile & photo, preferences, quiz scores, saved facts, customized designs, and theme preference work completely offline.

---

## Technology Stack & Packages

| Package | Purpose |
| :--- | :--- |
| `flutter` / `material_ui` | Core UI framework & Material 3 design system |
| `google_fonts` (`^9.0.0`) | `Cormorant Garamond` & `Plus Jakarta Sans` typography |
| `shared_preferences` (`^2.5.6`) | Local offline persistence for all user data |
| `image_picker` (`^1.2.4`) | Selecting/capturing profile photographs from device |
| `share_plus` (`^13.3.1`) | Native mobile share sheet for PNG design exports & facts |

> Unused dependencies (such as `cupertino_icons`) and legacy files have been removed during optimization.

---

## Local Data Stored On-Device (`SharedPreferences`)

- `orniva_onboarding_completed` — Onboarding completion status
- `orniva_dark_mode` — Saved Light / Dark theme preference
- `orniva_patron_name` — User display name
- `orniva_profile_photo_base64` — Selected profile photograph
- `orniva_user_preferences` — Style, region & metal preferences
- `orniva_favourite_ids` — Saved favourite ornament IDs
- `orniva_personal_collections` — Personal collections & member items (JSON)
- `orniva_recently_viewed_ids` — Deduplicated browsing history (up to 20 items)
- `orniva_recent_searches` — Recent search queries
- `orniva_created_designs` — Saved Design Studio creations (full parameters JSON)
- `orniva_quiz_completed_count` / `orniva_quiz_best_score` — Quiz progress & high score
- `orniva_saved_fact_ids` — Bookmarked Daily Jewellery Facts

---

## Folder Structure

```text
Common-Template/
├── README.md                              # Project documentation (this file)
└── Source-Code/                           # Flutter application root
    ├── pubspec.yaml                       # Dependencies & bundled assets
    ├── android/                           # Android config, ORNIVA label, adaptive icons & splash
    ├── assets/images/
    │   ├── IMAGE_CREDITS.md               # Source, author & licence log for all photos
    │   ├── jewellery/                     # 11 genuine traditional ornament photographs
    │   └── onboarding/                    # 3 genuine heritage onboarding photographs
    ├── lib/
    │   ├── main.dart                      # App entry point
    │   ├── app.dart                       # Root MaterialApp, persisted theme & routing
    │   ├── core/
    │   │   ├── constants/image_credits.dart
    │   │   ├── design_system.dart
    │   │   ├── storage/orniva_preferences.dart
    │   │   ├── theme/                     # Colors, icons, shadows, spacing, themes, typography
    │   │   └── utils/                     # Filters, search & PNG exporter
    │   ├── models/                        # Jewellery, regional, templates, collections, profile, quiz, game
    │   ├── widgets/                       # Shared luxury UI components & CustomPainter canvas
    │   └── features/
    │       ├── splash/                    # Animated splash screen
    │       ├── onboarding/                # 3-slide responsive onboarding
    │       ├── shell/                     # 5-tab bottom navigation shell
    │       ├── home/                      # Editorial Home dashboard
    │       ├── explore/                   # Catalogue grid, filters & sorting
    │       ├── categories/                # Category collection screen
    │       ├── catalogue/                 # Ornament detail screen & zoom lightbox
    │       ├── search/                    # Instant search & recent queries
    │       ├── regional/                  # 10-state Regional Jewellery Explorer
    │       ├── comparison/                # Side-by-side comparison screen
    │       ├── saved/                     # Favourites & personal collections
    │       ├── collections/               # Collection detail & CRUD management
    │       ├── history/                   # Recently viewed history screen
    │       ├── profile/                   # User profile, photo picker & preferences
    │       ├── design_studio/             # Editor, 20 templates gallery & My Designs gallery
    │       ├── quiz/                      # Multi-difficulty Indian Jewellery Quiz
    │       ├── guess_game/                # Photo-based Guess the Jewellery game
    │       ├── facts/                     # Daily Jewellery Facts archive
    │       └── design_system_showcase/    # Live UI design system gallery
    └── test/widget_test.dart              # 29 comprehensive automated widget tests
```

---

## Verification & Quality Status

All checks pass on the latest build:
- **Formatting**: `dart format lib test` (58 files formatted)
- **Static Analysis**: `flutter analyze` — `No issues found!`
- **Automated Tests**: `flutter test` — **29/29 tests passed** (covering Splash, Onboarding, Home, Bottom Nav, Design System, Image Fallback, 9 Categories, Catalogue & Details, Search, Filters & Sort, Regional Explorer, Comparison, Favourites, Collections, Recently Viewed, Profile, Design Studio, 20 Templates, 5 Metals, 5 Gemstones, Undo/Redo/Reset/Save/Cancel, My Designs & PNG Export, Quiz, Guess the Jewellery, Daily Facts, Dark Mode & Offline Persistence, and 360×640 5-tab Dark Mode smoke test)
- **Release Web Build**: `flutter build web --release` — succeeded (`Wasm dry run succeeded`)
- **Release Android APK**: `flutter build apk --release` — succeeded (`57.35 MB`, `MaterialIcons` tree-shaken `99.4%`)

---

## Running & Installing the Application

Run all Flutter commands from `Common-Template/Source-Code`:

```powershell
cd Common-Template\Source-Code
flutter pub get
flutter test
flutter run -d chrome --web-port=8080   # Run on Web
flutter run                              # Run on connected Android device / emulator
flutter build apk --release              # Build Android release APK
```

### Installing the Release APK on Android
1. **Manual transfer**: Copy `Common-Template\Source-Code\build\app\outputs\flutter-apk\app-release.apk` to your phone, tap it in the **Files** app, allow **Install unknown apps** if prompted, and tap **Install**.
2. **Via ADB (USB Debugging enabled)**:
   ```powershell
   adb install -r "Common-Template\Source-Code\build\app\outputs\flutter-apk\app-release.apk"
   ```

> **Note**: The release APK is currently signed with the default Flutter template debug key for testing and demonstration. Configure a private release keystore in `android/app/build.gradle.kts` before publishing to Google Play.
