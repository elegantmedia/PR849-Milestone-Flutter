import 'package:flutter/material.dart';
import 'package:milestone/diagnose_my_injury/model/model.dart';
import 'package:milestone/diagnose_my_injury/widgets/question_feild.dart';
import 'package:milestone/diagnose_my_injury/widgets/text_question_feild.dart';
import 'package:milestone/phase/view/program_content.dart';
import 'package:milestone/programs/model/program_phase.dart';
import 'package:milestone/programs/widget/widget.dart';
import 'package:milestone/utils/utils.dart';

class MoreDetailsInjury extends StatefulWidget {
  const MoreDetailsInjury({
    required this.title,
    required this.image,
    required this.phases,
    super.key,
  });

  final String title;
  final ImageProvider<Object>? image;
  final List<ProgramPhase> phases;

  @override
  State<MoreDetailsInjury> createState() => _MoreDetailsInjuryState();
}

class _MoreDetailsInjuryState extends State<MoreDetailsInjury> {
  final _goalController = TextEditingController();
  final _symptoms = <String>{};
  String? _time;
  String? _mechanism;
  double _pain = 0;

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final times = [
      DiagnosisOption('days', l10n.injuryDetailsDays),
      DiagnosisOption('under_two_weeks', l10n.injuryDetailsTwoWeeks),
      DiagnosisOption('under_four_weeks', l10n.injuryDetailsFourWeeks),
      DiagnosisOption('four_weeks', l10n.injuryDetailsOverFourWeeks),
    ];
    final mechanisms = [
      DiagnosisOption('fall', l10n.diagnoseMechanismFall),
      DiagnosisOption('sport', l10n.diagnoseMechanismSport),
      DiagnosisOption('twist', l10n.diagnoseMechanismTwist),
      DiagnosisOption('impact', l10n.diagnoseMechanismImpact),
      DiagnosisOption('lifting', l10n.diagnoseMechanismLifting),
      DiagnosisOption('overuse', l10n.diagnoseMechanismOveruse),
      DiagnosisOption('other', l10n.diagnoseMechanismOther),
    ];
    final symptoms = [
      DiagnosisOption('numbness', l10n.injuryDetailsNumbness),
      DiagnosisOption('weakness', l10n.injuryDetailsWeakness),
      DiagnosisOption('bladder', l10n.injuryDetailsBladder),
      DiagnosisOption('weight_loss', l10n.injuryDetailsWeightLoss),
    ];

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: CommonAppBar(title: l10n.injuryDetailsTitle, showBackButton: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            QuestionField(
              title: l10n.injuryDetailsTime,
              options: times,
              selectedValue: _time,
              onSelected: (value) => setState(() => _time = value),
            ),
            Gaps.gapLg24,
            QuestionField(
              title: l10n.injuryDetailsMechanism,
              options: mechanisms,
              selectedValue: _mechanism,
              onSelected: (value) => setState(() => _mechanism = value),
            ),
            Gaps.gapLg24,
            QuestionField(
              title: l10n.injuryDetailsSymptoms,
              child: Column(
                children: [
                  for (final symptom in symptoms) ...[
                    CheckTextBox(
                      label: symptom.label,
                      value: _symptoms.contains(symptom.value),
                      onChanged: (selected) => setState(() {
                        if (selected) {
                          _symptoms.add(symptom.value);
                        } else {
                          _symptoms.remove(symptom.value);
                        }
                      }),
                    ),
                    Gaps.gapSm8,
                  ],
                ],
              ),
            ),
            Gaps.gapLg24,
            ProgressBarBox(
              title: l10n.injuryDetailsPain,
              value: _pain,
              onChanged: (value) => setState(() => _pain = value),
            ),
            Gaps.gapLg24,
            TextQuestionField(
              title: l10n.injuryDetailsGoal,
              hintText: l10n.injuryDetailsGoalHint,
              controller: _goalController,
            ),
            Gaps.gapMd16,
            
            CommonButton.primary(
              label: l10n.submit,
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => ProgramContent(
                    title: widget.title,
                    image: widget.image,
                    phases: widget.phases,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
