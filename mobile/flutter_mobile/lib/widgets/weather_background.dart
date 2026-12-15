import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../theme/theme_controller.dart';

class WeatherBackground extends StatelessWidget {
  final Widget child;

  const WeatherBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeController.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: palette.gradient,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 180,
            right: -100,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    palette.accent.withValues(alpha: 0.20),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          if (palette.isDark)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: StarPainter(),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class StarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42);

    for (int i = 0; i < 180; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = 0.3 + random.nextDouble() * 1.0;

      final paint = Paint()
        ..color = Colors.white.withValues(
          alpha: 0.10 + random.nextDouble() * 0.40,
        );

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
