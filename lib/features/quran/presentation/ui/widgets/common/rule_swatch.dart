import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

/// The small colour square that keys a tajweed rule.
class RuleSwatch extends StatelessWidget {
  final Color color;
  final double size;

  const RuleSwatch({super.key, required this.color, this.size = 12});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size.r * 0.3),
      ),
    );
  }
}

/// A rule's swatch in a sunken well, at the start of a row.
class RuleWell extends StatelessWidget {
  final Color color;
  final double size;

  const RuleWell({super.key, required this.color, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.r,
      height: size.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppPaletteOverride.of(context).lightGray,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
      ),
      child: RuleSwatch(color: color, size: size * 0.37),
    );
  }
}
