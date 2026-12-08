import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/utils/utils.dart';

class TitleCard extends StatelessWidget {
  const TitleCard({
    required this.title,
    this.image,
    this.height = 150,
    this.titleStyle,
    super.key,
  });

  final String title;
  final ImageProvider<Object>? image;
  final double height;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (image != null)
            Image(image: image!, fit: BoxFit.cover)
          else
            ColoredBox(
              color: colors.surfaceContainerHighest,
              child: Icon(
                Icons.fitness_center,
                size: 48,
                color: colors.onSurfaceVariant,
              ),
            ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black87],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Text(
              title,
              style: titleStyle ??
                  context.bodyLarge(
                    color: Colors.white,
                    weight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
