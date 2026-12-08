import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/assessment/view/all_assessment_overview.dart';
import 'package:milestone/assessment/widgets/assessment_card.dart';
import 'package:milestone/utils/utils.dart';

class AssessmentsOverview extends StatelessWidget {
  const AssessmentsOverview({this.milestoneNumber, super.key});

  final int? milestoneNumber;

  @override
  Widget build(BuildContext context) {
    if (milestoneNumber == null) return const AllAssessmentOverview();
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final isMilestone = milestoneNumber != null;
    final titles = [
      l10n.assessmentFirstSteps,
      l10n.assessmentKneeTest,
      l10n.assessmentQuestion(1),
      if (isMilestone) l10n.assessmentQuestion(2),
    ];

    void showUnavailable() {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.assessmentActionUnavailable)));
    }

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: CommonAppBar(
        title: isMilestone ? l10n.phaseMilestone(milestoneNumber!) : l10n.phaseAllAssessments,
        showBackButton: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            Text(l10n.assessmentPreviewNotice, style: context.bodySmall(color: colors.onSurfaceVariant)),
            Gaps.gapMd16,
            if (isMilestone) ...[
              LinearProgressIndicator(
                value: 0.25,
                color: colors.secondary,
                backgroundColor: colors.outlineVariant,
                semanticsLabel: l10n.assessmentSampleProgress(1, 4),
              ),
              Gaps.gapXs4,
              Text(l10n.assessmentSampleProgress(1, 4), style: context.bodySmall(color: colors.secondary)),
              Gaps.gapMd16,
              Text(l10n.assessmentMilestoneDescription, textAlign: TextAlign.center, style: context.bodyDefault()),
              Gaps.gapMd16,
            ],
            for (final title in titles) ...[
              if (isMilestone)
                AssessmentCard(
                  title: title,
                  description: l10n.assessmentExampleDescription,
                  onTakeAssessment: () => Pages.taskOfAssessment.push<void>(context, params: {'title': title}),
                ),
              Gaps.gapMd16,
            ],
            if (isMilestone) CommonButton.primary(label: l10n.assessmentSubmit, onPressed: showUnavailable),
          ],
        ),
      ),
    );
  }
}
