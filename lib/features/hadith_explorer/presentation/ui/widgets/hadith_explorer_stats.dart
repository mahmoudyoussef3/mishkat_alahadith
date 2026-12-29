import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_collections_overview.dart';

import '../../logic/hadith_collections/hadith_collections_cubit.dart';

/// How many hadiths the explorer holds, in how many books; hidden until
/// the collections are read.
class HadithExplorerStats extends StatelessWidget {
  const HadithExplorerStats({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      HadithCollectionsCubit,
      HadithCollectionsState,
      HadithCollectionsOverview?
    >(
      selector:
          (state) => switch (state) {
            HadithCollectionsLoaded(:final overview) => overview,
            _ => null,
          },
      builder: (context, overview) {
        if (overview == null) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
          child: _StatsCard(overview: overview),
        );
      },
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.overview});

  final HadithCollectionsOverview overview;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return UmmahCard(
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.md.r),
            ),
            child: Icon(
              Icons.auto_stories_rounded,
              color: palette.purpleText,
              size: AppSizes.icon.r,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  arabicCount(overview.totalHadiths, ArabicNoun.hadith),
                  style: TextStyles.titleLarge.copyWith(
                    color: palette.primaryText,
                  ),
                ),
                Text(
                  'في ${arabicCount(overview.collections.length, ArabicNoun.book)}'
                  ' بالعربية مع الترجمة الإنجليزية',
                  style: TextStyles.caption.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
