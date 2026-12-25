import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/guess_jewellery_game.dart';

enum _GameStage { intro, playing, results }

/// Interactive **Guess the Jewellery** photo identification game using ORNIVA's
/// genuine Wikimedia Commons & museum-archive photographs.
///
/// Features 3 difficulty levels (`Easy`, `Medium`, `Hard` with zoomed detail
/// crops), 4 answer options per round, optional hints, instant visual &
/// educational feedback, live score & progress tracking, and a complete final
/// results page with photo review.
class GuessJewelleryScreen extends StatefulWidget {
  const GuessJewelleryScreen({
    super.key,
    this.initialDifficulty = GuessDifficulty.easy,
  });

  final GuessDifficulty initialDifficulty;

  @override
  State<GuessJewelleryScreen> createState() => _GuessJewelleryScreenState();
}

class _GuessJewelleryScreenState extends State<GuessJewelleryScreen> {
  static const List<String> _optionLetters = <String>['A', 'B', 'C', 'D'];

  late GuessDifficulty _difficulty = widget.initialDifficulty;
  _GameStage _stage = _GameStage.intro;
  late List<GuessJewelleryRound> _rounds =
      OrnivaGuessGameBank.forDifficulty(_difficulty);
  final List<int?> _answers = <int?>[];

  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _hintShown = false;

  void _selectDifficulty(GuessDifficulty difficulty) {
    setState(() {
      _difficulty = difficulty;
      _rounds = OrnivaGuessGameBank.forDifficulty(difficulty);
    });
  }

  void _startGame() {
    setState(() {
      _rounds = OrnivaGuessGameBank.forDifficulty(_difficulty);
      _answers
        ..clear()
        ..addAll(List<int?>.filled(_rounds.length, null));
      _index = 0;
      _score = 0;
      _selected = null;
      _hintShown = false;
      _stage = _GameStage.playing;
    });
  }

  void _chooseOption(int optionIndex) {
    if (_selected != null) return;
    setState(() {
      _selected = optionIndex;
      _answers[_index] = optionIndex;
      if (optionIndex == _rounds[_index].correctIndex) {
        _score++;
      }
    });
  }

