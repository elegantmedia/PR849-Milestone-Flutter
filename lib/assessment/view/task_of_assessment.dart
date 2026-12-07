import 'package:flutter/material.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/assessment/widgets/assessment_info_card.dart';
import 'package:milestone/diagnose_my_injury/widgets/progress_bar_box.dart';
import 'package:milestone/utils/utils.dart';

enum AssessmentPreviewResult { unrated, passed, notPassed }

class TaskOfAssessment extends StatefulWidget {
  const TaskOfAssessment({
    required this.title,
    this.result = AssessmentPreviewResult.unrated,
    super.key,
  });

  final String title;
  final AssessmentPreviewResult result;

  @override
  State<TaskOfAssessment> createState() => _TaskOfAssessmentState();
}

class _TaskOfAssessmentState extends State<TaskOfAssessment> {
  double _rating = 3;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: colors.surface,
      appBar: CommonAppBar(title: l10n.assessmentTaskTitle, showBackButton: true),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const Image(image: AssetImage(AppImages.image1), fit: BoxFit.cover),
                          const ColoredBox(color: Colors.black45),
                          Center(
                            child: IconButton.filled(
                              iconSize: 36,
                              style: IconButton.styleFrom(
                                backgroundColor: colors.secondary,
                                foregroundColor: colors.onPrimary,
                              ),
                              tooltip: l10n.sessionDemoUnavailable,
                              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.sessionDemoUnavailable)),
                              ),
                              icon: const Icon(Icons.play_arrow),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Gaps.gapMd16,
                  AssessmentInfoCard(title: widget.title, description: l10n.assessmentExampleDescription),
                  Gaps.gapMd16,
                  AssessmentInfoCard(title: l10n.assessmentInstructions, description: l10n.assessmentPreviewInstructions),
                  Gaps.gapMd16,
                  ProgressBarBox(
                    title: l10n.assessmentPainRating,
                    value: _rating,
                    onChanged: (value) => setState(() => _rating = value),
                  ),
                  if (widget.result != AssessmentPreviewResult.unrated) ...[
                    Gaps.gapSm8,
                    Text(
                      widget.result == AssessmentPreviewResult.passed ? l10n.assessmentExamplePass : l10n.assessmentExampleNotPassed,
                      style: context.bodySmall(
                        color: widget.result == AssessmentPreviewResult.passed ? colors.secondary : colors.error,
                      ),
                    ),
                  ],
                  if (widget.result == AssessmentPreviewResult.notPassed) ...[
                    Gaps.gapMd16,
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colors.errorContainer,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.error),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info, color: colors.onErrorContainer),
                          Gaps.gapSm8,
                          Expanded(
                            child: Text(l10n.assessmentExampleWarning, style: context.bodySmall(color: colors.onErrorContainer)),
                          ),
                        ],
                      ),
                    ),
                  ],
                 
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
              child: SizedBox(
                width: double.infinity,
                child: CommonButton.primary(label: l10n.assessmentNext, onPressed: () => context.pop()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
