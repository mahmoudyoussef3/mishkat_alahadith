import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua.dart';

/// A dua in a list: its place, the start of its Arabic text and its English
/// title, and how often it is said when more than once.
class DuaTile extends StatelessWidget {
  const DuaTile({
    super.key,
    required this.dua,
    required this.number,
    required this.onTap,
  });

  final Dua dua;

  /// Its place in the list, from 1.
  final int number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: UmmahCard(
        onTap: onTap,
        padding: EdgeInsets.all(14.r),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UmmahNumberBadge(number: number, size: 40.r),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    dua.arabic,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.readingMedium.copyWith(
                      fontSize: 16.sp,
                      height: 1.8,
                      color: palette.primaryText,
                    ),
                  ),
                  if (dua.title.isNotEmpty)
                    Text(
                      dua.title,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.caption.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                ],
              ),
            ),
            if (dua.isRepeated) ...[
              SizedBox(width: 8.w),
              UmmahChip(
                label: arabicCount(dua.repeat, ArabicNoun.time),
                icon: Icons.repeat_rounded,
                foreground: palette.goldInk,
                background: palette.goldSoft,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
