import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// A search pill that opens the duas search rather than taking text here.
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
        borderRadius: BorderRadius.circular(28.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28.r),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: palette.gray),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    'ابحث في الأدعية بالعربية أو الإنجليزية',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.bodyMedium.copyWith(color: palette.gray),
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
