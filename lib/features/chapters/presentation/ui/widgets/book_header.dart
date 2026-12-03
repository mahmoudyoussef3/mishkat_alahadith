import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/chapters/presentation/ui/models/book_chapters_args.dart';

/// Cover, title, author and size of the book being browsed.
class BookHeader extends StatelessWidget {
  const BookHeader({super.key, required this.book});

  final BookChaptersArgs book;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final writer = book.writerName;
    final chapters = book.chaptersCount;
    final hadiths = book.hadithsCount;
    final meta = [
      if (hadiths != null && hadiths > 0)
        arabicCount(hadiths, ArabicNoun.hadith),
      if (chapters != null && chapters > 1)
        arabicCount(chapters, ArabicNoun.chapter),
    ].join(' · ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _Cover(imagePath: book.coverImage, title: book.bookName),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  book.bookName,
                  style: TextStyles.screenTitle.copyWith(
                    fontSize: 22.sp,
                    height: 1.36,
                    color: palette.primaryText,
                  ),
                ),
              ),
              if (writer != null && writer.isNotEmpty) ...[
                SizedBox(height: 4.h),
                Text(
                  writer,
                  style: TextStyles.bodyMedium.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ],
              if (meta.isNotEmpty) ...[
                SizedBox(height: 4.h),
                Text(
                  meta,
                  style: TextStyles.caption.copyWith(color: palette.gray),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The book's cover image or, without one, a typographic cover.
class _Cover extends StatelessWidget {
  const _Cover({required this.imagePath, required this.title});

  final String? imagePath;
  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final imagePath = this.imagePath;
    return Container(
      width: 84.w,
      height: 112.w,
      padding: imagePath == null ? EdgeInsets.all(10.r) : null,
      alignment: AlignmentDirectional.bottomStart,
      decoration: BoxDecoration(
        color: palette.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        border: Border.all(color: palette.border),
        image:
            imagePath == null
                ? null
                : DecorationImage(
                  image: AssetImage(imagePath),
                  fit: BoxFit.cover,
                ),
      ),
      child:
          imagePath == null
              ? Text(
                title,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.arabicTitle.copyWith(
                  fontSize: 15.sp,
                  color: palette.darkPurpleText,
                ),
              )
              : null,
    );
  }
}
