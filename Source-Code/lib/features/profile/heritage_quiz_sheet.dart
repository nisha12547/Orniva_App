import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';

class _QuizQuestion {
  const _QuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
}

/// Interactive 5-question Indian jewellery heritage quiz updating Profile
/// achievements locally.
Future<int?> showHeritageQuizSheet(BuildContext context) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _HeritageQuizSheet(),
  );
}

class _HeritageQuizSheet extends StatefulWidget {
  const _HeritageQuizSheet();

  @override
  State<_HeritageQuizSheet> createState() => _HeritageQuizSheetState();
}

class _HeritageQuizSheetState extends State<_HeritageQuizSheet> {
  static const List<_QuizQuestion> _questions = <_QuizQuestion>[
    _QuizQuestion(
      prompt: 'What does the BIS "916" hallmark certify?',
      options: <String>[
        '91.6% pure gold (22K)',
        '18K rose gold plating',
        'Silver core weight',
      ],
      correctIndex: 0,
    ),
    _QuizQuestion(
      prompt: 'Which craft fuses gems using pure 24K gold foil without prongs?',
      options: <String>['Filigree', 'Kundan', 'Repoussé'],
      correctIndex: 1,
    ),
    _QuizQuestion(
      prompt: 'Which state is famous for Lakshmi Kasumala temple gold?',
      options: <String>['Punjab', 'Tamil Nadu', 'Assam'],
      correctIndex: 1,
    ),
    _QuizQuestion(
      prompt: 'Where is reversible Meenakari enamel typically painted?',
      options: <String>[
        'On the reverse side',
        'Only on clasps',
        'Inside pearl cores',
      ],
      correctIndex: 0,
    ),
    _QuizQuestion(
      prompt: 'What distinguishes uncut Polki diamonds?',
      options: <String>[
        'Synthetic lab coating',
        'Natural flat cleavage & soft glow',
        'Hollow brass core',
      ],
      correctIndex: 1,
    ),
  ];

  int _index = 0;
  int _score = 0;
  int? _selected;

  void _choose(int optionIndex) {
    if (_selected != null) return;
    setState(() {
      _selected = optionIndex;
      if (optionIndex == _questions[_index].correctIndex) {
        _score++;
      }
    });
  }

  void _next() {
    if (_index == _questions.length - 1) {
      Navigator.of(context).pop(_score);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final q = _questions[_index];
    final isLast = _index == _questions.length - 1;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.80,
        ),
        decoration: BoxDecoration(
          color: ext.cardSurface,
          borderRadius: OrnivaRadius.sheet,
          border: Border.all(
            color: ext.hairlineBorder,
            width: OrnivaBorder.hairline,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            OrnivaSpacing.xl,
            OrnivaSpacing.md,
            OrnivaSpacing.xl,
            OrnivaSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ext.hairlineBorder,
                    borderRadius: OrnivaRadius.chip,
                  ),
                ),
              ),
              const SizedBox(height: OrnivaSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'HERITAGE QUIZ • ${_index + 1}/${_questions.length}',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                  OrnivaBadge(label: 'SCORE $_score'),
                ],
              ),
              const SizedBox(height: OrnivaSpacing.md),
              Text(
                q.prompt,
                style: context.textTheme.headlineSmall,
              ),
              const SizedBox(height: OrnivaSpacing.lg),
              for (int i = 0; i < q.options.length; i++) ...<Widget>[
                OrnivaCard(
                  onTap: () => _choose(i),
                  padding: const EdgeInsets.all(OrnivaSpacing.md),
                  backgroundColor: _selected == null
                      ? ext.subtleSurface
                      : (i == q.correctIndex
                          ? ext.successContainer
                          : (i == _selected
                              ? context.colorScheme.errorContainer
                              : ext.subtleSurface)),
                  borderColor: _selected == null
                      ? ext.hairlineBorder
                      : (i == q.correctIndex
                          ? ext.success
                          : (i == _selected
                              ? context.colorScheme.error
                              : ext.hairlineBorder)),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          q.options[i],
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: context.colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (_selected != null && i == q.correctIndex)
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: ext.success,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: OrnivaSpacing.sm),
              ],
              const SizedBox(height: OrnivaSpacing.md),
              OrnivaGoldButton(
                label: isLast ? 'Finish & Save Achievement' : 'Next Question',
                onPressed: _selected == null ? null : _next,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
