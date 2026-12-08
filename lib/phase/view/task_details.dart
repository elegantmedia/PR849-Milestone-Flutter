import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/phase/widgets/task_card.dart';
import 'package:milestone/programs/widget/summary_card.dart';
import 'package:milestone/utils/utils.dart';

class TaskDetails extends StatefulWidget {
  const TaskDetails({required this.title, super.key});

  final String title;

  @override
  State<TaskDetails> createState() => _TaskDetailsState();
}

class _TaskDetailsState extends State<TaskDetails> {
  final _completedTasks = <int>{};

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: colors.surface,
      appBar: CommonAppBar(title: widget.title, showBackButton: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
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
                        style: IconButton.styleFrom(
                          backgroundColor: colors.secondary,
                          foregroundColor: colors.onPrimary,
                        ),
                        iconSize: 36,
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
            Text(l10n.taskPreviewNotice, style: context.bodySmall(color: colors.onSurfaceVariant)),
            Gaps.gapMd16,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: SummaryCard(label: l10n.programsDuration, value: l10n.taskDetailsUnavailable)),
                Gaps.gapMd12,
                Expanded(child: SummaryCard(label: l10n.programsStructure, value: l10n.taskDetailsUnavailable)),
              ],
            ),
            Gaps.gapMd16,
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: colors.secondary),
                    Gaps.gapSm8,
                    Expanded(child: Text(l10n.taskExampleTip, style: context.bodySmall())),
                  ],
                ),
              ),
            ),
            Gaps.gapLg24,
            Text(l10n.taskSessionHeading, style: context.bodySmall(weight: FontWeight.w700)),
            Gaps.gapMd12,
            for (var index = 0; index < 5; index++) ...[
              TaskCard(
                title: l10n.taskExampleLabel(index + 1),
                completed: _completedTasks.contains(index),
                onChanged: (value) => setState(() {
                  if (value) {
                    _completedTasks.add(index);
                  } else {
                    _completedTasks.remove(index);
                  }
                }),
              ),
              Gaps.gapSm8,
            ],
            Gaps.gapSm8,
            CommonButton.primary(
              label: l10n.taskMarkCompleted,
              onPressed: () => context.pop(true),
            ),
          ],
        ),
      ),
    );
  }
}
