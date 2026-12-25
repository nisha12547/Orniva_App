import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_quiz.dart';

enum _QuizStage { intro, playing, results }

/// Full interactive **ORNIVA** Indian Jewellery Quiz experience.
///
/// Features 3 difficulty levels (`Beginner`, `Intermediate`, `Connoisseur`),
/// 4 multiple-choice options per question, instant visual & educational
/// feedback, live score and progress tracking, and a complete final results
/// page with answer review. Pops returning the achieved score (`int`).
class JewelleryQuizScreen extends StatefulWidget {
  const JewelleryQuizScreen({
    super.key,
    this.initialDifficulty = QuizDifficulty.beginner,
  });

  final QuizDifficulty initialDifficulty;

  @override
  State<JewelleryQuizScreen> createState() => _JewelleryQuizScreenState();
}

class _JewelleryQuizScreenState extends State<JewelleryQuizScreen> {
  static const List<String> _optionLetters = <String>['A', 'B', 'C', 'D'];

  late QuizDifficulty _difficulty = widget.initialDifficulty;
  _QuizStage _stage = _QuizStage.intro;
  late List<JewelleryQuizQuestion> _questions =
      OrnivaQuizBank.forDifficulty(_difficulty);
  final List<int?> _answers = <int?>[];

  int _index = 0;
  int _score = 0;
  int? _selected;

  void _selectDifficulty(QuizDifficulty difficulty) {
    setState(() {
      _difficulty = difficulty;
      _questions = OrnivaQuizBank.forDifficulty(difficulty);
    });
  }

  void _startQuiz() {
    setState(() {
      _questions = OrnivaQuizBank.forDifficulty(_difficulty);
      _answers
        ..clear()
        ..addAll(List<int?>.filled(_questions.length, null));
      _index = 0;
      _score = 0;
      _selected = null;
      _stage = _QuizStage.playing;
    });
  }

