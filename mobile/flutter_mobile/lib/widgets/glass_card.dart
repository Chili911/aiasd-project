import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../theme/theme_controller.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool glowing;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.glowing = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeController.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: glowing
            ? [
                BoxShadow(
                  color: palette.accent.withValues(alpha: 0.30),
                  blurRadius: 20,
                  spreadRadius: 1,
                ),
              ]
            : [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: palette.glassColor,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: palette.accent.withValues(alpha: 0.25),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
