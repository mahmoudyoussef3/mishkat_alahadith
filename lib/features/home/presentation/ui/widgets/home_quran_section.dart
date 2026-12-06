import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// The Home shortcuts to the Quran hub, verse search, and tajweed guide.
class HomeQuranSection extends StatelessWidget {
  const HomeQuranSection({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: AppSurfaces.card(
        palette,
        radius: AppRadius.lg.r,
        shadow: false,
      ).copyWith(color: palette.isDark ? null : palette.goldSoft),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const mushaf = _MushafPanel();
          const shortcuts = _QuranShortcuts();
          final labelSize = TextStyles.titleSmall.fontSize!;
          final minSideBySideWidth =
              11 * MediaQuery.textScalerOf(context).scale(labelSize) + 96.w;

          if (constraints.maxWidth < minSideBySideWidth) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [mushaf, SizedBox(height: 8.h), shortcuts],
            );
          }

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(flex: 5, child: mushaf),
                SizedBox(width: 8.w),
                const Expanded(flex: 4, child: Center(child: shortcuts)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MushafPanel extends StatelessWidget {
  const _MushafPanel();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Material(
      color: palette.isDark ? palette.offWhite : palette.cardBackground,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed(Routes.quranScreen),
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color:
                      palette.isDark
                          ? palette.cardBackground
                          : palette.goldSoft,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24.r),
                    bottom: Radius.circular(8.r),
                  ),
                  border: Border.all(color: palette.border),
                ),
                child: SizedBox(
                  width: 46.r,
                  height: 50.r,
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: 24.r,
                    color:
                        palette.isDark ? palette.purpleText : palette.goldInk,
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              Semantics(
                header: true,
                child: Text(
                  'القرآن الكريم',
                  style: TextStyles.arabicTitle.copyWith(
                    color: palette.primaryText,
                    fontSize: 21.sp,
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'المصحف',
                      style: TextStyles.labelMedium.copyWith(
                        color: palette.purpleText,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18.r,
                    color: palette.purpleText,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuranShortcuts extends StatelessWidget {
  const _QuranShortcuts();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Material(
      color: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _QuranShortcut(
            icon: Icons.search_rounded,
            label: 'بحث الآيات',
            route: Routes.quranSearch,
          ),
          Divider(
            height: 1,
            indent: 8.w,
            endIndent: 8.w,
            color: palette.border,
          ),
          const _QuranShortcut(
            icon: Icons.school_outlined,
            label: 'التجويد',
            route: Routes.tajweedGuide,
          ),
        ],
      ),
    );
  }
}

class _QuranShortcut extends StatelessWidget {
  const _QuranShortcut({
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
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
          child: Row(
            children: [
              Icon(icon, size: 20.r, color: palette.purpleText),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  label,
                  style: TextStyles.titleSmall.copyWith(
                    color: palette.primaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
