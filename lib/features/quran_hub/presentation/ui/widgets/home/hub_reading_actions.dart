import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

class HubReadingActions extends StatelessWidget {
  const HubReadingActions({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Material(
      color: palette.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        side: BorderSide(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(10.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _MushafHero(),
            SizedBox(height: 6.h),
            const Row(
              children: [
                Expanded(
                  child: _HubShortcut(
                    icon: Icons.headphones_rounded,
                    label: 'القرّاء',
                    route: Routes.quranHubReciters,
                  ),
                ),
                Expanded(
                  child: _HubShortcut(
                    icon: Icons.search_rounded,
                    label: 'بحث الآيات',
                    route: Routes.quranSearch,
                  ),
                ),
                Expanded(
                  child: _HubShortcut(
                    icon: Icons.school_outlined,
                    label: 'التجويد',
                    route: Routes.tajweedGuide,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MushafHero extends StatelessWidget {
  const _MushafHero();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final color = palette.isDark ? palette.onHeader : palette.primaryText;
    return Material(
      color: palette.isDark ? palette.heroBackground : palette.goldSoft,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed(Routes.offlineMushaf),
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

class _HubShortcut extends StatelessWidget {
  const _HubShortcut({
    required this.icon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.sm.r),
      onTap: () => context.pushNamed(route),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSizes.touchTarget.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20.r, color: palette.purpleText),
              SizedBox(height: 4.h),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyles.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
