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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _MushafHero(),
        SizedBox(height: 12.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: _HubShortcut(
                icon: Icons.headphones_rounded,
                label: 'القرّاء',
                route: Routes.quranHubReciters,
              ),
            ),
            SizedBox(width: 8.w),
            const Expanded(
              child: _HubShortcut(
                icon: Icons.search_rounded,
                label: 'بحث الآيات',
                route: Routes.quranSearch,
              ),
            ),
            SizedBox(width: 8.w),
            const Expanded(
              child: _HubShortcut(
                icon: Icons.school_outlined,
                label: 'التجويد',
                route: Routes.tajweedGuide,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MushafHero extends StatelessWidget {
  const _MushafHero();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Material(
      color: palette.heroBackground,
      borderRadius: BorderRadius.circular(AppRadius.lg.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed(Routes.offlineMushaf),
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.md.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(10.r),
                      child: Icon(
                        Icons.menu_book_rounded,
                        size: 26.r,
                        color: palette.primaryPurple,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: palette.onHeader,
                    size: 22.r,
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Text(
                'المصحف الكامل',
                style: TextStyles.headlineSmall.copyWith(
                  color: palette.onHeader,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'مصحف المدينة · حفص عن عاصم',
                style: TextStyles.bodyMedium.copyWith(
                  color: palette.onHeaderMuted,
                ),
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
    return OutlinedButton(
      onPressed: () => context.pushNamed(route),
      style: OutlinedButton.styleFrom(
        backgroundColor: palette.cardBackground,
        foregroundColor: palette.purpleText,
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 12.h),
        side: BorderSide(color: palette.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22.r),
          SizedBox(height: 6.h),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
