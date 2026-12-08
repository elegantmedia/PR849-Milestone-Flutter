import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/phase/view/phase_overview.dart';
import 'package:milestone/phase/widgets/assessment_tile.dart';
import 'package:milestone/phase/widgets/phase_overview_card.dart';
import 'package:milestone/programs/model/program_phase.dart';
import 'package:milestone/programs/widget/title_card.dart';
import 'package:milestone/utils/utils.dart';

class ProgramContent extends StatelessWidget {
  const ProgramContent({
    required this.title,
    required this.image,
    required this.phases,
    super.key,
  });

  final String title;
  final ImageProvider<Object>? image;
  final List<ProgramPhase> phases;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final samplePhases = [
      (
        title: phases.isEmpty ? l10n.phaseSampleWeekOne : phases.first.title,
        subtitle: l10n.phaseCompleted,
        status: PhasePreviewStatus.completed,
        progress: 1.0,
      ),
      (title: l10n.phaseSampleWeekTwo, subtitle: '', status: PhasePreviewStatus.inProgress, progress: 0.5),
      (title: l10n.programsPhaseTwo, subtitle: '', status: PhasePreviewStatus.locked, progress: 0.0),
      (title: l10n.programsPhaseThree, subtitle: '', status: PhasePreviewStatus.locked, progress: 0.0),
    ];

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                TitleCard(
                  title: title,
                  image: image,
                  height: 260,
                  titleStyle: context.headlineTitle(color: Colors.white),
                ),
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: CommonAppBar(
                    content: CommonAppBarContent.none,
                    showBackButton: true,
                    transparent: true,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.phaseSampleNotice, style: context.bodySmall(color: colors.onSurfaceVariant)),
                  Gaps.gapMd16,
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: 0.4,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(8),
                          color: colors.secondary,
                          backgroundColor: colors.outlineVariant,
                          semanticsLabel: l10n.phasePreview,
                        ),
                      ),
                      Gaps.gapMd12,
                      Text(l10n.phaseProgress(40), style: context.bodySmall()),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
                children: [
                  for (var index = 0; index < samplePhases.length; index++) ...[
                    PhaseOverviewCard(
                      number: index + 1,
                      title: samplePhases[index].title,
                      subtitle: samplePhases[index].subtitle,
                      status: samplePhases[index].status,
                      progress: samplePhases[index].progress,
                      image: image,
                      onTap: samplePhases[index].status == PhasePreviewStatus.locked
                          ? null
                          : () => Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder: (_) => PhaseOverview(phaseNumber: index + 1),
                                ),
                              ),
                    ),
                    Gaps.gapSm8,
                    if (index == 0 || index == 2) ...[
                      AssessmentTile(
                        title: l10n.phaseMilestone(index == 0 ? 1 : 2),
                        subtitle: l10n.assessmentPreviewNotice,
                        onTap: () => Pages.milestoneAssessment.push<void>(
                          context,
                          params: {'number': '${index == 0 ? 1 : 2}'},
                        ),
                      ),
                      Gaps.gapMd16,
                    ] else
                      Gaps.gapSm8,
                  ],
                  AssessmentTile(
                    title: l10n.phaseAllAssessments,
                    subtitle: l10n.assessmentPreviewNotice,
                    onTap: () => Pages.assessmentsOverview.push<void>(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
