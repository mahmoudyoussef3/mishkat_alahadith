import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// Entry point for browsing hadith by topic from Home and Library.
class HadithCategoriesEntryCard extends StatelessWidget {
  const HadithCategoriesEntryCard({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    if (compact) {
      return Material(
        type: MaterialType.transparency,
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md.r),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
          leading: Icon(Icons.grid_view_rounded, color: palette.purpleText),
          title: Text(
            'تصنيفات الأحاديث',
            style: TextStyles.titleSmall.copyWith(color: palette.primaryText),
          ),
          trailing: Icon(
            Icons.arrow_forward_rounded,
            color: palette.purpleText,
          ),
          onTap: () => context.pushNamed(Routes.categoriesScreen),
        ),
      );
    }
    return Material(
      color: palette.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        side: BorderSide(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed(Routes.categoriesScreen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.all(AppSpacing.s4.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'تصنيفات الأحاديث',
                    style: TextStyles.titleLarge.copyWith(
                      color: palette.primaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'تصفّح أحاديث الفقه والسيرة والآداب وغيرها من الموضوعات.',
                    style: TextStyles.bodySmall.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            Ink(
              decoration: BoxDecoration(
                color: palette.offWhite,
                border: Border(top: BorderSide(color: palette.border)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.s4.r,
                  vertical: 10.h,
                ),
                child: Text(
                  'عرض جميع التصنيفات',
                  style: TextStyles.actionLabel.copyWith(
                    color: palette.purpleText,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
