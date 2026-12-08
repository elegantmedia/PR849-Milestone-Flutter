import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/phase/widgets/session_card.dart';
import 'package:milestone/phase/widgets/session_number_card.dart';
import 'package:milestone/phase/widgets/session_pogress_bar.dart';
import 'package:milestone/phase/widgets/variant_segment_card.dart';
import 'package:milestone/phase/widgets/week_card.dart';
import 'package:milestone/utils/utils.dart';

enum _Location { home, gym }

enum _ProgramType { exercise, running }

class PhaseOverview extends StatefulWidget {
  const PhaseOverview({required this.phaseNumber, super.key});

  final int phaseNumber;

  @override
  State<PhaseOverview> createState() => _PhaseOverviewState();
}

class _PhaseOverviewState extends State<PhaseOverview> {
  _Location _location = _Location.home;
  _ProgramType _program = _ProgramType.exercise;
  int _week = 1;
  int _session = 1;
  final _completed = <(_Location, _ProgramType, int, int), Set<int>>{};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final key = (_location, _program, _week, _session);
    final selected = _completed[key] ?? <int>{};
    final exerciseExamples = [
      (title: l10n.sessionSampleTowel, details: [l10n.sessionSampleSets(5), l10n.sessionSampleHold20]),
      (title: l10n.sessionSampleEccentric, details: [l10n.sessionSampleSets(3), l10n.sessionSampleReps]),
      (title: l10n.sessionSampleRaises, details: [l10n.sessionSampleSets(5), l10n.sessionSampleReps15]),
      (title: l10n.sessionSamplePlantar, details: [l10n.sessionSampleSets(3), l10n.sessionSampleHold30]),
      (title: l10n.sessionSampleCalf, details: [l10n.sessionSampleSets(5), l10n.sessionSampleEach]),
    ];
    final examples = _program == _ProgramType.exercise
        ? exerciseExamples
        : [
            for (var index = 1; index <= 5; index++) (title: l10n.sessionSampleRunningActivity(index), details: <String>[]),
          ];

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: CommonAppBar(title: l10n.sessionPhaseTitle(widget.phaseNumber), showBackButton: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            VariantSegmentCard<_Location>(
              segments: [
                VariantSegment(value: _Location.home, label: l10n.sessionHome, icon: Icons.home),
                VariantSegment(value: _Location.gym, label: l10n.sessionGym, icon: Icons.fitness_center),
              ],
              selected: _location,
              onSelected: (value) => setState(() {
                _location = value;
                if (value == _Location.gym) _program = _ProgramType.exercise;
              }),
            ),
            Gaps.gapMd16,
            Text(
              l10n.sessionExampleNotice,
              textAlign: TextAlign.center,
              style: context.bodySmall(color: colors.onSurfaceVariant),
            ),
            Gaps.gapLg24,
            Text(l10n.sessionSelectWeek, style: context.bodySmall(weight: FontWeight.w700)),
            Gaps.gapSm8,
            WeekCard(
              count: 4,
              selected: _week,
              label: l10n.sessionWeek,
              onSelected: (number) => setState(() => _week = number),
            ),
            Gaps.gapMd16,
            Divider(color: colors.outlineVariant),
            Gaps.gapMd16,
            if (_location == _Location.home)
              VariantSegmentCard<_ProgramType>(
                segments: [
                  VariantSegment(value: _ProgramType.exercise, label: l10n.sessionExercise),
                  VariantSegment(value: _ProgramType.running, label: l10n.sessionRunning),
                ],
                selected: _program,
                onSelected: (value) => setState(() => _program = value),
              )
            else
              Text(l10n.sessionExercise, style: context.headlineTitle(weight: FontWeight.w700)),
            Gaps.gapMd16,
            Text(l10n.sessionSelect, style: context.bodySmall(weight: FontWeight.w700)),
            Gaps.gapSm8,
            SessionNumberCard(
              count: 5,
              selected: _session,
              label: l10n.sessionLabel,
              onSelected: (number) => setState(() => _session = number),
            ),
            Gaps.gapMd16,
            SessionProgressBar(
              title: l10n.sessionLabel(_session),
              completed: selected.length,
              total: examples.length,
            ),
            Gaps.gapMd16,
            for (var index = 0; index < examples.length; index++) ...[
              SessionCard(
                title: examples[index].title,
                details: examples[index].details,
                completed: selected.contains(index),
                onDemo: () async {
                  final marked = await Pages.taskDetails.push<bool>(
                    context,
                    params: {'title': examples[index].title},
                  );
                  if (marked == true && context.mounted) {
                    setState(() => _completed.putIfAbsent(key, () => <int>{}).add(index));
                  }
                },
                onChanged: (value) => setState(() {
                  final current = _completed.putIfAbsent(key, () => <int>{});
                  if (value) {
                    current.add(index);
                  } else {
                    current.remove(index);
                  }
                }),
              ),
              Gaps.gapSm8,
            ],
          ],
        ),
      ),
    );
  }
}
