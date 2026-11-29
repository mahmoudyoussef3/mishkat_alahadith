import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';

import 'moon_phase_painter.dart';

/// The moon drawn at [size], lit as the phase says; for dark surfaces.
class MoonDisc extends StatelessWidget {
  const MoonDisc({
    super.key,
    required this.illuminatedFraction,
    required this.waxing,
    required this.size,
    this.semanticLabel,
  });

  final double illuminatedFraction;
  final bool waxing;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      image: true,
      label: semanticLabel,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(size),
          painter: MoonPhasePainter(
            illuminatedFraction: illuminatedFraction,
            waxing: waxing,
            litColor: palette.goldBright,
            shadowColor: Colors.white.withValues(alpha: 0.10),
            glowColor: palette.goldBright.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }
}
