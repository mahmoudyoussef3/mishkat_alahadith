import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/quran_styles.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_search_results.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/helpers/quran_ui_helpers.dart';
import 'package:mushaf_text/mushaf_text.dart' show toArabicNumerals;

/// One matching ayah, with every occurrence of the query washed in gold.
class QuranSearchHitTile extends StatelessWidget {
  final QuranSearchHit hit;
  final VoidCallback onTap;

  const QuranSearchHitTile({super.key, required this.hit, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final ayah = hit.ayah;
    return Material(
      color: palette.cardBackground,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AppBadge(
                        label:
                            '${hit.surahName} · ${toArabicNumerals(ayah.number)}',
                        background: palette.goldSoft,
                        foreground: palette.goldInk,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'ص ${toArabicNumerals(ayah.page)}',
                    style: TextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: palette.gray,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text.rich(_highlighted(palette), textAlign: TextAlign.start),
            ],
          ),
        ),
      ),
    );
  }

  TextSpan _highlighted(AppPalette palette) {
    final mark = TextStyle(
      backgroundColor: palette.primaryGold.withValues(alpha: 0.28),
    );
    return styledRanges(
      text: hit.ayah.text,
      base: QuranTextStyles.mushafText(color: palette.primaryText, size: 20.sp),
      ranges: [
        for (final match in hit.matches)
          (start: match.start, end: match.end, style: mark),
      ],
    );
  }
}
