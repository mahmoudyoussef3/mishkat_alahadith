import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// Legacy tints of the UmmahAPI tiles and banners.
///
/// The design system draws no hue gradients and keeps colour for meaning,
/// so every tint now resolves to the solid header surface; the values stay
/// so callers that pick a tint per item keep compiling.
enum UmmahTint {
  night,
  purple,
  gold,
  emerald,
  dusk,
  ocean;

  /// The surface a legacy gradient is painted with in [palette]: the header
  /// colour at both stops, so it renders solid and keeps `onHeader` text
  /// legible in both themes.
  (Color, Color) colors(AppPalette palette) => (
    palette.heroBackground,
    palette.heroBackground,
  );
}

/// A tile on the page: a collection, a tool, a featured entry. A solid card
/// with a hairline, an icon well in primary-soft, the title and an optional
/// subtitle.
class UmmahGradientTile extends StatelessWidget {
  const UmmahGradientTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.tint = UmmahTint.purple,
    this.width,
    this.height,
    this.badge,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;

  /// Kept for callers; tiles are drawn solid, so it no longer changes the
  /// colour.
  final UmmahTint tint;
  final double? width;
  final double? height;

  /// A short label in the top corner, such as «جديد».
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final subtitle = this.subtitle;
    final badge = this.badge;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg.r),
      side: BorderSide(color: palette.border),
    );

    return Semantics(
      button: true,
      label: subtitle == null ? title : '$title، $subtitle',
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height ?? 132.h,
        child: Material(
          color: palette.cardBackground,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: shape,
            // A short tile (a row of chips, say) puts the icon beside the
            // text; a tall one stacks them.
            child: LayoutBuilder(
              builder: (context, constraints) {
                final well = Container(
                  width: 40.r,
                  height: 40.r,
                  decoration: BoxDecoration(
                    color: palette.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.md.r),
                  ),
                  child: Icon(
                    icon,
                    size: AppSizes.icon.r,
                    color: palette.purpleText,
                  ),
                );
                final text = Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.titleMedium.copyWith(
                        color: palette.primaryText,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.caption.copyWith(color: palette.gray),
                      ),
                    ],
                  ],
                );
                final chip = badge == null ? null : UmmahChip(label: badge);

                if (constraints.maxHeight < 130.h) {
                  return Padding(
                    padding: EdgeInsets.all(AppSpacing.s3.r),
                    child: Row(
                      children: [
                        well,
                        SizedBox(width: AppSpacing.s3.w),
                        Expanded(child: text),
                        if (chip != null) ...[
                          SizedBox(width: AppSpacing.s2.w),
                          chip,
                        ],
                      ],
                    ),
                  );
                }
                // Tall: the well at the top, the text settled at the bottom.
                return Padding(
                  padding: EdgeInsets.all(AppSpacing.s3.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          well,
                          const Spacer(),
                          if (chip != null) Flexible(flex: 3, child: chip),
                        ],
                      ),
                      const Spacer(),
                      text,
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A list row on a card: a [leading] well, a title over a subtitle, and a
/// [trailing] control — the row every UmmahAPI list is made of.
class UmmahListTile extends StatelessWidget {
  const UmmahListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.titleStyle,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final subtitle = this.subtitle;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      side: BorderSide(
        color: selected ? palette.primaryPurple : palette.border,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.s2.h),
      child: Material(
        color: selected ? palette.primarySoft : palette.cardBackground,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 60.h),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.s4.w,
                vertical: AppSpacing.s3.h,
              ),
              child: Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    SizedBox(width: AppSpacing.s3.w),
                  ],
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              titleStyle ??
                              TextStyles.titleMedium.copyWith(
                                color: palette.primaryText,
                              ),
                        ),
                        if (subtitle != null && subtitle.isNotEmpty) ...[
                          SizedBox(height: 2.h),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyles.caption.copyWith(
                              color: palette.secondaryText,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    SizedBox(width: AppSpacing.s2.w),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A number in a pill, the leading mark of a numbered row (a surah, a
/// day, a name); shows [icon] instead while [active].
///
/// [size] is the pill's height (36 by default); long numbers widen it.
class UmmahNumberBadge extends StatelessWidget {
  const UmmahNumberBadge({
    super.key,
    required this.number,
    this.active = false,
    this.icon = Icons.graphic_eq_rounded,
    this.size,
  });

  final int number;
  final bool active;
  final IconData icon;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final side = size ?? AppSizes.chip.r;
    return Container(
      constraints: BoxConstraints(minWidth: side, minHeight: side),
      height: side,
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      decoration: ShapeDecoration(
        color: active ? palette.primaryPurple : palette.primarySoft,
        shape: const StadiumBorder(),
      ),
      // A min-size row centres its child without stretching the pill.
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (active)
            Icon(icon, size: side * 0.5, color: ColorsManager.white)
          else
            Text(
              toArabicDigits('$number'),
              maxLines: 1,
              style: TextStyles.chipLabel.copyWith(
                color: palette.purpleText,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
  }
}

/// A small label with an optional icon: a style, a count, a status. The
/// badge token: 28 tall, a pill, `chipLabel` text, primary-soft by default.
class UmmahChip extends StatelessWidget {
  const UmmahChip({
    super.key,
    required this.label,
    this.icon,
    this.foreground,
    this.background,
  });

  final String label;
  final IconData? icon;
  final Color? foreground;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final fg = foreground ?? palette.purpleText;
    final icon = this.icon;
    return Container(
      constraints: BoxConstraints(minHeight: AppSizes.badge.r),
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: ShapeDecoration(
        color: background ?? palette.primarySoft,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14.r, color: fg),
            SizedBox(width: AppSpacing.s1.w),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.chipLabel.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// A section of a screen: a bold title, an optional "see all" link, and
/// [child] under it.
class UmmahSection extends StatelessWidget {
  const UmmahSection({
    super.key,
    required this.title,
    required this.child,
    this.actionLabel,
    this.onAction,
    this.padding,
  });

  final String title;
  final Widget child;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final actionLabel = this.actionLabel;
    return Padding(
      padding: padding ?? EdgeInsets.only(top: AppSpacing.s6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: TextStyles.sectionTitle.copyWith(
                        color: palette.primaryText,
                      ),
                    ),
                  ),
                ),
                if (actionLabel != null && onAction != null)
                  TextButton(
                    onPressed: onAction,
                    child: Text(
                      actionLabel,
                      style: TextStyles.actionLabel.copyWith(
                        color: palette.purpleText,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.s3.h),
          child,
        ],
      ),
    );
  }
}

/// A plain card on the reading paper, with a hairline border.
class UmmahCard extends StatelessWidget {
  const UmmahCard({super.key, required this.child, this.padding, this.onTap});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg.r),
      side: BorderSide(color: palette.border),
    );
    return Material(
      color: palette.cardBackground,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Container(
          width: double.infinity,
          padding: padding ?? EdgeInsets.all(AppSpacing.s4.r),
          child: child,
        ),
      ),
    );
  }
}
