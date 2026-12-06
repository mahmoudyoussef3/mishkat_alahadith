import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/ui/widgets/home_wird_card.dart';

/// The Home shortcuts to the Quran hub, verse search, and tajweed guide.
class HomeQuranSection extends StatelessWidget {
  const HomeQuranSection({super.key, this.showDailyProgress = false});

  final bool showDailyProgress;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 10.h, 14.w, 12.h),
      decoration: AppSurfaces.card(
        palette,
        radius: AppRadius.lg.r,
        shadow: false,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _MushafPanel(),
          SizedBox(height: 2.h),
          const _QuranShortcuts(),
          if (showDailyProgress) ...[
            Divider(height: 12.h, color: palette.border),
            const HomeWirdCard(embedded: true),
          ],
        ],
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
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed(Routes.quranScreen),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(4.w, 6.h, 4.w, 6.h),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.isDark ? palette.offWhite : palette.goldSoft,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24.r),
                    bottom: Radius.circular(8.r),
                  ),
                  border: Border.all(color: palette.border),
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
                        'القرآن الكريم',
                        style: TextStyles.arabicTitle.copyWith(
                          color: palette.primaryText,
                          fontSize: 23.sp,
                        ),
                      ),
                    ),
                    Text(
                      'المصحف',
                      style: TextStyles.labelMedium.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.arrow_forward_rounded,
                size: 18.r,
                color: palette.purpleText,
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
    return Material(
      type: MaterialType.transparency,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scaledLabelSize = MediaQuery.textScalerOf(
            context,
          ).scale(TextStyles.titleSmall.fontSize!);
          final gap = 8.w;
          final halfWidth = (constraints.maxWidth - gap) / 2;
          final width =
              halfWidth >= 8 * scaledLabelSize + 36.r
                  ? halfWidth
                  : constraints.maxWidth;

          return Wrap(
            spacing: gap,
            children: [
              SizedBox(
                width: width,
                child: const _QuranShortcut(
                  icon: Icons.search_rounded,
                  label: 'بحث الآيات',
                  route: Routes.quranSearch,
                ),
              ),
              SizedBox(
                width: width,
                child: const _QuranShortcut(
                  icon: Icons.school_outlined,
                  label: 'التجويد',
                  route: Routes.tajweedGuide,
                ),
              ),
            ],
          );
        },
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
              Icon(icon, size: 20.r, color: palette.secondaryText),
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
