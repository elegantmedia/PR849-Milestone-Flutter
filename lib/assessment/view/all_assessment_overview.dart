import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/assessment/widgets/all_assessment_card.dart';
import 'package:milestone/utils/utils.dart';

class AllAssessmentOverview extends StatelessWidget {
  const AllAssessmentOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final titles = [
      l10n.assessmentFirstSteps,
      l10n.assessmentKneeTest,
      l10n.assessmentFirstSteps,
    ];

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: CommonAppBar(title: l10n.assessmentAllTitle, showBackButton: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            for (final title in titles) ...[
              AllAssessmentCard(
                title: title,
                description: l10n.assessmentExampleDescription,
                onTakeAssessment: () => Pages.taskOfAssessment.push<void>(context, params: {'title': title}),
                onHistory: () => Pages.assessmentHistory.push<void>(context),
              ),
              Gaps.gapMd16,
            ],
            Text(l10n.assessmentPreviewNotice, style: context.bodySmall(color: colors.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
