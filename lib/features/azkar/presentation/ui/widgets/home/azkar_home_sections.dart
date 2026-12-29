import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/section_header.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/ui/helpers/azkar_ui_helpers.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/ui/widgets/common/azkar_list.dart';
import 'package:shimmer/shimmer.dart';

import 'azkar_category_list.dart';
import 'azkar_collection_filter.dart';
import 'azkar_daily_grid.dart';
import 'azkar_favorites_section.dart';
import 'azkar_suggestion_card.dart';

/// Everything on the azkar home below the search field, while not
/// searching: the suggestion for the hour, the daily chapters, the
/// favourites and the whole book by theme.
class AzkarHomeSections extends StatelessWidget {
  const AzkarHomeSections({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter.w,
            AppSpacing.s6.h,
            AppSpacing.gutter.w,
            0,
          ),
          sliver: const SliverToBoxAdapter(child: AzkarSuggestionCard()),
        ),
        const SliverToBoxAdapter(child: SectionHeader(title: 'أذكار اليوم')),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
          sliver: const SliverToBoxAdapter(child: AzkarDailyGrid()),
        ),
        const SliverToBoxAdapter(child: AzkarFavoritesSection()),
        const SliverToBoxAdapter(
          child: SectionHeader(title: 'أبواب حصن المسلم'),
        ),
        const SliverToBoxAdapter(child: AzkarCollectionFilter()),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter.w,
            AppSpacing.s4.h,
            AppSpacing.gutter.w,
            0,
          ),
          sliver: const AzkarCategoryList(),
        ),
        const SliverToBoxAdapter(child: AzkarSourceNote()),
      ],
    );
  }
}

/// Where the text and the recitations come from.
class AzkarSourceNote extends StatelessWidget {
  const AzkarSourceNote({super.key});

  @override
  Widget build(BuildContext context) {
    final style = TextStyles.caption.copyWith(
      height: 1.7,
      color: AppPaletteOverride.of(context).gray,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s8.w,
        AppSpacing.s6.h,
        AppSpacing.s8.w,
        0,
      ),
      child: Column(
        children: [
          Text(
            'الأذكار من كتاب «$kHisnAlMuslim» للشيخ سعيد بن علي بن وهف '
            'القحطاني، والتلاوات $kAzkarReciter.',
            textAlign: TextAlign.center,
            style: style,
          ),
          Text(
            'Islamic Pro Azkar API · MIT',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: style,
          ),
        ],
      ),
    );
  }
}

/// Placeholders for the suggestion card and the chapter list while the book
/// loads.
class AzkarHomeShimmer extends StatelessWidget {
  const AzkarHomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter.w,
        AppSpacing.s6.h,
        AppSpacing.gutter.w,
        0,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Shimmer.fromColors(
              baseColor: palette.shimmerBase,
              highlightColor: palette.shimmerHighlight,
              child: Container(
                height: 160.h,
                decoration: BoxDecoration(
                  color: palette.shimmerBase,
                  borderRadius: BorderRadius.circular(AppRadius.lg.r),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s6.h)),
          const AzkarListShimmer(),
        ],
      ),
    );
  }
}
