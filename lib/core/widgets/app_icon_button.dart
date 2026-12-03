import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';

enum AppIconButtonVariant {
  /// No fill or border, in ink: the default for app bars and headers.
  plain,

  /// Card surface with a hairline border, for a standalone action that
  /// sits on the page rather than in a header.
  outlined,

  /// Brand-tinted fill, for a selected or emphasised action.
  tonal,

  /// Solid brand fill, for the primary action of a group.
  filled,

  /// Translucent white, for buttons drawn over dark imagery.
  glass,

  /// No fill, in the muted on-header colour: actions inside the header
  /// surface (the hadith of the day, header cards).
  onHeader,

  /// No fill or border, for quiet actions in a card's footer.
  ghost,
}

/// Icon button used in headers, toolbars and cards. Always at least a 44pt
/// touch target.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.onPressed,
    this.tooltip,
    this.icon,
    this.child,
    this.variant = AppIconButtonVariant.plain,
    this.size,
  }) : assert(icon != null || child != null);

  /// Read by screen readers and shown on long press.
  final String? tooltip;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Replaces [icon], e.g. for an animated icon.
  final Widget? child;
  final AppIconButtonVariant variant;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final (background, foreground, border) = switch (variant) {
      AppIconButtonVariant.plain => (
        Colors.transparent,
        palette.primaryText,
        Colors.transparent,
      ),
      AppIconButtonVariant.outlined => (
        palette.cardBackground,
        palette.primaryText,
        palette.border,
      ),
      AppIconButtonVariant.tonal => (
        palette.primarySoft,
        palette.purpleText,
        Colors.transparent,
      ),
      AppIconButtonVariant.filled => (
        palette.primaryPurple,
        ColorsManager.white,
        Colors.transparent,
      ),
      AppIconButtonVariant.glass => (
        ColorsManager.white.withValues(alpha: 0.14),
        ColorsManager.white,
        ColorsManager.white.withValues(alpha: 0.22),
      ),
      AppIconButtonVariant.onHeader => (
        Colors.transparent,
        palette.onHeaderMuted,
        Colors.transparent,
      ),
      AppIconButtonVariant.ghost => (
        Colors.transparent,
        palette.secondaryText,
        Colors.transparent,
      ),
    };
    final dimension = size ?? 44.r;
    final enabled = onPressed != null;

    final button = Material(
      // A disabled solid button falls back to a neutral fill.
      color:
          enabled || variant != AppIconButtonVariant.filled
              ? background
              : palette.lightGray,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: BorderSide(color: border),
      ),
      child: InkWell(
        onTap: onPressed,
        child: SizedBox.square(
          dimension: dimension,
          child: IconTheme.merge(
            data: IconThemeData(
              color:
                  enabled
                      ? foreground
                      : variant == AppIconButtonVariant.filled
                      ? palette.disabledText
                      : foreground.withValues(alpha: 0.35),
              size: dimension * 0.5 > 22.r ? 22.r : dimension * 0.5,
            ),
            child: Center(child: child ?? Icon(icon)),
          ),
        ),
      ),
    );
    final tooltip = this.tooltip;
    if (tooltip == null) return button;
    return Tooltip(message: tooltip, child: button);
  }
}
