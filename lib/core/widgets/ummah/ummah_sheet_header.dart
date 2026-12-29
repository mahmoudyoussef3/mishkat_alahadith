import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';

/// The title row every bottom sheet opens with: the title in
/// `sectionTitle`, an optional line under it, and a close button at the
/// end.
///
/// The drag handle above it, the sheet surface and its 20 radius come from
/// the theme: open the sheet with `showModalBottomSheet(showDragHandle:
/// true)` and leave its colour and shape unset.
class UmmahSheetHeader extends StatelessWidget {
  const UmmahSheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showClose = true,
    this.padding,
  });

  final String title;

  /// What the sheet applies to, in secondary text.
  final String? subtitle;

  /// Shows a close button that pops the sheet with no result.
  final bool showClose;

  /// Defaults to the screen gutter at the sides and 12 below.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final subtitle = this.subtitle;
    return Padding(
      padding:
          padding ??
          EdgeInsetsDirectional.fromSTEB(
            AppSpacing.gutter.w,
            0,
            showClose ? AppSpacing.s1.w : AppSpacing.gutter.w,
            AppSpacing.s3.h,
          ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: TextStyles.sectionTitle.copyWith(
                      color: palette.primaryText,
                    ),
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  SizedBox(height: AppSpacing.s1.h),
                  Text(
                    subtitle,
                    style: TextStyles.bodyMedium.copyWith(
                      fontSize: 13.sp,
                      color: palette.secondaryText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (showClose)
            AppIconButton(
              tooltip: 'إغلاق',
              icon: Icons.close_rounded,
              variant: AppIconButtonVariant.ghost,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
        ],
      ),
    );
  }
}
