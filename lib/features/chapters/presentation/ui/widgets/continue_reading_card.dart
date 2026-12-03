import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/chapters/domain/entities/book_chapter.dart';
import 'package:mishkat_almasabih/features/chapters/domain/entities/last_read_chapter.dart';

/// Reopens the chapter the reader was last in, showing how far through
/// the book it is.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({
    super.key,
    required this.lastRead,
    required this.chapters,
    required this.onTap,
  });

  final LastReadChapter lastRead;
  final List<BookChapter> chapters;
  final ValueChanged<BookChapter> onTap;

  @override
  Widget build(BuildContext context) {
    final index = chapters.indexWhere(
      (chapter) => chapter.chapterNumber == lastRead.chapterNumber,
    );
    final chapter =
        index >= 0
            ? chapters[index]
            : BookChapter(
              chapterNumber: lastRead.chapterNumber,
              chapterArabic: lastRead.title,
            );
    final position = index + 1;
    final total = chapters.length;
    final palette = AppPaletteOverride.of(context);
    final borderRadius = BorderRadius.circular(AppRadius.lg.r);

    return Semantics(
      button: true,
      label: 'تابع القراءة: ${lastRead.title}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: AppSurfaces.card(palette),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => onTap(chapter),
            borderRadius: borderRadius,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  Container(
                    width: 40.r,
                    height: 40.r,
                    decoration: BoxDecoration(
                      color: palette.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadius.md.r),
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: AppSizes.icon.r,
                      color: palette.purpleText,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'تابع القراءة · ${lastRead.title}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyles.titleSmall.copyWith(
                                  color: palette.primaryText,
                                ),
                              ),
                            ),
                            if (index >= 0) ...[
                              SizedBox(width: 8.w),
                              Text(
                                toArabicDigits('$position / $total'),
                                style: TextStyles.caption.copyWith(
                                  color: palette.gray,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (index >= 0) ...[
                          SizedBox(height: 8.h),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(2.r),
                            child: LinearProgressIndicator(
                              value: position / total,
                              minHeight: 4.h,
                              color: palette.primaryPurple,
                              backgroundColor: palette.lightGray,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20.r,
                    color: palette.gray,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
