import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

class MushafEntryCard extends StatelessWidget {
  const MushafEntryCard({super.key, required this.route});

  final String route;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final color = palette.isDark ? palette.onHeader : palette.primaryText;
    return Material(
      color: palette.isDark ? palette.heroBackground : palette.goldSoft,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed(route),
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.cardBackground,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(22.r),
                    bottom: Radius.circular(8.r),
                  ),
                  border: Border.all(
                    color: palette.isDark ? palette.border : palette.ornament,
                  ),
                ),
                child: SizedBox(
                  width: 44.r,
                  height: 48.r,
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: 24.r,
                    color:
                        palette.isDark ? palette.purpleText : palette.goldInk,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'المصحف الكامل',
                        style: TextStyles.arabicTitle.copyWith(
                          fontSize: 24.sp,
                          color: color,
                        ),
                      ),
                    ),
                    Text(
                      'مصحف المدينة · حفص عن عاصم',
                      style: TextStyles.caption.copyWith(
                        color:
                            palette.isDark
                                ? palette.onHeaderMuted
                                : palette.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.arrow_forward_rounded,
                color: palette.purpleText,
                size: 20.r,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
