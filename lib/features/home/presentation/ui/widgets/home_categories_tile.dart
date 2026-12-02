import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The way from Home into the hadith categories.
class HomeCategoriesTile extends StatelessWidget {
  const HomeCategoriesTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColorsManager.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18.r),
        side: BorderSide(color: ColorsManager.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: EdgeInsetsDirectional.fromSTEB(14.w, 4.h, 14.w, 4.h),
        leading: CircleAvatar(
          backgroundColor: ColorsManager.primarySoft,
          foregroundColor: ColorsManager.purpleText,
          child: const Icon(Icons.category_rounded),
        ),
        title: Text('تصنيفات الأحاديث', style: TextStyles.titleSmall),
        subtitle: Text(
          'تصفّح الأحاديث حسب الموضوع',
          style: TextStyles.caption,
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: ColorsManager.purpleText,
        ),
        onTap: () => context.pushNamed(Routes.categoriesScreen),
      ),
    );
  }
}
