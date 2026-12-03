import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/mishkat_arch.dart';

/// Photograph offered as a background in the share-image editor. The app's
/// own surfaces no longer draw it.
const String kMosqueImage =
    'assets/images/moon-light-shine-through-window-into-islamic-mosque-interior.jpg';

/// Kept for callers that still name it; the header surface no longer draws
/// a photograph.
enum HeroScrim { vertical, horizontal }

/// The solid header surface (`header` token) for featured content: the
/// hadith of the day, the next prayer, the account card. Text drawn on it
/// uses `onHeader` / `onHeaderMuted`.
///
/// The design system keeps stock photography away from sacred text, so the
/// panel is flat indigo. [showArch] adds the mishkat motif as a watermark;
/// reserve it for the hadith of the day and other "light from the niche"
/// moments.
class HeroSurface extends StatelessWidget {
  const HeroSurface({
    super.key,
    required this.child,
    this.radius,
    this.padding,
    this.showArch = false,
    this.onTap,
    @Deprecated('The header surface is solid; photographs were removed.')
    this.showImage = false,
    @Deprecated('The header surface is solid; photographs were removed.')
    this.imageOpacity = 0,
    @Deprecated('The header surface is solid; photographs were removed.')
    this.scrim = HeroScrim.vertical,
  });

  final Widget child;
  final double? radius;
  final EdgeInsetsGeometry? padding;

  /// Draws the line-drawn arch and lamp at the end edge, behind [child].
  final bool showArch;
  final VoidCallback? onTap;
  final bool showImage;
  final double imageOpacity;
  final HeroScrim scrim;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final borderRadius = BorderRadius.circular(radius ?? AppRadius.lg.r);
    final content = Padding(
      padding: padding ?? EdgeInsets.all(AppSpacing.s5.r),
      child: child,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.heroBackground,
        borderRadius: borderRadius,
        border: palette.isDark ? Border.all(color: palette.border) : null,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            if (showArch)
              PositionedDirectional(
                end: 16.w,
                top: 12.h,
                child: MishkatArch(
                  color: palette.goldBright.withValues(alpha: 0.4),
                  width: 92.r,
                ),
              ),
            if (onTap == null)
              content
            else
              Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap, child: content),
              ),
          ],
        ),
      ),
    );
  }
}