  void _chooseOption(int optionIndex) {
    if (_selected != null) return;
    setState(() {
      _selected = optionIndex;
      _answers[_index] = optionIndex;
      if (optionIndex == _questions[_index].correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_index >= _questions.length - 1) {
      setState(() => _stage = _QuizStage.results);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
    });
  }

  String _rankTitle(int score, int total) {
    final ratio = total == 0 ? 0.0 : score / total;
    if (ratio == 1.0) return 'ORNIVA Grand Master';
    if (ratio >= 0.8) return 'Gold Connoisseur';
    if (ratio >= 0.6) return 'Heritage Scholar';
    return 'Curious Collector';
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
              tooltip: 'Close quiz',
              onPressed: () {
                Navigator.of(context).pop(
                  _stage == _QuizStage.results ? _score : null,
                );
              },
            ),
          ),
        ),
        title: const Text('JEWELLERY QUIZ'),
        actions: <Widget>[
          if (_stage == _QuizStage.playing)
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
          _QuizStage.intro => _buildIntro(context),
          _QuizStage.playing => _buildQuestion(context),
          _QuizStage.results => _buildResults(context),
        },
      ),
    );
  }

  Widget _buildIntro(BuildContext context) {
    final ext = context.ornivaColors;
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
            label: 'INDIAN HERITAGE CHALLENGE',
            icon: OrnivaIcons.royal,
          ),
          const SizedBox(height: OrnivaSpacing.xs + 2),
          Text(
            'Test Your Jewellery Knowledge',
            style: context.textTheme.displaySmall?.copyWith(fontSize: 30),
          ),
          const SizedBox(height: 6),
          Text(
            'Explore traditional ornaments, precious materials, royal history and regional crafts across three difficulty levels.',
            style: context.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          const SizedBox(height: OrnivaSpacing.md),
          Wrap(
            spacing: OrnivaSpacing.xs + 2,
            runSpacing: OrnivaSpacing.xs + 2,
            children: const <Widget>[
              OrnivaBadge(
                label: 'Traditional Jewellery',
                tone: OrnivaBadgeTone.neutral,
              ),
              OrnivaBadge(
                label: 'Materials',
                tone: OrnivaBadgeTone.neutral,
              ),
              OrnivaBadge(
                label: 'History',
                tone: OrnivaBadgeTone.neutral,
              ),
              OrnivaBadge(
                label: 'Regional Styles',
                tone: OrnivaBadgeTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: OrnivaSpacing.xl),
          Text(
            'CHOOSE DIFFICULTY LEVEL',
            style: OrnivaTypography.overline(color: ext.goldText),
          ),
          const SizedBox(height: OrnivaSpacing.sm),
          for (final level in QuizDifficulty.values) ...<Widget>[
            _DifficultyCard(
              difficulty: level,
              selected: _difficulty == level,
              questionCount: OrnivaQuizBank.forDifficulty(level).length,
              onTap: () => _selectDifficulty(level),
            ),
            const SizedBox(height: OrnivaSpacing.md),
          ],
          const SizedBox(height: OrnivaSpacing.md),
          OrnivaGoldButton(
            label: 'Start ${_difficulty.label} Quiz',
            icon: OrnivaIcons.sparkle,
            onPressed: _startQuiz,
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final ext = context.ornivaColors;
    final q = _questions[_index];
    final isLast = _index == _questions.length - 1;
    final progress = (_index + (_selected != null ? 1 : 0)) / _questions.length;
    final isCorrect = _selected == q.correctIndex;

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
                  'QUESTION ${_index + 1} OF ${_questions.length}',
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
          OrnivaBadge(
            label: q.topic,
            icon: OrnivaIcons.hallmark,
          ),
          const SizedBox(height: OrnivaSpacing.sm + 2),
          Text(
            q.prompt,
            style: context.textTheme.headlineMedium?.copyWith(height: 1.28),
          ),
          const SizedBox(height: OrnivaSpacing.xl),
          for (int i = 0; i < q.options.length; i++) ...<Widget>[
            _OptionCard(
              letter: _optionLetters[i],
              label: q.options[i],
              isLocked: _selected != null,
              isSelected: _selected == i,
              isCorrect: i == q.correctIndex,
              onTap: () => _chooseOption(i),
            ),
            const SizedBox(height: OrnivaSpacing.sm + 2),
          ],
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
                              ? 'Correct! Well done.'
                              : 'Incorrect — Correct answer: ${_optionLetters[q.correctIndex]}',
                          style: context.textTheme.labelMedium?.copyWith(
                            color: isCorrect
                                ? ext.success
                                : context.colorScheme.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          q.explanation,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurface,
                            height: 1.48,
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
            label: isLast ? 'View Final Results' : 'Next Question',
            trailingIcon: OrnivaIcons.arrowRight,
            onPressed: _selected == null ? null : _nextQuestion,
          ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final ext = context.ornivaColors;
    final total = _questions.length;
    final incorrect = total - _score;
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
                  label: '${_difficulty.label.toUpperCase()} LEVEL COMPLETE',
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
                  'Your score has been prepared for your Profile achievements.',
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodySmall?.copyWith(height: 1.45),
                ),
                const SizedBox(height: OrnivaSpacing.lg),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _ResultStat(
                        label: 'CORRECT',
                        value: '$_score',
                        color: ext.success,
                      ),
                    ),
                    Expanded(
                      child: _ResultStat(
                        label: 'MISSED',
                        value: '$incorrect',
                        color: context.colorScheme.error,
                      ),
                    ),
                    Expanded(
                      child: _ResultStat(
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
            label: 'Done & Save Score',
            icon: Icons.check_circle_outline_rounded,
            onPressed: () => Navigator.of(context).pop(_score),
          ),
          const SizedBox(height: OrnivaSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: OrnivaSecondaryButton(
                  label: 'Try Again',
                  icon: Icons.refresh_rounded,
                  onPressed: _startQuiz,
                ),
              ),
              const SizedBox(width: OrnivaSpacing.sm),
              Expanded(
                child: OrnivaSecondaryButton(
                  label: 'Levels',
                  icon: Icons.tune_rounded,
                  onPressed: () => setState(() => _stage = _QuizStage.intro),
                ),
              ),
            ],
          ),
          const SizedBox(height: OrnivaSpacing.xxl),
          const OrnivaSectionHeader(
            overline: 'Answer Breakdown',
            title: 'Question Review',
          ),
          const SizedBox(height: OrnivaSpacing.md),
          for (int i = 0; i < _questions.length; i++) ...<Widget>[
            _ReviewCard(
              number: i + 1,
              question: _questions[i],
              selectedIndex: _answers[i],
            ),
            const SizedBox(height: OrnivaSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _DifficultyCard extends StatelessWidget {
  const _DifficultyCard({
    required this.difficulty,
    required this.selected,
    required this.questionCount,
    required this.onTap,
  });

  final QuizDifficulty difficulty;
  final bool selected;
  final int questionCount;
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
                QuizDifficulty.beginner => Icons.spa_outlined,
                QuizDifficulty.intermediate => Icons.auto_awesome_outlined,
                QuizDifficulty.connoisseur => OrnivaIcons.royal,
              },
              size: 20,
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
                  '$questionCount questions • 4 options each',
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

class _OptionCard extends StatelessWidget {
  const _OptionCard({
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

class _ResultStat extends StatelessWidget {
  const _ResultStat({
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

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.number,
    required this.question,
    required this.selectedIndex,
  });

  final int number;
  final JewelleryQuizQuestion question;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final correct = selectedIndex == question.correctIndex;
    return OrnivaCard(
      padding: const EdgeInsets.all(OrnivaSpacing.md),
      borderColor: correct
          ? ext.success.withValues(alpha: 0.45)
          : context.colorScheme.error.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 17,
                color: correct ? ext.success : context.colorScheme.error,
              ),
              const SizedBox(width: OrnivaSpacing.xs + 2),
              Expanded(
                child: Text(
                  'Q$number • ${question.topic.toUpperCase()}',
                  style: OrnivaTypography.hallmark(
                    color: correct ? ext.success : context.colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            question.prompt,
            style: context.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Answer: ${question.options[question.correctIndex]}',
            style: context.textTheme.bodySmall?.copyWith(
              color: ext.success,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!correct && selectedIndex != null) ...<Widget>[
            Text(
              'Your pick: ${question.options[selectedIndex!]}',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            question.explanation,
            style: context.textTheme.bodySmall?.copyWith(height: 1.42),
          ),
        ],
      ),
    );
  }
}
