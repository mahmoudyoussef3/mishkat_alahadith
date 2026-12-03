import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// The way from Home into the hadith categories: one list row on a card.
class HomeCategoriesTile extends StatelessWidget {
  const HomeCategoriesTile({super.key});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.lg.r);

    return Material(
      color: ColorsManager.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: ColorsManager.border),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: () => context.pushNamed(Routes.categoriesScreen),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: ColorsManager.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.md.r),
                ),
                child: Icon(
                  Icons.grid_view_rounded,
                  size: 20.r,
                  color: ColorsManager.purpleText,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('تصنيفات الأحاديث', style: TextStyles.titleMedium),
                    Text(
                      'تصفّح الأحاديث حسب الموضوع',
                      style: TextStyles.caption,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20.r,
                color: ColorsManager.gray,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
