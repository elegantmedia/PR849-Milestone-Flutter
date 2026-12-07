import 'package:flutter/material.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/programs/model/program_phase.dart';
import 'package:milestone/programs/view/more_details_injury.dart';
import 'package:milestone/programs/widget/widget.dart';
import 'package:milestone/utils/utils.dart';

class ViewPrograms extends StatelessWidget {
  const ViewPrograms({
    required this.title,
    required this.description,
    required this.image,
    required this.duration,
    required this.structure,
    required this.phases,
    super.key,
  });

  final String title;
  final String description;
  final ImageProvider<Object>? image;
  final String duration;
  final String structure;
  final List<ProgramPhase> phases;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Stack(
                    children: [
                      TitleCard(
                        title: title,
                        image: image,
                        height: 280,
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
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                       
                        Text(description, style: context.bodyDefault()),
                        Gaps.gapMd16,
                        Row(
                          children: [
                            Expanded(child: SummaryCard(label: l10n.programsDuration, value: duration)),
                            Gaps.gapMd12,
                            Expanded(child: SummaryCard(label: l10n.programsStructure, value: structure)),
                          ],
                        ),
                        Gaps.gapLg24,
                        Text(l10n.programsHowItProgresses, style: context.bodyDefault(weight: FontWeight.w700)),
                        Gaps.gapMd12,
                        // if (phases.isEmpty)
                        //   Text(l10n.programsPhaseUnavailable, style: context.bodySmall(color: colors.onSurfaceVariant))
                        // else ...[
                          //Text(l10n.programsExamplePhases, style: context.bodySmall(color: colors.onSurfaceVariant)),
                          Gaps.gapSm8,
                          for (var index = 0; index < phases.length; index++) ...[
                            PhaseCard(phase: phases[index], number: index + 1),
                            Gaps.gapSm8,
                          //],
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CommonButton.primary(
                    label: l10n.programsStart,
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => MoreDetailsInjury(
                          title: title,
                          image: image,
                          phases: phases,
                        ),
                      ),
                    ),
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
