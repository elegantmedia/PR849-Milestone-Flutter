import 'package:material_ui/material_ui.dart';
import 'package:milestone/utils/utils.dart';

class NumberSelector extends StatelessWidget {
  const NumberSelector({
    required this.count,
    required this.selected,
    required this.label,
    required this.onSelected,
    super.key,
  });

  final int count;
  final int selected;
  final String Function(int) label;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var number = 1; number <= count; number++) ...[
            ChoiceChip(
              label: Text(label(number)),
              selected: selected == number,
              showCheckmark: false,
              selectedColor: colors.secondary,
              labelStyle: TextStyle(
                color: selected == number ? colors.onPrimary : colors.onSurface,
                fontWeight: FontWeight.w700,
              ),
              onSelected: (_) => onSelected(number),
            ),
            Gaps.gapSm8,
          ],
        ],
      ),
    );
  }
}
