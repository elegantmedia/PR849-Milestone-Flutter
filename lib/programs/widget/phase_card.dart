import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/programs/model/program_phase.dart';
import 'package:milestone/utils/utils.dart';

class PhaseCard extends StatelessWidget {
  const PhaseCard({required this.phase, required this.number, super.key});

  final ProgramPhase phase;
  final int number;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final first = number == 1;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: first ? colors.secondary : colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: first ? colors.secondary : colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$number',
              style: context.bodySmall(
                color: first ? colors.onPrimary : colors.onSurface,
                weight: FontWeight.w700,
              ),
            ),
          ),
          Gaps.gapMd12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(phase.title, style: context.bodyDefault(weight: FontWeight.w700)),
                Gaps.gapXs4,
                Text(phase.subtitle, style: context.bodySmall(color: colors.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
