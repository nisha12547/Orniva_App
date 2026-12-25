import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/image_credits.dart';
import '../../core/design_system.dart';
import '../../core/storage/orniva_preferences.dart';
import '../../models/user_profile.dart';
import '../design_system_showcase/design_system_showcase_screen.dart';
import '../guess_game/guess_jewellery_screen.dart';
import '../splash/splash_screen.dart';
import 'heritage_quiz_sheet.dart';

/// Premium locally persisted **ORNIVA** User Profile screen.
///
/// Supports editing display name, picking & updating a real profile photograph
/// from device storage, customizing jewellery preferences, reviewing live
/// counts for favourites, collections, created designs & quiz achievements,
/// and launching the interactive Heritage Quiz.
class ProfileTab extends StatefulWidget {
  const ProfileTab({
    super.key,
    required this.preferences,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.savedCount,
    required this.collectionsCount,
    required this.createdDesigns,
    required this.quizAchievements,
    required this.userPreferences,
    this.viewedCount = 0,
    this.patronName = 'Guest',
    this.profilePhotoBase64,
    this.onUpdateName,
    this.onUpdatePhoto,
    this.onUpdateUserPreferences,
    this.onDeleteDesign,
    this.onQuizCompleted,
    this.onOpenSaved,
    this.onOpenStudio,
    this.onOpenMyDesigns,
    this.onEditDesign,
    this.onOpenHistory,
    this.onOpenRegional,
    this.onOpenComparison,
  });

  final OrnivaPreferences preferences;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final int savedCount;
  final int collectionsCount;
  final List<CreatedDesign> createdDesigns;
  final QuizAchievements quizAchievements;
  final OrnivaUserPreferences userPreferences;
  final int viewedCount;
  final String patronName;
  final String? profilePhotoBase64;
  final ValueChanged<String>? onUpdateName;
  final ValueChanged<String?>? onUpdatePhoto;
  final ValueChanged<OrnivaUserPreferences>? onUpdateUserPreferences;
  final ValueChanged<String>? onDeleteDesign;
  final ValueChanged<int>? onQuizCompleted;
  final VoidCallback? onOpenSaved;
  final VoidCallback? onOpenStudio;
  final VoidCallback? onOpenMyDesigns;
  final ValueChanged<CreatedDesign>? onEditDesign;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenRegional;
  final VoidCallback? onOpenComparison;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final ImagePicker _imagePicker = ImagePicker();

  Uint8List? get _photoBytes {
    final raw = widget.profilePhotoBase64;
    if (raw == null || raw.isEmpty) return null;
    try {
      return base64Decode(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> _editName() async {
    final updated = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(
        initialName: widget.patronName == 'Guest' ? '' : widget.patronName,
      ),
    );
    if (updated != null && mounted) {
      final clean = updated.trim().isEmpty ? 'Guest' : updated.trim();
      widget.onUpdateName?.call(clean);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Profile name updated to $clean'),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 82,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      final encoded = base64Encode(bytes);
      widget.onUpdatePhoto?.call(encoded);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Profile photograph updated'),
            duration: Duration(seconds: 2),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Unable to access photo picker on this device'),
            duration: Duration(seconds: 2),
          ),
        );
    }
  }

