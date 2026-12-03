import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_surah.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/helpers/quran_ui_helpers.dart';
import 'package:mushaf_text/mushaf_text.dart' show toArabicNumerals;

import 'quran_index_row.dart';

class SurahTile extends StatelessWidget {
  final QuranSurah surah;
  final bool isCurrent;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;

  /// Recites the surah; no listen button without it.
  final VoidCallback? onListen;

  const SurahTile({
    super.key,
    required this.surah,
    required this.onTap,
    required this.isFirst,
    required this.isLast,
    this.isCurrent = false,
    this.onListen,
  });

  @override
  Widget build(BuildContext context) {
    return QuranIndexRow(
      isFirst: isFirst,
      isLast: isLast,
      onTap: onTap,
      leading: QuranIndexWell(
        label: toArabicNumerals(surah.number),
        highlighted: isCurrent,
      ),
      title: surah.nameArabic,
      titleStyle: TextStyles.arabicTitle.copyWith(
        fontSize: 18.sp,
        height: 1.4,
        color: AppPaletteOverride.of(context).primaryText,
      ),
      subtitle: [
        ltrIsolate(surah.nameEnglish),
        arabicCount(surah.ayahCount, ArabicNoun.ayah),
        if (isCurrent) 'تقرأ الآن',
      ].join(' · '),
      trailing: QuranRowTrailing(
        pageLabel: 'ص ${toArabicNumerals(surah.startPage)}',
        onListen: onListen,
        listenLabel: 'الاستماع إلى سورة ${surah.nameArabic}',
      ),
    );
  }
}
