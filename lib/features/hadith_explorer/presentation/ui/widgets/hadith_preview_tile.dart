import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';

import '../hadith_collection_labels.dart';
import '../hadith_share_text.dart';
import 'hadith_grade_chip.dart';
import 'hadith_number_badge.dart';

/// A hadith in a list: its number, the start of its Arabic text and of its
/// English translation, and its grade.
class HadithPreviewTile extends StatelessWidget {
  const HadithPreviewTile({
    super.key,
    required this.hadith,
    required this.onTap,
    this.showCollection = false,
  });

  final UmmahHadith hadith;
  final VoidCallback onTap;

  /// Names the collection, for lists that mix them (search results).
  final bool showCollection;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final arabic = hadith.arabic;
    final english = hadith.english;
    final grade = hadith.grade;
    final heading =
        showCollection
            ? HadithCollectionLabels.shortName(
              hadith.collection,
              fallback: hadith.collectionName,
            )
            : 'الحديث ${arabicHadithNumber(hadith.number)}';

    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: UmmahCard(
        onTap: onTap,
        padding: EdgeInsets.all(14.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                HadithNumberBadge(number: hadith.number, size: 38.r),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    heading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.caption.copyWith(
                      color: palette.secondaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (grade != null) HadithGradeChip(grade: grade),
              ],
            ),
            SizedBox(height: 10.h),
            if (arabic != null)
              Text(
                arabic,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.readingMedium.copyWith(
                  fontSize: 16.sp,
                  color: palette.primaryText,
                ),
              ),
            if (english != null) ...[
              if (arabic != null) SizedBox(height: 6.h),
              Text(
                english,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
                style: TextStyles.bodySmall.copyWith(
                  color: palette.secondaryText,
                ),
              ),
            ],
            if (arabic == null && english == null)
              Text(
                'لا يتوفر نص لهذا الحديث',
                style: TextStyles.caption.copyWith(color: palette.gray),
              ),
          ],
        ),
      ),
    );
  }
}
