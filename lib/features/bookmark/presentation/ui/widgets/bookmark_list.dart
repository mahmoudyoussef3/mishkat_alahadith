import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/helpers/functions.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_text.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/entities/user_bookmark.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/get_bookmarks/user_bookmarks_cubit.dart';
import 'package:mishkat_almasabih/features/chapters/domain/entities/book_chapter.dart';
import 'package:mishkat_almasabih/features/chapters/presentation/ui/helpers/open_chapter.dart';
import 'package:mishkat_almasabih/features/chapters/presentation/ui/models/book_chapters_args.dart';
import 'package:mishkat_almasabih/features/hadith_details/presentation/ui/screens/hadith_details_screen.dart';
import 'package:mishkat_almasabih/features/reading_preferences/presentation/ui/hadith_text.dart';

/// Displays the saved items selected by the screen.
class BookmarkList extends StatelessWidget {
  const BookmarkList({
    super.key,
    required this.bookmarks,
    required this.showHadiths,
  });

  final List<UserBookmark> bookmarks;
  final bool showHadiths;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsetsDirectional.fromSTEB(16.w, 4.h, 16.w, 12.h),
    sliver: SliverList.separated(
      itemCount: bookmarks.length,
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (context, index) {
        final bookmark = bookmarks[index];
        final key = bookmark.id == null ? null : ValueKey(bookmark.id);
        return showHadiths
            ? _SavedHadithTile(bookmark, key: key)
            : _SavedChapterTile(bookmark, key: key);
      },
    ),
  );
}

/// Asks before removing [bookmark], then removes it.
Future<void> _confirmRemove(BuildContext context, UserBookmark bookmark) async {
  final id = bookmark.id;
  if (id == null) return;
  final cubit = context.read<GetBookmarksCubit>();
  final remove = await showDialog<bool>(
    context: context,
    builder:
        (dialogContext) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('إزالة من المحفوظات؟'),
            content: const Text('يمكنك حفظه مرة أخرى في أي وقت.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: ColorsManager.error,
                  foregroundColor: ColorsManager.white,
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('إزالة'),
              ),
            ],
          ),
        ),
  );
  if (remove ?? false) await cubit.deleteBookmark(id);
}

class _SavedHadithTile extends StatelessWidget {
  const _SavedHadithTile(this.bookmark, {super.key});

  final UserBookmark bookmark;

  String get _source => [
    bookmark.bookName,
    if (bookmark.hadithNumber case final number? when number.trim().isNotEmpty)
      toArabicDigits('حديث $number'),
  ].where((part) => part != null && part.trim().isNotEmpty).join(' · ');

  String? get _savedWhen {
    final saved = DateTime.tryParse(bookmark.createdAt ?? '');
    if (saved == null) return null;
    return formatArabicRelativeDay(saved.toLocal(), now: DateTime.now());
  }

  void _open(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => HadithDetailScreen(
              isLocal: false,
              showNavigation: false,
              chapterNumber: bookmark.chapterNumber.toString(),
              bookName: bookmark.bookName,
              isBookMark: true,
              hadithText: bookmark.hadithText,
              chapter: bookmark.chapterName,
              hadithNumber: bookmark.hadithNumber ?? bookmark.hadithId ?? '',
              bookSlug: bookmark.bookSlug,
              narrator: '',
              grade: '',
              author: '',
              authorDeath: '',
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final source = _source;
    final notes = bookmark.notes?.trim() ?? '';
    final collection = bookmark.collection?.trim() ?? '';
    final savedWhen = _savedWhen;
    final text = bookmark.hadithText ?? '';

    return DecoratedBox(
      decoration: AppSurfaces.card(palette),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _open(context),
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(16.w, 14.h, 16.w, 4.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (source.isNotEmpty || savedWhen != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          source,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.titleSmall.copyWith(
                            color: palette.purpleText,
                          ),
                        ),
                      ),
                      if (savedWhen != null) ...[
                        SizedBox(width: 8.w),
                        Text(
                          savedWhen,
                          style: TextStyles.caption.copyWith(
                            color: palette.gray,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 10.h),
                ],
                HadithText(
                  HadithTextParts.split(text).matn,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.readingMedium.copyWith(
                    color: palette.primaryText,
                  ),
                ),
                if (notes.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  _Notes(notes),
                ],
                SizedBox(height: 12.h),
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: palette.border)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child:
                                collection.isEmpty
                                    ? null
                                    : AppBadge(
                                      label: collection,
                                      icon: Icons.folder_outlined,
                                      background: palette.primarySoft,
                                      foreground: palette.purpleText,
                                    ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _open(context),
                          child: const Text('قراءة الحديث'),
                        ),
                        PopupMenuButton<VoidCallback>(
                          tooltip: 'المزيد',
                          icon: Icon(
                            Icons.more_vert_rounded,
                            size: AppSizes.icon.r,
                            color: palette.secondaryText,
                          ),
                          onSelected: (action) => action(),
                          itemBuilder:
                              (menuContext) => [
                                PopupMenuItem(
                                  value:
                                      () => copyHadithText(
                                        context,
                                        HadithTextParts.typeset(text),
                                      ),
                                  child: const Text('نسخ النص'),
                                ),
                                PopupMenuItem(
                                  value:
                                      () => shareHadithText(
                                        context,
                                        text: HadithTextParts.typeset(text),
                                        source: source,
                                      ),
                                  child: const Text('مشاركة'),
                                ),
                                PopupMenuItem(
                                  value:
                                      () => _confirmRemove(context, bookmark),
                                  child: Text(
                                    'إزالة من المحفوظات',
                                    style: TextStyle(color: palette.error),
                                  ),
                                ),
                              ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedChapterTile extends StatelessWidget {
  const _SavedChapterTile(this.bookmark, {super.key});

  final UserBookmark bookmark;

  void _open(BuildContext context) => openChapter(
    context,
    book: BookChaptersArgs(
      bookSlug: bookmark.bookSlug ?? '',
      bookName: bookmark.bookName ?? '',
    ),
    chapter: BookChapter(
      chapterNumber: bookmark.chapterNumber,
      chapterArabic: bookmark.chapterName,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final number = bookmark.chapterNumber;
    return DecoratedBox(
      decoration: AppSurfaces.card(palette),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _open(context),
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 4.w, 12.h),
            child: Row(
              children: [
                Container(
                  width: 40.r,
                  height: 40.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.md.r),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      number == null ? '' : toArabicDigits('$number'),
                      style: TextStyles.chipLabel.copyWith(
                        color: palette.purpleText,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bookmark.chapterName ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.titleMedium.copyWith(
                          color: palette.primaryText,
                        ),
                      ),
                      if ((bookmark.bookName ?? '').isNotEmpty)
                        Text(
                          bookmark.bookName!,
                          style: TextStyles.caption.copyWith(
                            color: palette.gray,
                          ),
                        ),
                    ],
                  ),
                ),
                AppIconButton(
                  tooltip: 'إزالة من المحفوظات',
                  variant: AppIconButtonVariant.ghost,
                  onPressed: () => _confirmRemove(context, bookmark),
                  child: Icon(
                    Icons.bookmark_rounded,
                    color: palette.purpleText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Notes extends StatelessWidget {
  const _Notes(this.notes);

  final String notes;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: AppSurfaces.sunken(palette),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.edit_note_rounded,
            size: 18.r,
            color: palette.secondaryText,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              notes,
              style: TextStyles.bodyMedium.copyWith(
                fontSize: 13.sp,
                color: palette.secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
