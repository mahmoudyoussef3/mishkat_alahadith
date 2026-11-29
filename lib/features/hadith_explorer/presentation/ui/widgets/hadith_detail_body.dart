import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_text.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';

import '../../logic/hadith_detail/hadith_detail_cubit.dart';
import '../hadith_collection_labels.dart';
import 'hadith_grade_chip.dart';
import 'hadith_number_badge.dart';

/// The hadith shown, as a sliver: where it is from, its Arabic text and
/// its English translation.
class HadithDetailBody extends StatelessWidget {
  const HadithDetailBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HadithDetailCubit, HadithDetailState>(
      builder:
          (context, state) => switch (state) {
            HadithDetailLoading() => UmmahLoadingSliver(
              count: 3,
              itemHeight: 140.h,
            ),
            HadithDetailNotFound() => const UmmahEmptySliver(
              title: 'لا يوجد حديث بهذا الرقم',
              subtitle:
                  'بعض الأرقام لا ترد في هذا الكتاب، جرّب الحديث السابق أو التالي',
            ),
            HadithDetailFailure(:final message) => UmmahErrorSliver(
              message: message,
              onRetry: context.read<HadithDetailCubit>().retry,
            ),
            HadithDetailLoaded(:final hadith) => SliverPadding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
              sliver: SliverList.list(
                children: [
                  _ReferenceCard(hadith: hadith),
                  SizedBox(height: 12.h),
                  _TextCard(
                    label: 'النص العربي',
                    text: hadith.arabic,
                    missing: 'النص العربي غير متوفر لهذا الحديث',
                    english: false,
                  ),
                  SizedBox(height: 12.h),
                  _TextCard(
                    label: 'الترجمة الإنجليزية',
                    text: hadith.english,
                    missing: 'الترجمة الإنجليزية غير متوفرة لهذا الحديث',
                    english: true,
                  ),
                ],
              ),
            ),
          },
    );
  }
}

class _ReferenceCard extends StatelessWidget {
  const _ReferenceCard({required this.hadith});

  final UmmahHadith hadith;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final grade = hadith.grade;
    return UmmahCard(
      child: Row(
        children: [
          HadithNumberBadge(number: hadith.number),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  HadithCollectionLabels.shortName(
                    hadith.collection,
                    fallback: hadith.collectionName,
                  ),
                  style: TextStyles.titleMedium.copyWith(
                    color: palette.primaryText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  hadith.collectionName,
                  textDirection: TextDirection.ltr,
                  style: TextStyles.caption.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          if (grade != null) HadithGradeChip(grade: grade),
        ],
      ),
    );
  }
}

class _TextCard extends StatelessWidget {
  const _TextCard({
    required this.label,
    required this.text,
    required this.missing,
    required this.english,
  });

  final String label;
  final String? text;

  /// Shown when the source has no [text].
  final String missing;

  /// Whether [text] is the English translation, drawn left to right.
  final bool english;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final text = this.text;
    return UmmahCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: TextStyles.caption.copyWith(
              color: palette.purpleText,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8.h),
          if (text == null)
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18.r,
                  color: palette.gray,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    missing,
                    style: TextStyles.bodyMedium.copyWith(color: palette.gray),
                  ),
                ),
              ],
            )
          else if (english)
            SelectableText(
              text,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              style: TextStyles.bodyLarge.copyWith(color: palette.primaryText),
            )
          else
            SelectableText(
              HadithTextParts.typeset(text),
              style: TextStyles.readingLarge.copyWith(
                color: palette.primaryText,
              ),
            ),
        ],
      ),
    );
  }
}
