import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// The gradients the UmmahAPI features tint their tiles with, all drawn
/// from the app's night indigo, purple and gold so they sit in its theme.
enum UmmahTint {
  night,
  purple,
  gold,
  emerald,
  dusk,
  ocean;

  /// Start and end of the tile's gradient in [palette].
  (Color, Color) colors(AppPalette palette) => switch (this) {
    UmmahTint.night => (palette.heroBackground, palette.headerEnd),
    UmmahTint.purple => (palette.headerStart, palette.heroBackground),
    UmmahTint.gold => (const Color(0xFF8A6418), const Color(0xFF3A2A0A)),
    UmmahTint.emerald => (const Color(0xFF1F6B4D), const Color(0xFF0F2E24)),
    UmmahTint.dusk => (const Color(0xFF6B2E5C), const Color(0xFF241433)),
    UmmahTint.ocean => (const Color(0xFF1F4E79), const Color(0xFF101F38)),
  };
}

/// A large rounded gradient tile, as on the Quranify home: a collection, a
/// tool, a featured entry. Text on it is light in both themes.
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
  final UmmahTint tint;
  final double? width;
  final double? height;

  /// A short label in the top corner, such as «جديد».
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final (start, end) = tint.colors(palette);
    final subtitle = this.subtitle;
    final badge = this.badge;

    return Semantics(
      button: true,
      label: subtitle == null ? title : '$title، $subtitle',
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height ?? 132.h,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22.r),
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [start, end],
              ),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(22.r),
              child: Stack(
                children: [
                  PositionedDirectional(
                    end: -14.r,
                    bottom: -14.r,
                    child: Icon(
                      icon,
                      size: 96.r,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(14.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36.r,
                              height: 36.r,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(icon, size: 20.r, color: Colors.white),
                            ),
                            const Spacer(),
                            if (badge != null)
                              Flexible(
                                flex: 3,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.w,
                                    vertical: 2.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.goldBright,
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Text(
                                    badge,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyles.labelSmall.copyWith(
                                      color: palette.onGoldBright,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.titleMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                          ),
                        ),
                        if (subtitle != null) ...[
                          SizedBox(height: 2.h),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyles.caption.copyWith(
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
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
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Material(
        color: selected ? palette.primarySoft : palette.cardBackground,
        borderRadius: BorderRadius.circular(18.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(
                color: selected ? palette.primaryPurple : palette.border,
              ),
            ),
            child: Row(
              children: [
                if (leading != null) ...[leading!, SizedBox(width: 12.w)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style:
                            titleStyle ??
                            TextStyles.titleSmall.copyWith(
                              color: palette.primaryText,
                              fontWeight: FontWeight.w700,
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
                if (trailing != null) ...[SizedBox(width: 8.w), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A number in a rounded square, as Quranify numbers its surahs; shows
/// [icon] instead while [active].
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
    final side = size ?? 44.r;
    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? palette.primaryPurple : palette.primarySoft,
        borderRadius: BorderRadius.circular(side * 0.32),
      ),
      child:
          active
              ? Icon(icon, size: side * 0.48, color: Colors.white)
              : Text(
                toArabicDigits('$number'),
                style: TextStyles.titleSmall.copyWith(
                  color: palette.purpleText,
                  fontWeight: FontWeight.w800,
                ),
              ),
    );
  }
}

/// A small rounded label with an optional icon: a style, a count, a grade.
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
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: background ?? palette.primarySoft,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14.r, color: fg),
            SizedBox(width: 4.w),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.labelSmall.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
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
      padding: padding ?? EdgeInsets.only(top: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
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
          SizedBox(height: 10.h),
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
    return Material(
      color: palette.cardBackground,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          width: double.infinity,
          padding: padding ?? EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: palette.border),
          ),
          child: child,
        ),
      ),
    );
  }
}
