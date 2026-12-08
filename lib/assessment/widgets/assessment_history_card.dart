import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/utils/utils.dart';

class AssessmentHistoryEntry {
  const AssessmentHistoryEntry({
    required this.title,
    required this.rating,
    required this.maximum,
    required this.passed,
  })  : assert(maximum > 0, 'Maximum must be positive.'),
        assert(rating >= 0 && rating <= maximum, 'Rating must be within the scale.');

  final String title;
  final int rating;
  final int maximum;
  final bool passed;
}

class AssessmentHistoryCard extends StatelessWidget {
  const AssessmentHistoryCard({required this.entry, super.key});

  final AssessmentHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final rating = '${localizations.formatDecimal(entry.rating)}/${localizations.formatDecimal(entry.maximum)}';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(entry.title, style: context.bodyDefault(weight: FontWeight.w700)),
          Gaps.gapSm8,
          LinearProgressIndicator(
            value: entry.rating / entry.maximum,
            color: colors.secondary,
            backgroundColor: colors.outlineVariant,
            semanticsLabel: entry.title,
          ),
          Gaps.gapXs4,
          Row(
            children: [
              Expanded(child: Text(rating, style: context.bodySmall())),
              Text(
                entry.passed ? context.l10n.assessmentHistoryPass : context.l10n.assessmentHistoryNotPassed,
                style: context.bodySmall(color: entry.passed ? context.themeColors.successColor : colors.error),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
