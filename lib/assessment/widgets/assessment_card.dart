import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/utils/utils.dart';

class AssessmentCard extends StatelessWidget {
  const AssessmentCard({
    required this.title,
    required this.description,
    required this.onTakeAssessment,
    super.key,
  });

  final String title;
  final String description;
  final VoidCallback? onTakeAssessment;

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
          CommonButton.primary(label: context.l10n.assessmentTake, onPressed: onTakeAssessment),
        ],
      ),
    );
  }
}
