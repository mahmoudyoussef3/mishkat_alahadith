import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';

/// One way into an UmmahAPI feature.
class _Tool {
  final String title;
  final String subtitle;
  final IconData icon;
  final UmmahTint tint;
  final String route;

  const _Tool(this.title, this.subtitle, this.icon, this.tint, this.route);
}

/// Every Islamic tool built on UmmahAPI, as a Quranify-style grid: the
/// Quran hub first, then duas, the calendar and the prayer timetable.
///
/// The hadith explorer, the 99 names, zakat, Islamic names and the data
/// source screen are hidden for this release: their tiles are commented
/// out below, while their screens, routes and DI stay in place.
class IslamicToolsScreen extends StatelessWidget {
  const IslamicToolsScreen({super.key});

  static const _tools = [
    // HIDDEN FOR THIS RELEASE — uncomment to bring the tool back.
    // _Tool(
    //   'مستكشف الحديث',
    //   'عشرة كتب بالعربية مع الترجمة الإنجليزية',
    //   Icons.auto_stories_rounded,
    //   UmmahTint.emerald,
    //   Routes.hadithExplorer,
    // ),
    _Tool(
      'الأدعية',
      '١٢٧ دعاءً من القرآن والسنة في ٢٧ باباً',
      Icons.front_hand_rounded,
      UmmahTint.purple,
      Routes.duasHome,
    ),
    // HIDDEN FOR THIS RELEASE — uncomment to bring the tool back.
    // _Tool(
    //   'أسماء الله الحسنى',
    //   'المعاني وأسماء كل يوم',
    //   Icons.brightness_7_rounded,
    //   UmmahTint.gold,
    //   Routes.asmaUlHusna,
    // ),
    _Tool(
      'التقويم الهجري',
      'التحويل والمناسبات وأطوار القمر',
      Icons.calendar_month_rounded,
      UmmahTint.ocean,
      Routes.islamicCalendar,
    ),
    _Tool(
      'جدول المواقيت',
      'الشهر كاملاً والقبلة',
      Icons.schedule_rounded,
      UmmahTint.night,
      Routes.prayerTimetable,
    ),
    // HIDDEN FOR THIS RELEASE — uncomment to bring the tool back.
    // _Tool(
    //   'حاسبة الزكاة',
    //   'زكاة المال والزروع بأسعار الذهب اليوم',
    //   Icons.volunteer_activism_rounded,
    //   UmmahTint.gold,
    //   Routes.zakat,
    // ),
    // HIDDEN FOR THIS RELEASE — uncomment to bring the tool back.
    // _Tool(
    //   'الأسماء الإسلامية',
    //   'معاني ٢١٠ أسماء وأصولها وجذورها',
    //   Icons.badge_rounded,
    //   UmmahTint.dusk,
    //   Routes.islamicNames,
    // ),
    // HIDDEN FOR THIS RELEASE — uncomment to bring the tool back.
    // _Tool(
    //   'مصدر البيانات',
    //   'حالة الخدمة وحدود الاستخدام',
    //   Icons.cloud_done_rounded,
    //   UmmahTint.purple,
    //   Routes.ummahApiStatus,
    // ),
  ];

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'الأدوات الإسلامية',
      subtitle: 'القرآن والسنة والعبادات في مكان واحد',
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter.w,
            AppSpacing.s3.h,
            AppSpacing.gutter.w,
            0,
          ),
          sliver: const SliverToBoxAdapter(child: _QuranHubBanner()),
        ),
        SliverPadding(
          padding: EdgeInsets.all(AppSpacing.gutter.r),
          sliver: SliverGrid.builder(
            itemCount: _tools.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12.h,
              crossAxisSpacing: 12.w,
              mainAxisExtent: 140.h,
            ),
            itemBuilder: (context, index) {
              final tool = _tools[index];
              return UmmahGradientTile(
                title: tool.title,
                subtitle: tool.subtitle,
                icon: tool.icon,
                tint: tool.tint,
                height: 140.h,
                onTap: () => Navigator.of(context).pushNamed(tool.route),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The Quran hub, the toolkit's centrepiece, as a wide featured card.
class _QuranHubBanner extends StatelessWidget {
  const _QuranHubBanner();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return HeroSurface(
      onTap: () => Navigator.of(context).pushNamed(Routes.quranHub),
      child: Row(
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            // Gold marks the Quran's way in, as it does across the app.
            decoration: BoxDecoration(
              color: palette.goldBright,
              borderRadius: BorderRadius.circular(AppRadius.md.r),
            ),
            child: Icon(
              Icons.headphones_rounded,
              color: palette.onGoldBright,
              size: 28.r,
            ),
          ),
          SizedBox(width: AppSpacing.s4.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'القرآن الكريم',
                  style: TextStyles.titleLarge.copyWith(
                    color: palette.onHeader,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '١٣ قارئاً · التفسير · المتشابهات',
                  style: TextStyles.caption.copyWith(
                    color: palette.onHeaderMuted,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: palette.onHeaderMuted),
        ],
      ),
    );
  }
}