  void _nextRound() {
    if (_index >= _rounds.length - 1) {
      setState(() => _stage = _GameStage.results);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _hintShown = false;
    });
  }

  String _rankTitle(int score, int total) {
    final ratio = total == 0 ? 0.0 : score / total;
    if (ratio == 1.0) return 'Eagle-Eyed Master';
    if (ratio >= 0.8) return 'Heritage Spotter';
    if (ratio >= 0.6) return 'Jewellery Enthusiast';
    return 'Rising Collector';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: OrnivaSpacing.md),
          child: Center(
            child: OrnivaIconButton(
              size: 38,
              icon: OrnivaIcons.arrowBack,
              tooltip: 'Close game',
              onPressed: () => Navigator.of(context).pop(
                _stage == _GameStage.results ? _score : null,
              ),
            ),
          ),
        ),
        title: const Text('GUESS THE JEWELLERY'),
        actions: <Widget>[
          if (_stage == _GameStage.playing)
            Padding(
              padding: const EdgeInsets.only(right: OrnivaSpacing.md),
              child: Center(
                child: OrnivaBadge(
                  label: 'SCORE $_score',
                  tone: OrnivaBadgeTone.champagne,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: switch (_stage) {
          _GameStage.intro => _buildIntro(context),
          _GameStage.playing => _buildRound(context),
          _GameStage.results => _buildResults(context),
        },
      ),
    );
  }

  Widget _buildIntro(BuildContext context) {
    final ext = context.ornivaColors;
    const previewAssets = <String>[
      'assets/images/jewellery/kundan_necklace.jpg',
      'assets/images/jewellery/gold_jhumka.jpg',
      'assets/images/jewellery/nath_nose_ring.jpg',
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        OrnivaSpacing.xl,
        OrnivaSpacing.md,
        OrnivaSpacing.xl,
        OrnivaSpacing.section,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const OrnivaBadge(
            label: 'PHOTO IDENTIFICATION GAME',
            icon: Icons.photo_camera_outlined,
          ),
          const SizedBox(height: OrnivaSpacing.xs + 2),
          Text(
            'Guess the Jewellery',
            style: context.textTheme.displaySmall?.copyWith(fontSize: 30),
          ),
          const SizedBox(height: 6),
          Text(
            'Examine genuine museum & archive photographs of traditional Indian ornaments and choose the right answer from four options.',
            style: context.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          const SizedBox(height: OrnivaSpacing.lg),

          // Genuine photograph preview triptych
          SizedBox(
            height: 92,
            child: Row(
              children: List<Widget>.generate(previewAssets.length, (i) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: i < previewAssets.length - 1
                          ? OrnivaSpacing.sm
                          : 0,
                    ),
                    child: ClipRRect(
                      borderRadius: OrnivaRadius.card,
                      child: OrnivaJewelleryImage(
                        assetPath: previewAssets[i],
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: OrnivaSpacing.xl),

          Text(
            'SELECT DIFFICULTY LEVEL',
            style: OrnivaTypography.overline(color: ext.goldText),
          ),
          const SizedBox(height: OrnivaSpacing.sm),
          for (final level in GuessDifficulty.values) ...<Widget>[
            _DifficultyOption(
              difficulty: level,
              selected: _difficulty == level,
              roundCount: OrnivaGuessGameBank.forDifficulty(level).length,
              onTap: () => _selectDifficulty(level),
            ),
            const SizedBox(height: OrnivaSpacing.md),
          ],
          const SizedBox(height: OrnivaSpacing.md),
          OrnivaGoldButton(
            label: 'Start ${_difficulty.label} Game',
            icon: OrnivaIcons.sparkle,
            onPressed: _startGame,
          ),
        ],
      ),
    );
  }

  Widget _buildRound(BuildContext context) {
    final ext = context.ornivaColors;
    final round = _rounds[_index];
    final isLast = _index == _rounds.length - 1;
    final progress = (_index + (_selected != null ? 1 : 0)) / _rounds.length;
    final isCorrect = _selected == round.correctIndex;
    final effectiveZoom =
        _selected != null ? 1.0 : round.difficulty.zoomScale;

    return SingleChildScrollView(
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
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'ROUND ${_index + 1} OF ${_rounds.length}',
                  style: OrnivaTypography.overline(color: ext.goldText),
                ),
              ),
              OrnivaBadge(
                label: _difficulty.label,
                tone: OrnivaBadgeTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: OrnivaSpacing.sm),
          ClipRRect(
            borderRadius: OrnivaRadius.chip,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: ext.subtleSurface,
              valueColor: AlwaysStoppedAnimation<Color>(ext.goldAccent),
            ),
          ),
          const SizedBox(height: OrnivaSpacing.lg),

          // Genuine photograph clue frame (zooms out upon answering on Hard)
          ClipRRect(
            borderRadius: OrnivaRadius.cardLarge,
            child: Container(
              height: 224,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(
                  color: ext.goldAccent.withValues(alpha: 0.45),
                  width: OrnivaBorder.hairline,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  AnimatedScale(
                    scale: effectiveZoom,
                    alignment: round.zoomAlignment,
                    duration: OrnivaMotion.standard,
                    curve: Curves.easeOutCubic,
                    child: OrnivaJewelleryImage(
                      assetPath: round.imageAsset,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (_difficulty == GuessDifficulty.hard && _selected == null)
                    const Positioned(
                      top: 10,
                      left: 10,
                      child: OrnivaBadge(
                        label: 'CLOSE-UP CROP',
                        tone: OrnivaBadgeTone.champagne,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: OrnivaSpacing.md),

          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  round.prompt,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontSize: 20,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: OrnivaSpacing.xs + 2),
          if (_selected == null)
            Align(
              alignment: Alignment.centerLeft,
              child: OrnivaTextButton(
                label: _hintShown ? 'Hide Hint' : 'Show Hint',
                trailingIcon: Icons.lightbulb_outline_rounded,
                onPressed: () => setState(() => _hintShown = !_hintShown),
              ),
            ),
          if (_hintShown && _selected == null) ...<Widget>[
            const SizedBox(height: OrnivaSpacing.xs),
            OrnivaCard(
              padding: const EdgeInsets.all(OrnivaSpacing.md),
              backgroundColor: ext.goldTint,
              borderColor: ext.goldAccent.withValues(alpha: 0.45),
              child: Row(
                children: <Widget>[
                  Icon(Icons.lightbulb_outline_rounded,
                      size: 17, color: ext.goldText),
                  const SizedBox(width: OrnivaSpacing.sm),
                  Expanded(
                    child: Text(
                      round.hint,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurface,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: OrnivaSpacing.md),

          // 4 Multiple-Choice Answer Options
          for (int i = 0; i < round.options.length; i++) ...<Widget>[
            _AnswerCard(
              letter: _optionLetters[i],
              label: round.options[i],
              isLocked: _selected != null,
              isSelected: _selected == i,
              isCorrect: i == round.correctIndex,
              onTap: () => _chooseOption(i),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
          ],

          // Instant feedback banner
          if (_selected != null) ...<Widget>[
            const SizedBox(height: OrnivaSpacing.md),
            OrnivaCard(
              padding: const EdgeInsets.all(OrnivaSpacing.md + 2),
              backgroundColor: isCorrect
                  ? ext.successContainer
                  : context.colorScheme.errorContainer,
              borderColor:
                  isCorrect ? ext.success : context.colorScheme.error,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    isCorrect
                        ? Icons.check_circle_rounded
                        : Icons.info_outline_rounded,
                    color: isCorrect ? ext.success : context.colorScheme.error,
                    size: 20,
                  ),
                  const SizedBox(width: OrnivaSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          isCorrect
                              ? 'Correct! Great eye.'
                              : 'Incorrect — It is ${round.options[round.correctIndex]}',
                          style: context.textTheme.labelMedium?.copyWith(
                            color: isCorrect
                                ? ext.success
                                : context.colorScheme.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          round.fact,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurface,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: OrnivaSpacing.xl),
          OrnivaGoldButton(
            label: isLast ? 'View Final Results' : 'Next Photo',
            trailingIcon: OrnivaIcons.arrowRight,
            onPressed: _selected == null ? null : _nextRound,
          ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final ext = context.ornivaColors;
    final total = _rounds.length;
    final missed = total - _score;
    final pct = total == 0 ? 0 : ((_score / total) * 100).round();
    final rank = _rankTitle(_score, total);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        OrnivaSpacing.xl,
        OrnivaSpacing.md,
        OrnivaSpacing.xl,
        OrnivaSpacing.section,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          OrnivaCard(
            gradient: ext.heroGradient,
            elevated: true,
            borderColor: ext.goldAccent.withValues(alpha: 0.45),
            padding: OrnivaSpacing.cardPaddingLarge,
            child: Column(
              children: <Widget>[
                OrnivaBadge(
                  label: '${_difficulty.label.toUpperCase()} GAME COMPLETE',
                  icon: OrnivaIcons.royal,
                ),
                const SizedBox(height: OrnivaSpacing.lg),
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ext.cardSurface,
                    border: Border.all(
                      color: ext.goldAccent,
                      width: 3,
                    ),
                    boxShadow: OrnivaShadows.goldGlow(context),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        '$_score/$total',
                        style: context.textTheme.displaySmall?.copyWith(
                          fontSize: 32,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$pct%',
                        style: OrnivaTypography.hallmark(color: ext.goldText),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: OrnivaSpacing.md),
                Text(
                  rank,
                  textAlign: TextAlign.center,
                  style: context.textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'You identified $_score out of $total traditional Indian ornaments correctly.',
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodySmall?.copyWith(height: 1.45),
                ),
                const SizedBox(height: OrnivaSpacing.lg),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _GameStat(
                        label: 'CORRECT',
                        value: '$_score',
                        color: ext.success,
                      ),
                    ),
                    Expanded(
                      child: _GameStat(
                        label: 'MISSED',
                        value: '$missed',
                        color: context.colorScheme.error,
                      ),
                    ),
                    Expanded(
                      child: _GameStat(
                        label: 'ACCURACY',
                        value: '$pct%',
                        color: ext.goldText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: OrnivaSpacing.xl),
          OrnivaGoldButton(
            label: 'Done',
            icon: Icons.check_circle_outline_rounded,
            onPressed: () => Navigator.of(context).pop(_score),
          ),
          const SizedBox(height: OrnivaSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: OrnivaSecondaryButton(
                  label: 'Play Again',
                  icon: Icons.refresh_rounded,
                  onPressed: _startGame,
                ),
              ),
              const SizedBox(width: OrnivaSpacing.sm),
              Expanded(
                child: OrnivaSecondaryButton(
                  label: 'Levels',
                  icon: Icons.tune_rounded,
                  onPressed: () => setState(() => _stage = _GameStage.intro),
                ),
              ),
            ],
          ),
          const SizedBox(height: OrnivaSpacing.xxl),
          const OrnivaSectionHeader(
            overline: 'Photo Breakdown',
            title: 'Round Review',
          ),
          const SizedBox(height: OrnivaSpacing.md),
          for (int i = 0; i < _rounds.length; i++) ...<Widget>[
            _RoundReviewTile(
              number: i + 1,
              round: _rounds[i],
              selectedIndex: _answers[i],
            ),
            const SizedBox(height: OrnivaSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _DifficultyOption extends StatelessWidget {
  const _DifficultyOption({
    required this.difficulty,
    required this.selected,
    required this.roundCount,
    required this.onTap,
  });

  final GuessDifficulty difficulty;
  final bool selected;
  final int roundCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OrnivaSpacing.md + 2),
      backgroundColor: selected ? ext.goldTint : ext.cardSurface,
      borderColor: selected ? ext.goldAccent : ext.hairlineBorder,
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? ext.goldAccent : ext.subtleSurface,
            ),
            child: Icon(
              switch (difficulty) {
                GuessDifficulty.easy => Icons.visibility_outlined,
                GuessDifficulty.medium => Icons.auto_awesome_outlined,
                GuessDifficulty.hard => Icons.zoom_in_rounded,
              },
              size: 21,
              color: selected ? OrnivaColors.espresso : ext.goldText,
            ),
          ),
          const SizedBox(width: OrnivaSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        difficulty.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: OrnivaSpacing.xs + 2),
                    OrnivaBadge(
                      label: difficulty.tagline,
                      tone: selected
                          ? OrnivaBadgeTone.champagne
                          : OrnivaBadgeTone.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  difficulty.subtitle,
                  style: context.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
                const SizedBox(height: 4),
                Text(
                  '$roundCount photos • 4 options each',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: ext.goldText,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({
    required this.letter,
    required this.label,
    required this.isLocked,
    required this.isSelected,
    required this.isCorrect,
    required this.onTap,
  });

  final String letter;
  final String label;
  final bool isLocked;
  final bool isSelected;
  final bool isCorrect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final bgColor = !isLocked
        ? ext.cardSurface
        : isCorrect
            ? ext.successContainer
            : isSelected
                ? context.colorScheme.errorContainer
                : ext.subtleSurface;
    final borderColor = !isLocked
        ? ext.hairlineBorder
        : isCorrect
            ? ext.success
            : isSelected
                ? context.colorScheme.error
                : ext.hairlineBorder;

    return OrnivaCard(
      onTap: isLocked ? null : onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: OrnivaSpacing.md,
        vertical: OrnivaSpacing.md,
      ),
      backgroundColor: bgColor,
      borderColor: borderColor,
      child: Row(
        children: <Widget>[
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: !isLocked
                  ? ext.subtleSurface
                  : isCorrect
                      ? ext.success
                      : isSelected
                          ? context.colorScheme.error
                          : ext.cardSurface,
            ),
            alignment: Alignment.center,
            child: Text(
              letter,
              style: context.textTheme.labelSmall?.copyWith(
                color: isLocked && (isCorrect || isSelected)
                    ? Colors.white
                    : context.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: OrnivaSpacing.md),
          Expanded(
            child: Text(
              label,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (isLocked && isCorrect)
            Icon(Icons.check_circle_rounded, size: 19, color: ext.success)
          else if (isLocked && isSelected)
            Icon(
              Icons.cancel_rounded,
              size: 19,
              color: context.colorScheme.error,
            ),
        ],
      ),
    );
  }
}

class _GameStat extends StatelessWidget {
  const _GameStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          value,
          style: context.textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: OrnivaTypography.hallmark(
            color: context.ornivaColors.mutedText,
          ).copyWith(fontSize: 8.8),
        ),
      ],
    );
  }
}

class _RoundReviewTile extends StatelessWidget {
  const _RoundReviewTile({
    required this.number,
    required this.round,
    required this.selectedIndex,
  });

  final int number;
  final GuessJewelleryRound round;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final correct = selectedIndex == round.correctIndex;
    return OrnivaCard(
      padding: const EdgeInsets.all(OrnivaSpacing.sm + 2),
      borderColor: correct
          ? ext.success.withValues(alpha: 0.45)
          : context.colorScheme.error.withValues(alpha: 0.45),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: OrnivaRadius.input,
            child: SizedBox(
              width: 58,
              height: 58,
              child: OrnivaJewelleryImage(
                assetPath: round.imageAsset,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: OrnivaSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      correct
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      size: 15,
                      color: correct ? ext.success : context.colorScheme.error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'ROUND $number',
                      style: OrnivaTypography.hallmark(
                        color: correct ? ext.success : context.colorScheme.error,
                      ).copyWith(fontSize: 8.8),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  round.options[round.correctIndex],
                  style: context.textTheme.titleSmall,
                ),
                if (!correct && selectedIndex != null)
                  Text(
                    'Your pick: ${round.options[selectedIndex!]}',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.error,
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  round.fact,
                  style: context.textTheme.bodySmall?.copyWith(height: 1.38),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
