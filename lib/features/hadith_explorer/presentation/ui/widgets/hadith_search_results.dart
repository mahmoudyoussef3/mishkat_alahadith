import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_search_result.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';

import '../../logic/hadith_search/hadith_search_cubit.dart';
import '../hadith_collection_labels.dart';
import 'hadith_preview_tile.dart';

const _result = ArabicNoun(
  singular: 'نتيجة',
  dual: 'نتيجتان',
  plural: 'نتائج',
  accusative: 'نتيجة',
);

/// The search's state as a sliver: a prompt, the results, or why there
/// are none.
class HadithSearchResults extends StatelessWidget {
  const HadithSearchResults({super.key, required this.onOpen});

  final ValueChanged<UmmahHadith> onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HadithSearchCubit, HadithSearchState>(
      builder:
          (context, state) => switch (state) {
            HadithSearchIdle() => const UmmahEmptySliver(
              title: 'ابحث في نصوص الأحاديث',
              subtitle:
                  'اكتب كلمة أو أكثر بالإنجليزية لتظهر الأحاديث التي ترد فيها',
              icon: Icons.translate_rounded,
            ),
            HadithSearchLoading() => UmmahLoadingSliver(itemHeight: 140.h),
            HadithSearchEmpty(:final query, :final collection) =>
              UmmahEmptySliver(
                title: 'لا توجد نتائج',
                subtitle:
                    'لم نجد «$query» في '
                    '${collection == null ? 'الكتب العشرة' : HadithCollectionLabels.shortName(collection)}'
                    '، جرّب كلمة أخرى',
              ),
            HadithSearchFailure(:final message) => UmmahErrorSliver(
              message: message,
              onRetry: context.read<HadithSearchCubit>().retry,
            ),
            HadithSearchLoaded(:final result) => SliverPadding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
              sliver: SliverList.builder(
                itemCount: result.hadiths.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) return _ResultsCount(result: result);
                  final hadith = result.hadiths[index - 1];
                  return HadithPreviewTile(
                    hadith: hadith,
                    showCollection: true,
                    onTap: () => onOpen(hadith),
                  );
                },
              ),
            ),
          },
    );
  }
}

class _ResultsCount extends StatelessWidget {
  const _ResultsCount({required this.result});

  final HadithSearchResult result;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final capped = result.totalFound >= HadithSearchCubit.resultLimit;
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              result.totalFound == 1
                  ? 'نتيجة واحدة'
                  : arabicCount(result.totalFound, _result),
              style: TextStyles.titleSmall.copyWith(
                color: palette.primaryText,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (capped)
            Text(
              'تظهر أول ${toArabicDigits('${HadithSearchCubit.resultLimit}')} '
              'نتيجة، حدّد كلماتك أكثر لنتائج أدق',
              style: TextStyles.caption.copyWith(color: palette.secondaryText),
            ),
        ],
      ),
    );
  }
}
