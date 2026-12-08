import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/utils/utils.dart';

class SessionProgressBar extends StatelessWidget {
  const SessionProgressBar({
    required this.title,
    required this.completed,
    required this.total,
    super.key,
  })  : assert(total > 0, 'Total must be greater than zero.'),
        assert(completed >= 0 && completed <= total, 'Completed must be between zero and total.');

  final String title;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final progress = completed / total;
    final percent = NumberFormat.percentPattern(Localizations.localeOf(context).toLanguageTag()).format(progress);
    final label = context.l10n.sessionProgress(completed, total);

    return Card(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: context.bodyDefault(weight: FontWeight.w700)),
            Gaps.gapSm8,
            LinearProgressIndicator(
              value: progress,
              color: colors.secondary,
              backgroundColor: colors.outlineVariant,
              semanticsLabel: label,
            ),
            Gaps.gapXs4,
            Row(
              children: [
                Expanded(child: Text(label, style: context.bodySmall(color: colors.onSurfaceVariant))),
                Text(percent, style: context.bodySmall()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
