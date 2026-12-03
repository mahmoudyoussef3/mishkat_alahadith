import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// A search field that opens the duas search rather than taking text
/// here; drawn like `SearchBarWidget`.
class DuasSearchPill extends StatelessWidget {
  const DuasSearchPill({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      button: true,
      label: 'البحث في الأدعية',
      excludeSemantics: true,
      child: Material(
        color: palette.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          side: BorderSide(color: palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: AppSizes.field.h,
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.s4.w),
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 20.r, color: palette.gray),
                SizedBox(width: AppSpacing.s2.w),
                Expanded(
                  child: Text(
                    'ابحث في نصوص الأدعية',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      color: palette.gray,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
