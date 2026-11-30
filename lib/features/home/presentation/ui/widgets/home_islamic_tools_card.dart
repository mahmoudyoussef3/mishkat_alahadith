import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';

/// The way from Home into the Islamic tools: duas, the Hijri calendar and
/// the prayer timetable.
class HomeIslamicToolsCard extends StatelessWidget {
  const HomeIslamicToolsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return HeroSurface(
      showImage: false,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      onTap: () => context.pushNamed(Routes.islamicTools),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: ColorsManager.goldBright,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              Icons.apps_rounded,
              color: ColorsManager.onGoldBright,
              size: 24.r,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الأدوات الإسلامية',
                  style: TextStyles.titleMedium.copyWith(
                    color: ColorsManager.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  // The 99 names and zakat are hidden for this release; was:
                  // 'الأدعية · الأسماء الحسنى · الزكاة · التقويم · المواقيت'
                  'الأدعية · التقويم · المواقيت',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.caption.copyWith(
                    color: ColorsManager.white.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_left_rounded,
            color: ColorsManager.white.withValues(alpha: 0.72),
          ),
        ],
      ),
    );
  }
}
