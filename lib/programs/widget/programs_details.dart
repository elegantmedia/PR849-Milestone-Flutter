import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/utils/extensions/extensions.dart';
import 'package:milestone/utils/widgets/relative_gap.dart';

class ProgramDetail extends StatelessWidget {
  const ProgramDetail({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.secondary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 16, color: colors.secondary),
          ),
        ),
        Gaps.gapSm8,
        Text(label, style: context.bodySmall()),
      ],
    );
  }
}
