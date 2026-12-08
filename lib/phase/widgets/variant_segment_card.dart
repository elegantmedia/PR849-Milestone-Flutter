import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/utils/utils.dart';

class VariantSegment<T> {
  const VariantSegment({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

class VariantSegmentCard<T> extends StatelessWidget {
  const VariantSegmentCard({
    required this.segments,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<VariantSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.tertiary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          children: [
            for (final segment in segments)
              Expanded(
                child: Semantics(
                  selected: segment.value == selected,
                  button: true,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: segment.value == selected ? colors.onPrimary : colors.onTertiary,
                      backgroundColor: segment.value == selected ? colors.secondary : Colors.transparent,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      textStyle: context.bodyDefault(weight: FontWeight.w700),
                    ),
                    onPressed: () => onSelected(segment.value),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (segment.icon != null) ...[
                          Icon(segment.icon, size: 18),
                          Gaps.gapXs4,
                        ],
                        Flexible(child: Text(segment.label, textAlign: TextAlign.center)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
