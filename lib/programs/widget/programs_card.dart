import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/programs/widget/programs_details.dart';
import 'package:milestone/programs/widget/title_card.dart';
import 'package:milestone/utils/utils.dart';

class ProgramsCard extends StatelessWidget {
  const ProgramsCard({
    required this.title,
    required this.description,
    this.duration,
    this.phases,
    this.image,
    this.onTap,
    super.key,
  });

  final String title;
  final String description;
  final String? duration;
  final String? phases;
  final ImageProvider<Object>? image;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TitleCard(title: title, image: image),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    description,
                    style: context.bodySmall(color: colors.onSurfaceVariant),
                  ),
                  if (duration != null || phases != null) ...[
                    Gaps.gapMd16,
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        if (duration != null)
                          ProgramDetail(
                            icon: Icons.calendar_today_outlined,
                            label: duration!,
                          ),
                        if (phases != null)
                          ProgramDetail(
                            icon: Icons.layers_outlined,
                            label: phases!,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
