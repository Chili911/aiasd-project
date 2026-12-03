import 'package:material_ui/material_ui.dart';

class LayeredAvatar extends StatelessWidget {
  final String gender;
  final String bodySize;
  final String height;
  final String outfit;
  final String skinColor;
  final List<String> layers;

  const LayeredAvatar({
    super.key,
    this.gender = 'Female',
    this.bodySize = 'Medium',
    this.height = 'Medium',
    this.outfit = 'casual',
    this.skinColor = '#E8B894',
    this.layers = const [],
  });

  @override
  Widget build(BuildContext context) {
    final folder = gender == 'Male' ? 'male' : 'female';
    final basePath = 'assets/avatar/$folder';

    final double bodyScale = switch (bodySize) {
      'Slim' => 0.88,
      'Broad' || 'Full' => 1.12,
      _ => 1.0,
    };

    final double heightScale = switch (height) {
      'Short' => 0.85,
      'Tall' => 1.10,
      _ => 1.0,
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: SizedBox(
            width: constraints.maxWidth / 1.12,
            height: constraints.maxHeight / 1.10,
            child: Transform.scale(
              scaleX: bodyScale,
              scaleY: heightScale,
              alignment: Alignment.bottomCenter,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    '$basePath/outfits/$outfit.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    gaplessPlayback: true,
                    errorBuilder: (_, error, stackTrace) {
                      return Image.asset(
                        '$basePath/default.png',
                        fit: BoxFit.contain,
                      );
                    },
                  ),
                  for (final layer in layers)
                    Image.asset(
                      '$basePath/$layer',
                      fit: BoxFit.contain,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