  void _openPhotoOptions() {
    final hasPhoto =
        widget.profilePhotoBase64 != null &&
        widget.profilePhotoBase64!.isNotEmpty;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final ext = sheetContext.ornivaColors;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.sm,
              OrnivaSpacing.xl,
              OrnivaSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'PROFILE PHOTOGRAPH',
                  style: OrnivaTypography.overline(color: ext.goldText),
                ),
                const SizedBox(height: OrnivaSpacing.xs),
                Text(
                  'Update Portrait',
                  style: sheetContext.textTheme.headlineSmall,
                ),
                const SizedBox(height: OrnivaSpacing.md),
                OrnivaInfoTile(
                  icon: Icons.photo_library_outlined,
                  title: 'Choose from Gallery',
                  subtitle: 'Select a photograph saved on your device.',
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickPhoto(ImageSource.gallery);
                  },
                ),
                const SizedBox(height: OrnivaSpacing.sm),
                OrnivaInfoTile(
                  icon: Icons.photo_camera_outlined,
                  title: 'Take a Photograph',
                  subtitle: 'Capture a fresh portrait using your camera.',
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickPhoto(ImageSource.camera);
                  },
                ),
                if (hasPhoto) ...<Widget>[
                  const SizedBox(height: OrnivaSpacing.sm),
                  OrnivaInfoTile(
                    icon: Icons.delete_outline_rounded,
                    title: 'Remove Photograph',
                    subtitle: 'Restore the default ORNIVA crest emblem.',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      widget.onUpdatePhoto?.call(null);
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _launchQuiz() async {
    final score = await showHeritageQuizSheet(context);
    if (score != null && mounted) {
      widget.onQuizCompleted?.call(score);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Heritage Quiz finished: $score/5'),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  void _launchGuessGame() {
    Navigator.of(context)
        .push(ornivaSilkRoute<int>(const GuessJewelleryScreen()));
  }

  Future<void> _replayWelcomeFlow() async {
    await widget.preferences.setOnboardingCompleted(false);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      ornivaSilkRoute<void>(
        SplashScreen(
          preferences: widget.preferences,
          isDarkMode: widget.isDarkMode,
          onToggleTheme: widget.onToggleTheme,
        ),
      ),
    );
  }

  void _openDesignSystem() {
    Navigator.of(context).push(
      ornivaSilkRoute<void>(
        DesignSystemShowcaseScreen(
          isDarkMode: widget.isDarkMode,
          onToggleTheme: widget.onToggleTheme,
        ),
      ),
    );
  }

  void _openImageCredits() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final ext = sheetContext.ornivaColors;
        return SafeArea(
          top: false,
          child: SizedBox(
            height: MediaQuery.sizeOf(sheetContext).height * 0.72,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                OrnivaSpacing.sm,
                OrnivaSpacing.xl,
                OrnivaSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'PHOTOGRAPH ATTRIBUTION',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'Image Credits & Licences',
                    style: sheetContext.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'Genuine photographs sourced from Wikimedia Commons & open museum archives.',
                    style: sheetContext.textTheme.bodySmall,
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  Expanded(
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: OrnivaImageCredits.all.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: OrnivaSpacing.sm),
                      itemBuilder: (context, index) {
                        final credit = OrnivaImageCredits.all[index];
                        return OrnivaCard(
                          padding: const EdgeInsets.all(OrnivaSpacing.md),
                          child: Row(
                            children: <Widget>[
                              OrnivaJewelleryImage(
                                assetPath: credit.assetPath,
                                width: 48,
                                height: 48,
                                borderRadius: OrnivaRadius.input,
                                fallbackIconSize: 22,
                              ),
                              const SizedBox(width: OrnivaSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      credit.title,
                                      style: context.textTheme.titleSmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${credit.author} • ${credit.license}',
                                      style: context.textTheme.bodySmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final photoBytes = _photoBytes;
    final prefs = widget.userPreferences;
    final badges = widget.quizAchievements.unlockedBadges;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PROFILE'),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.edit_outlined, color: ext.goldText),
            tooltip: 'Edit name',
            onPressed: _editName,
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          OrnivaSpacing.xl,
          OrnivaSpacing.sm,
          OrnivaSpacing.xl,
          OrnivaSpacing.section,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // 1. Luxury Profile Header Card with real selectable photo
            OrnivaCard(
              gradient: ext.heroGradient,
              elevated: true,
              borderColor: ext.goldAccent.withValues(alpha: 0.45),
              padding: OrnivaSpacing.cardPaddingLarge,
              child: Row(
                children: <Widget>[
                  GestureDetector(
                    onTap: _openPhotoOptions,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        Container(
                          width: 82,
                          height: 82,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: ext.goldAccent,
                              width: OrnivaBorder.medium,
                            ),
                            boxShadow: OrnivaShadows.goldGlow(context),
                          ),
                          child: ClipOval(
                            child: photoBytes != null
                                ? Image.memory(
                                    photoBytes,
                                    fit: BoxFit.cover,
                                    width: 76,
                                    height: 76,
                                  )
                                : ColoredBox(
                                    color: ext.goldTint,
                                    child: Center(
                                      child: OrnivaLogoEmblem(
                                        size: 46,
                                        color: ext.goldText,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: OrnivaColors.champagneGradient,
                              border: Border.all(
                                color: ext.cardSurface,
                                width: 1.8,
                              ),
                            ),
                            child: const Icon(
                              Icons.photo_camera_outlined,
                              size: 14,
                              color: OrnivaColors.espresso,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: OrnivaSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'MAISON MEMBER',
                          style: OrnivaTypography.hallmark(color: ext.goldText),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.patronName == 'Guest'
                              ? 'ORNIVA Patron'
                              : widget.patronName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${prefs.preferredStyle} • ${prefs.preferredRegion}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: OrnivaSpacing.sm,
                          children: <Widget>[
                            OrnivaTextButton(
                              label: 'Edit Name',
                              onPressed: _editName,
                            ),
                            OrnivaTextButton(
                              label: 'Change Photo',
                              onPressed: _openPhotoOptions,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: OrnivaSpacing.xl),

            // 2. 4-Card Live Stats Grid (Favourites, Collections, Created Designs, Quiz)
            Row(
              children: <Widget>[
                Expanded(
                  child: _ProfileStatCard(
                    icon: OrnivaIcons.wishlistFilled,
                    value: '${widget.savedCount}',
                    label: 'Favourites',
                    onTap: widget.onOpenSaved,
                  ),
                ),
                const SizedBox(width: OrnivaSpacing.md),
                Expanded(
                  child: _ProfileStatCard(
                    icon: Icons.collections_bookmark_outlined,
                    value: '${widget.collectionsCount}',
                    label: 'Collections',
                    onTap: widget.onOpenSaved,
                  ),
                ),
              ],
            ),
            const SizedBox(height: OrnivaSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: _ProfileStatCard(
                    icon: OrnivaIcons.sparkle,
                    value: '${widget.createdDesigns.length}',
                    label: 'Created Designs',
                    onTap: widget.onOpenMyDesigns ?? widget.onOpenStudio,
                  ),
                ),
                const SizedBox(width: OrnivaSpacing.md),
                Expanded(
                  child: _ProfileStatCard(
                    icon: OrnivaIcons.royal,
                    value:
                        '${widget.quizAchievements.bestScore}/${widget.quizAchievements.totalQuestions}',
                    label: 'Quiz Best',
                    onTap: _launchQuiz,
                  ),
                ),
              ],
            ),

            const SizedBox(height: OrnivaSpacing.xxl),

            // 3. Quiz Achievements Card
            OrnivaCard(
              padding: OrnivaSpacing.cardPaddingLarge,
              gradient: ext.heroGradient,
              borderColor: ext.goldAccent.withValues(alpha: 0.42),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(OrnivaIcons.royal, size: 18, color: ext.goldText),
                      const SizedBox(width: OrnivaSpacing.sm),
                      Expanded(
                        child: Text(
                          'QUIZ ACHIEVEMENTS',
                          style: OrnivaTypography.overline(color: ext.goldText)
                              .copyWith(fontSize: 9.8),
                        ),
                      ),
                      Text(
                        '${widget.quizAchievements.quizzesCompleted} played',
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: OrnivaSpacing.sm),
                  if (badges.isEmpty)
                    Text(
                      'Complete the Indian Jewellery Heritage Quiz to unlock heirloom badges.',
                      style: context.textTheme.bodySmall?.copyWith(height: 1.5),
                    )
                  else
                    Wrap(
                      spacing: OrnivaSpacing.xs + 2,
                      runSpacing: OrnivaSpacing.xs + 2,
                      children: badges
                          .map(
                            (b) => OrnivaBadge(
                              label: b,
                              icon: OrnivaIcons.hallmark,
                            ),
                          )
                          .toList(),
                    ),
                  const SizedBox(height: OrnivaSpacing.md),
                  OrnivaGoldButton(
                    label: widget.quizAchievements.quizzesCompleted == 0
                        ? 'Take Heritage Quiz'
                        : 'Retake Heritage Quiz',
                    icon: OrnivaIcons.sparkle,
                    onPressed: _launchQuiz,
                  ),
                  const SizedBox(height: OrnivaSpacing.sm),
                  OrnivaSecondaryButton(
                    label: 'Play Guess the Jewellery',
                    icon: Icons.photo_camera_outlined,
                    onPressed: _launchGuessGame,
                  ),
                ],
              ),
            ),

            // 4. Created Designs Saved Locally
            if (widget.createdDesigns.isNotEmpty) ...<Widget>[
              const SizedBox(height: OrnivaSpacing.xxl),
              OrnivaSectionHeader(
                overline: 'Design Studio',
                title: 'Created Designs',
                actionLabel: widget.onOpenMyDesigns != null
                    ? 'My Designs'
                    : 'New',
                onAction: widget.onOpenMyDesigns ?? widget.onOpenStudio,
              ),
              const SizedBox(height: OrnivaSpacing.md),
              for (final design in widget.createdDesigns) ...<Widget>[
                OrnivaInfoTile(
                  icon: OrnivaIcons.sparkle,
                  title: design.title,
                  subtitle:
                      '${design.purity} • ${design.stoneName} • ${design.pattern}',
                  onTap: widget.onEditDesign != null
                      ? () => widget.onEditDesign!(design)
                      : widget.onOpenMyDesigns,
                  trailing: widget.onDeleteDesign != null
                      ? OrnivaIconButton(
                          size: 30,
                          icon: OrnivaIcons.close,
                          iconColor: ext.mutedText,
                          hasBorder: false,
                          backgroundColor: ext.subtleSurface,
                          tooltip: 'Remove design',
                          onPressed: () => widget.onDeleteDesign!(design.id),
                        )
                      : null,
                ),
                const SizedBox(height: OrnivaSpacing.sm),
              ],
            ],

            const OrnivaOrnamentalDivider(verticalPadding: OrnivaSpacing.xl),

            // 5. Customizable Preferences
            const OrnivaSectionHeader(
              overline: 'Personalization',
              title: 'Your Preferences',
            ),
            const SizedBox(height: OrnivaSpacing.md),
            OrnivaCard(
              padding: OrnivaSpacing.cardPaddingLarge,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _PrefSelector(
                    label: 'PREFERRED STYLE',
                    options: OrnivaUserPreferences.styleOptions,
                    selected: prefs.preferredStyle,
                    onSelected: (val) => widget.onUpdateUserPreferences?.call(
                      prefs.copyWith(preferredStyle: val),
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  _PrefSelector(
                    label: 'FAVOURITE REGION',
                    options: OrnivaUserPreferences.regionOptions,
                    selected: prefs.preferredRegion,
                    onSelected: (val) => widget.onUpdateUserPreferences?.call(
                      prefs.copyWith(preferredRegion: val),
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  _PrefSelector(
                    label: 'PREFERRED METAL TONE',
                    options: OrnivaUserPreferences.metalOptions,
                    selected: prefs.preferredMetal,
                    onSelected: (val) => widget.onUpdateUserPreferences?.call(
                      prefs.copyWith(preferredMetal: val),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: OrnivaSpacing.xl),

            // 6. Maison Settings & Shortcuts
            const OrnivaSectionHeader(
              overline: 'App & Archive',
              title: 'Maison Settings',
            ),
            const SizedBox(height: OrnivaSpacing.md),
            OrnivaInfoTile(
              icon: context.isDarkMode
                  ? OrnivaIcons.darkMode
                  : OrnivaIcons.lightMode,
              title: 'Appearance',
              subtitle: context.isDarkMode
                  ? 'Velvet Espresso (Dark Mode)'
                  : 'Warm Ivory (Light Mode)',
              trailing: Switch(
                value: context.isDarkMode,
                onChanged: (_) => widget.onToggleTheme(),
              ),
              onTap: widget.onToggleTheme,
            ),
            if (widget.onOpenHistory != null) ...<Widget>[
              const SizedBox(height: OrnivaSpacing.md),
              OrnivaInfoTile(
                icon: Icons.history_rounded,
                title: 'Recently Viewed History',
                subtitle:
                    '${widget.viewedCount} unique ${widget.viewedCount == 1 ? 'ornament' : 'ornaments'} recorded locally.',
                onTap: widget.onOpenHistory,
              ),
            ],
            if (widget.onOpenRegional != null) ...<Widget>[
              const SizedBox(height: OrnivaSpacing.md),
              OrnivaInfoTile(
                icon: Icons.public_outlined,
                title: 'Regional Jewellery Explorer',
                subtitle: 'Browse ornaments across 10 Indian heritage states.',
                onTap: widget.onOpenRegional,
              ),
            ],
            if (widget.onOpenComparison != null) ...<Widget>[
              const SizedBox(height: OrnivaSpacing.md),
              OrnivaInfoTile(
                icon: Icons.compare_arrows_rounded,
                title: 'Compare Two Ornaments',
                subtitle: 'Side-by-side material, origin & heritage matrix.',
                onTap: widget.onOpenComparison,
              ),
            ],
            const SizedBox(height: OrnivaSpacing.md),
            OrnivaInfoTile(
              icon: OrnivaIcons.palette,
              title: 'ORNIVA Design System',
              subtitle: 'Explore colors, typography, cards & components.',
              onTap: _openDesignSystem,
            ),
            const SizedBox(height: OrnivaSpacing.md),
            OrnivaInfoTile(
              icon: OrnivaIcons.sparkle,
              title: 'Replay Splash & Onboarding',
              subtitle: 'Reset local onboarding state to view first launch.',
              onTap: _replayWelcomeFlow,
            ),
            const SizedBox(height: OrnivaSpacing.md),
            OrnivaInfoTile(
              icon: OrnivaIcons.heirloom,
              title: 'Image Credits & Licences',
              subtitle: 'Wikimedia Commons & museum open-access sources.',
              onTap: _openImageCredits,
            ),
            const SizedBox(height: OrnivaSpacing.md),
            const OrnivaInfoTile(
              icon: OrnivaIcons.lock,
              title: '100% Offline Support',
              subtitle: 'Catalogue, facts, theme, favourites, collections, quiz scores & custom designs work without internet.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OrnivaSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: ext.goldText),
          const SizedBox(height: OrnivaSpacing.sm),
          Text(
            value,
            style: OrnivaTypography.priceTag(
              fontSize: 26,
              color: context.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _PrefSelector extends StatelessWidget {
  const _PrefSelector({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: OrnivaTypography.hallmark(color: ext.goldText)),
        const SizedBox(height: OrnivaSpacing.sm),
        Wrap(
          spacing: OrnivaSpacing.xs + 2,
          runSpacing: OrnivaSpacing.xs + 2,
          children: options.map((opt) {
            final active = opt == selected;
            return OrnivaScaleTap(
              onTap: () => onSelected(opt),
              pressedScale: 0.95,
              child: AnimatedContainer(
                duration: OrnivaMotion.quick,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? (context.isDarkMode
                            ? OrnivaColors.darkChampagne
                            : OrnivaColors.richBrown)
                      : ext.subtleSurface,
                  borderRadius: OrnivaRadius.chip,
                  border: Border.all(
                    color: active ? Colors.transparent : ext.hairlineBorder,
                    width: OrnivaBorder.hairline,
                  ),
                ),
                child: Text(
                  opt,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: active
                        ? (context.isDarkMode
                              ? OrnivaColors.espresso
                              : OrnivaColors.pureIvory)
                        : ext.secondaryText,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile Name'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Your Name',
          hintText: 'e.g. Ananya',
        ),
        onSubmitted: (_) => Navigator.of(context).pop(_controller.text.trim()),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
