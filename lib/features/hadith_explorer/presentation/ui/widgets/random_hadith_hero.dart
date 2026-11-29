import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';

import '../../logic/random_hadith/random_hadith_cubit.dart';
import '../hadith_collection_labels.dart';
import '../hadith_share_text.dart';
import 'hadith_collection_filter.dart';
import 'hadith_grade_chip.dart';

/// The pills choosing which collection the random hadith comes from.
class RandomHadithFilter extends StatelessWidget {
  const RandomHadithFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<RandomHadithCubit, RandomHadithState, String?>(
      selector: (state) => state.collection,
      builder:
          (context, collection) => HadithCollectionFilter(
            selected: collection,
            onSelected: context.read<RandomHadithCubit>().selectCollection,
          ),
    );
  }
}

/// The random hadith on a night panel: the start of its Arabic text and
/// translation, where it is from, and a button for another.
class RandomHadithHero extends StatelessWidget {
  const RandomHadithHero({super.key, required this.onOpen});

  final ValueChanged<UmmahHadith> onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RandomHadithCubit, RandomHadithState>(
      builder:
          (context, state) => switch (state) {
            RandomHadithLoaded(:final hadith) => _HeroCard(
              hadith: hadith,
              refreshing: false,
              onOpen: onOpen,
            ),
            RandomHadithLoading(previous: final hadith?) => _HeroCard(
              hadith: hadith,
              refreshing: true,
              onOpen: onOpen,
            ),
            RandomHadithLoading() => UmmahLoadingList(
              count: 1,
              itemHeight: 220.h,
              padding: EdgeInsets.zero,
            ),
            RandomHadithFailure(:final message) => UmmahCard(
              child: StateMessage.error(
                message: message,
                onRetry: context.read<RandomHadithCubit>().load,
              ),
            ),
          },
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.hadith,
    required this.refreshing,
    required this.onOpen,
  });

  final UmmahHadith hadith;
  final bool refreshing;
  final ValueChanged<UmmahHadith> onOpen;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final arabic = hadith.arabic;
    final english = hadith.english;
    final grade = hadith.grade;
    final source = HadithCollectionLabels.shortName(
      hadith.collection,
      fallback: hadith.collectionName,
    );

    return HeroSurface(
      onTap: () => onOpen(hadith),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.format_quote_rounded,
                color: palette.goldBright,
                size: 26.r,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  '$source · رقم ${arabicHadithNumber(hadith.number)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.caption.copyWith(
                    color: ColorsManager.white.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (grade != null) ...[
                HadithGradeChip(grade: grade),
                SizedBox(width: 8.w),
              ],
              AppIconButton(
                tooltip: 'حديث آخر',
                variant: AppIconButtonVariant.glass,
                size: 38.r,
                icon: Icons.refresh_rounded,
                onPressed:
                    refreshing ? null : context.read<RandomHadithCubit>().load,
                child:
                    refreshing
                        ? SizedBox.square(
                          dimension: 16.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: ColorsManager.white,
                          ),
                        )
                        : null,
              ),
            ],
          ),
          SizedBox(height: 14.h),
          if (arabic != null)
            Text(
              arabic,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.readingMedium.copyWith(
                fontSize: 17.sp,
                color: ColorsManager.white,
              ),
            ),
          if (english != null) ...[
            SizedBox(height: 10.h),
            Text(
              english,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              style: TextStyles.bodySmall.copyWith(
                color: ColorsManager.white.withValues(alpha: 0.75),
              ),
            ),
          ],
          SizedBox(height: 14.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              'اقرأ الحديث كاملاً',
              style: TextStyles.actionLabel.copyWith(color: palette.goldBright),
            ),
          ),
        ],
      ),
    );
  }
}
