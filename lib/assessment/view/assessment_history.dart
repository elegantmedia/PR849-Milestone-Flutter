import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/assessment/widgets/assessment_history_card.dart';
import 'package:milestone/utils/utils.dart';

class AssessmentHistory extends StatelessWidget {
  const AssessmentHistory({this.entries = const [], super.key});

  final List<AssessmentHistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: colors.surface,
      appBar: CommonAppBar(title: l10n.assessmentHistoryTitle, showBackButton: true),
      body: SafeArea(
        child: entries.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CommonAssetImage(
                        assetPath: AppImages.emptyState,
                        width: 64,
                        height: 64,
                      ),
                      Gaps.gapLg24,
                      Text(l10n.assessmentHistoryEmpty, textAlign: TextAlign.center, style: context.bodySmall()),
                      Gaps.gapSm8,
                      Text(
                        l10n.assessmentHistoryEmptyHint,
                        textAlign: TextAlign.center,
                        style: context.bodySmall(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                itemCount: entries.length,
                separatorBuilder: (context, index) => Gaps.gapMd16,
                itemBuilder: (context, index) => AssessmentHistoryCard(entry: entries[index]),
              ),
      ),
    );
  }
}
