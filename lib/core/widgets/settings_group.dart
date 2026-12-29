import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// Titled card of settings rows separated by hairlines, with optional
/// content (such as a hint) below the card.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    super.key,
    required this.title,
    required this.children,
    this.footer,
  });

  final String title;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsGroupTitle(title),
        SizedBox(height: 8.h),
        Material(
          color: palette.cardBackground,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg.r),
            side: BorderSide(color: palette.border),
          ),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 1, color: palette.border),
                children[i],
              ],
            ],
          ),
        ),
        if (footer != null) ...[SizedBox(height: 8.h), footer!],
      ],
    );
  }
}

/// The caption over a [SettingsGroup], also used alone for settings that
/// are not rows, such as a row of previews.
class SettingsGroupTitle extends StatelessWidget {
  const SettingsGroupTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: TextStyles.caption.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: AppPaletteOverride.of(context).gray,
          ),
        ),
      ),
    );
  }
}

/// One row of a [SettingsGroup], at least 56 tall: a 36 icon tile on
/// primary-soft, the title, an optional subtitle, an optional current
/// [value] and a trailing control. Tappable rows without a [trailing]
/// widget show a forward chevron.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.iconBackground,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// The setting's current value ("متوسط"), shown before the chevron.
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? iconBackground;

  /// Draws the row in the error colour, e.g. for signing out.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final subtitle = this.subtitle;
    final value = this.value;
    final (wellColor, glyphColor) =
        destructive
            ? (palette.errorSoft, palette.error)
            : (
              iconBackground ?? palette.primarySoft,
              iconColor ?? palette.purpleText,
            );
    final trailing =
        this.trailing ??
        (onTap != null && !destructive
            ? Icon(Icons.chevron_right_rounded, size: 18.r, color: palette.gray)
            : null);

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 56.h),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.s4.w,
            vertical: 10.h,
          ),
          child: Row(
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: wellColor,
                  // A 36 tile nested in the row: md less the 4 between.
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, size: 20.r, color: glyphColor),
              ),
              SizedBox(width: AppSpacing.s3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyles.bodyLarge.copyWith(
                        fontSize: 15.sp,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                        color:
                            destructive ? palette.error : palette.primaryText,
                      ),
                    ),
                    if (subtitle != null && subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: TextStyles.caption.copyWith(
                          fontSize: 13.sp,
                          height: 1.5,
                          color: palette.secondaryText,
                        ),
                      ),
                  ],
                ),
              ),
              if (value != null && value.isNotEmpty) ...[
                SizedBox(width: AppSpacing.s2.w),
                Text(
                  value,
                  style: TextStyles.bodyMedium.copyWith(color: palette.gray),
                ),
              ],
              if (trailing != null) ...[
                SizedBox(
                  width:
                      value != null && value.isNotEmpty
                          ? AppSpacing.s1.w
                          : AppSpacing.s3.w,
                ),
                trailing,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
