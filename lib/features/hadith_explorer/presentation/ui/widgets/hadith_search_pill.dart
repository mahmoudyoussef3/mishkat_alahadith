import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// A search pill that opens the search screen rather than taking text.
class HadithSearchPill extends StatelessWidget {
  const HadithSearchPill({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final shape = StadiumBorder(side: BorderSide(color: palette.border));
    return Semantics(
      button: true,
      label: 'البحث في الأحاديث بالإنجليزية',
      excludeSemantics: true,
      child: Material(
        color: palette.cardBackground,
        shape: shape,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: palette.gray),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'ابحث في الأحاديث بالإنجليزية…',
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
