import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/utils/utils.dart';

enum PhasePreviewStatus { completed, inProgress, locked }

class PhaseOverviewCard extends StatelessWidget {
  const PhaseOverviewCard({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.status,
    this.progress = 0,
    this.image,
    this.onTap,
    super.key,
  });

  final int number;
  final String title;
  final String subtitle;
  final PhasePreviewStatus status;
  final double progress;
  final ImageProvider<Object>? image;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final locked = status == PhasePreviewStatus.locked;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            if (image != null)
              Positioned.fill(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: locked ? 6 : 0, sigmaY: locked ? 6 : 0),
                  child: Image(image: image!, fit: BoxFit.cover),
                ),
              ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black87, Colors.black38],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l10n.phaseLabel, style: context.bodySmall(color: colors.secondary)),
                      Gaps.gapXs4,
                      Text(number.toString().padLeft(2, '0'), style: context.headlineTitle(color: Colors.white)),
                    ],
                  ),
                  Gaps.gapMd16,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.bodyDefault(color: Colors.white, weight: FontWeight.w700)),
                        Gaps.gapXs4,
                        Text(subtitle, style: context.bodySmall(color: Colors.white70)),
                      ],
                    ),
                  ),
                  Gaps.gapMd12,
                  if (status == PhasePreviewStatus.completed)
                    Semantics(
                      label: context.l10n.phaseCompleted,
                      child: const Icon(Icons.check_circle, color: Colors.greenAccent, size: 28),
                    )
                  else if (status == PhasePreviewStatus.inProgress)
                    SizedBox.square(
                      dimension: 44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: progress,
                            color: colors.secondary,
                            backgroundColor: colors.outlineVariant,
                            strokeWidth: 3,
                          ),
                          Text('${(progress * 100).round()}%', style: context.bodySmall(color: Colors.white)),
                        ],
                      ),
                    )
                  else
                    Column(
                      children: [
                        const Icon(Icons.lock_outline, color: Colors.white70),
                        Gaps.gapXs4,
                        Text(context.l10n.phaseLocked, style: context.bodySmall(color: Colors.white70)),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
