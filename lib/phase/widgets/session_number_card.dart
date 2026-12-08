import 'package:material_ui/material_ui.dart';
import 'package:milestone/phase/widgets/number_selector.dart';

class SessionNumberCard extends StatelessWidget {
  const SessionNumberCard({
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
    return NumberSelector(
      count: count,
      selected: selected,
      label: label,
      onSelected: onSelected,
    );
  }
}
