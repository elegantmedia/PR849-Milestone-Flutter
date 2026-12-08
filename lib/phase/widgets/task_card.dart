import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/utils/utils.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.title,
    required this.completed,
    required this.onChanged,
    super.key,
  });

  final String title;
  final bool completed;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Semantics(
      label: title,
      checked: completed,
      onTap: () => onChanged(!completed),
      child: ExcludeSemantics(
        child: Material(
          color: colors.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: completed ? colors.secondary : colors.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onChanged(!completed),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    completed ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: completed ? colors.secondary : colors.onSurfaceVariant,
                  ),
                  Gaps.gapMd12,
                  Expanded(child: Text(title, style: context.bodySmall(weight: FontWeight.w700))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
