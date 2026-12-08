import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/utils/utils.dart';

class SessionCard extends StatelessWidget {
  const SessionCard({
    required this.title,
    required this.details,
    required this.completed,
    required this.onChanged,
    this.onDemo,
    super.key,
  });

  final String title;
  final List<String> details;
  final bool completed;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onDemo;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: completed ? colors.secondary : colors.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => onChanged(!completed),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Semantics(
                checked: completed,
                child: Icon(
                  Icons.check_circle,
                  color: completed ? Colors.greenAccent : colors.onSurfaceVariant,
                ),
              ),
              Gaps.gapMd12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.bodyDefault(weight: FontWeight.w700)),
                    if (details.isNotEmpty) ...[
                      Gaps.gapXs4,
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final detail in details)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                child: Text(detail, style: context.bodySmall(color: colors.onSurfaceVariant)),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Gaps.gapSm8,
              Tooltip(
                message: onDemo == null ? context.l10n.sessionDemoUnavailable : context.l10n.sessionDemoPreview,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.onSurface,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 48),
                    textStyle: context.bodySmall(),
                  ),
                  onPressed: () {
                    if (onDemo != null) {
                      onDemo!();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.l10n.sessionDemoUnavailable)),
                      );
                    }
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_circle_filled, size: 18, color: colors.secondary),
                      Gaps.gapXs4,
                      Text(context.l10n.sessionDemo),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
