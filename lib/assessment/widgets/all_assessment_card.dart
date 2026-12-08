import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/utils/utils.dart';

class AllAssessmentCard extends StatelessWidget {
  const AllAssessmentCard({
    required this.title,
    required this.description,
    required this.onTakeAssessment,
    required this.onHistory,
    super.key,
  });

  final String title;
  final String description;
  final VoidCallback? onTakeAssessment;
  final VoidCallback? onHistory;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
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
          Text(title, style: context.bodyDefault(weight: FontWeight.w700)),
          Gaps.gapMd16,
          Text(description, style: context.bodySmall()),
          Gaps.gapMd16,
          Theme(
            data: Theme.of(context).copyWith(
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: (Theme.of(context).elevatedButtonTheme.style ?? const ButtonStyle()).copyWith(
                  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8, vertical: 12)),
                ),
              ),
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: (Theme.of(context).outlinedButtonTheme.style ?? const ButtonStyle()).copyWith(
                  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8, vertical: 12)),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: CommonButton.primary(
                    onPressed: onTakeAssessment,
                    minimumSize: const Size(0, 48),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(context.l10n.assessmentTake, maxLines: 1),
                    ),
                  ),
                ),
                Gaps.gapXs4,
                Expanded(
                  child: CommonButton.outline(
                    onPressed: onHistory,
                    minimumSize: const Size(0, 48),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(context.l10n.assessmentHistory, maxLines: 1),
                    ),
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
