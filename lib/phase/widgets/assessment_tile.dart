import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/utils/utils.dart';

class AssessmentTile extends StatelessWidget {
  const AssessmentTile({required this.title, this.subtitle, this.onTap, super.key});

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(Icons.description_outlined, color: colors.secondary),
              Gaps.gapMd16,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.bodyDefault(weight: FontWeight.w700)),
                    if (subtitle != null) ...[
                      Gaps.gapXs4,
                      Text(subtitle!, style: context.bodySmall(color: colors.onSurfaceVariant)),
                    ],
                  ],
                ),
              ),
              Gaps.gapMd12,
              Icon(Icons.chevron_right, color: colors.secondary, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}
