import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// A search field on Home that opens the search screen, so the most common
/// task is one tap from launch.
class HomeSearchEntry extends StatelessWidget {
  const HomeSearchEntry({super.key});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md.r);

    return Semantics(
      button: true,
      label: 'ابحث في الأحاديث',
      excludeSemantics: true,
      child: Material(
        color: ColorsManager.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: ColorsManager.border),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: () => context.pushNamed(Routes.searchScreen),
          child: SizedBox(
            height: AppSizes.field.h,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 20.r,
                    color: ColorsManager.gray,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'ابحث في الأحاديث',
                    style: TextStyles.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      color: ColorsManager.gray,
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
