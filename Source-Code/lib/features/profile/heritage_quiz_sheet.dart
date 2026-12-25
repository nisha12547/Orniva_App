import 'package:material_ui/material_ui.dart';

import '../quiz/jewellery_quiz_screen.dart';
import '../splash/splash_screen.dart';

/// Launches the full interactive **ORNIVA** Indian Jewellery Quiz screen with
/// 3 difficulty levels, 4-option multiple-choice questions, instant feedback,
/// progress tracking, and a final results page.
///
/// Returns the achieved score (`int`) when completed, or `null` if dismissed.
Future<int?> showHeritageQuizSheet(BuildContext context) {
  return Navigator.of(context).push<int>(
    ornivaSilkRoute<int>(
      const JewelleryQuizScreen(),
    ),
  );
}
