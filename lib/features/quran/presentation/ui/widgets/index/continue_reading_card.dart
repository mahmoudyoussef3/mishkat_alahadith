import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_juz.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_metrics.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/quran_index/quran_index_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/helpers/quran_ui_helpers.dart';
import 'package:mushaf_text/mushaf_text.dart' show toArabicNumerals;
import 'package:shimmer/shimmer.dart';

/// Takes the reader back to the page they stopped on and shows how far
/// through the mushaf it is, or invites them to start from Al-Fātiḥah the
/// first time.
class ContinueReadingCard extends StatelessWidget {
  final ValueChanged<int> onOpenPage;

  const ContinueReadingCard({super.key, required this.onOpenPage});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranIndexCubit, QuranIndexState>(
      buildWhen:
          (previous, current) =>
              previous.runtimeType != current.runtimeType ||
              (previous is QuranIndexLoaded &&
                  current is QuranIndexLoaded &&
                  (previous.lastRead?.page != current.lastRead?.page ||
                      previous.lastReadInfo != current.lastReadInfo)),
      builder:
          (context, state) => switch (state) {
            QuranIndexLoading() => const _HeroShimmer(),
            QuranIndexFailure() => const SizedBox.shrink(),
            QuranIndexLoaded() => _ContinueReadingHero(
              state: state,
              onOpenPage: onOpenPage,
            ),
          },
    );
  }
}

class _ContinueReadingHero extends StatelessWidget {
  final QuranIndexLoaded state;
  final ValueChanged<int> onOpenPage;

  const _ContinueReadingHero({required this.state, required this.onOpenPage});

  @override
  Widget build(BuildContext context) {
    final lastRead = state.lastRead;
    final page = lastRead?.page ?? QuranMetrics.firstPage;
    final surah = state.resumeSurah;
    final juz =
        state.lastReadInfo?.juz ??
        QuranJuz.containingPage(state.juzList, page)?.number;
    final title = surah == null ? 'القرآن الكريم' : 'سورة ${surah.nameArabic}';

    final palette = AppPaletteOverride.of(context);
    const foreground = Colors.white;
    final small = TextStyles.caption.copyWith(
      color: foreground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Semantics(
      button: true,
      label:
          lastRead == null
              ? 'ابدأ القراءة من $title'
              : 'تابع القراءة: $title، الصفحة ${toArabicNumerals(page)}',
      onTap: () => onOpenPage(page),
      excludeSemantics: true,
      child: Material(
        color: palette.primaryPurple,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
        ),
        child: InkWell(
          splashColor: foreground.withValues(alpha: 0.16),
          highlightColor: foreground.withValues(alpha: 0.08),
          onTap: () => onOpenPage(page),
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lastRead == null
                                ? 'ابدأ القراءة'
                                : 'تابع من حيث توقفت',
                            style: TextStyles.caption.copyWith(
                              color: foreground,
                            ),
                          ),
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyles.arabicTitle.copyWith(
                              fontSize: 22.sp,
                              color: foreground,
                            ),
                          ),
                          Text(
                            juz == null
                                ? 'الصفحة ${toArabicNumerals(page)}'
                                : juzTitle(juz),
                            style: TextStyles.titleSmall.copyWith(
                              color: foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Container(
                      width: 48.r,
                      height: 48.r,
                      decoration: BoxDecoration(
                        color: foreground.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(AppRadius.md.r),
                      ),
                      child: Icon(
                        Icons.auto_stories_rounded,
                        size: 24.r,
                        color: foreground,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                if (lastRead == null)
                  Text(
                    [
                      arabicCount(QuranMetrics.surahCount, ArabicNoun.surah),
                      arabicCount(QuranMetrics.juzCount, ArabicNoun.juz),
                      arabicCount(QuranMetrics.pageCount, ArabicNoun.page),
                    ].join(' · '),
                    style: small,
                  )
                else ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: LinearProgressIndicator(
                      value: page / QuranMetrics.pageCount,
                      minHeight: 6.h,
                      color: foreground,
                      backgroundColor: foreground.withValues(alpha: 0.24),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'الصفحة ${toArabicNumerals(page)} من '
                          '${toArabicNumerals(QuranMetrics.pageCount)}',
                          style: small,
                        ),
                      ),
                      Text(
                        '${toArabicNumerals(page * 100 ~/ QuranMetrics.pageCount)}٪'
                        ' من المصحف',
                        style: small,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroShimmer extends StatelessWidget {
  const _HeroShimmer();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Shimmer.fromColors(
      baseColor: palette.shimmerBase,
      highlightColor: palette.shimmerHighlight,
      child: Container(
        height: 132.h,
        decoration: BoxDecoration(
          color: palette.shimmerBase,
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
        ),
      ),
    );
  }
}
