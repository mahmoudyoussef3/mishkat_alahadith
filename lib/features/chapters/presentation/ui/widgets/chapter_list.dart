import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/chapters/domain/entities/book_chapter.dart';
import 'package:shimmer/shimmer.dart';

/// "الكتب والأبواب" with how many chapters are listed.
class ChapterListHeader extends StatelessWidget {
  const ChapterListHeader({
    super.key,
    required this.shown,
    required this.total,
  });

  final int shown;
  final int total;

  @override
  Widget build(BuildContext context) {
    final count =
        shown == total
            ? toArabicDigits('$total')
            : toArabicDigits('$shown من $total');

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
      sliver: SliverToBoxAdapter(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'الكتب والأبواب',
                  style: TextStyles.sectionTitle.copyWith(fontSize: 16.sp),
                ),
              ),
            ),
            Text(
              count,
              style: TextStyles.caption.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chapters as rows of one card. The chapter last read sits on the
/// primary-soft ground.
class ChapterList extends StatelessWidget {
  const ChapterList({
    super.key,
    required this.chapters,
    required this.onTap,
    this.lastReadNumber,
  });

  final List<BookChapter> chapters;
  final ValueChanged<BookChapter> onTap;
  final int? lastReadNumber;

  @override
  Widget build(BuildContext context) {
    return _CardSliver(
      sliver: SliverList.builder(
        itemCount: chapters.length,
        itemBuilder: (context, index) {
          final chapter = chapters[index];
          return _ChapterRow(
            chapter: chapter,
            isFirst: index == 0,
            isLast: index == chapters.length - 1,
            isLastRead:
                lastReadNumber != null &&
                chapter.chapterNumber == lastReadNumber,
            onTap: () => onTap(chapter),
          );
        },
      ),
    );
  }
}

/// Placeholder rows while the chapters load, in the rows' shape.
class ChapterListShimmer extends StatelessWidget {
  const ChapterListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    Widget bone(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: palette.shimmerBase,
        borderRadius: BorderRadius.circular(7.r),
      ),
    );

    return _CardSliver(
      sliver: SliverList.builder(
        itemCount: 8,
        itemBuilder:
            (context, index) => Column(
              children: [
                if (index > 0) Divider(height: 1, color: palette.border),
                Shimmer.fromColors(
                  baseColor: palette.shimmerBase,
                  highlightColor: palette.shimmerHighlight,
                  child: Container(
                    constraints: BoxConstraints(minHeight: 64.h),
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Row(
                      children: [
                        bone(20.w, 14.h),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              bone(150.w, 14.h),
                              SizedBox(height: 8.h),
                              bone(70.w, 12.h),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      ),
    );
  }
}

/// Paints one bordered card behind a list sliver.
class _CardSliver extends StatelessWidget {
  const _CardSliver({required this.sliver});

  final Widget sliver;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
      sliver: DecoratedSliver(
        decoration: AppSurfaces.card(
          AppPaletteOverride.of(context),
          shadow: false,
        ),
        sliver: sliver,
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.chapter,
    required this.isFirst,
    required this.isLast,
    required this.isLastRead,
    required this.onTap,
  });

  final BookChapter chapter;
  final bool isFirst;
  final bool isLast;
  final bool isLastRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final radius = Radius.circular(AppRadius.lg.r);
    final borderRadius = BorderRadius.vertical(
      top: isFirst ? radius : Radius.zero,
      bottom: isLast ? radius : Radius.zero,
    );
    final count = chapter.hadithsCount;
    final number = chapter.chapterNumber;
    final title = chapter.chapterArabic ?? '';
    final accent = isLastRead ? palette.purpleText : palette.gray;

    return Column(
      children: [
        if (!isFirst) Divider(height: 1, color: palette.border),
        Material(
          color: isLastRead ? palette.primarySoft : Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius,
            child: Container(
              constraints: BoxConstraints(minHeight: 64.h),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: Row(
                children: [
                  SizedBox(
                    width: 32.w,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        number == null ? '' : toArabicDigits('$number'),
                        style: TextStyles.chipLabel.copyWith(
                          color: accent,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.titleMedium.copyWith(
                            color: palette.primaryText,
                          ),
                        ),
                        if (count != null && count > 0)
                          Text(
                            isLastRead
                                ? '${arabicCount(count, ArabicNoun.hadith)} · آخر ما قرأت'
                                : arabicCount(count, ArabicNoun.hadith),
                            style: TextStyles.caption.copyWith(color: accent),
                          ),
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
      ],
    );
  }
}
