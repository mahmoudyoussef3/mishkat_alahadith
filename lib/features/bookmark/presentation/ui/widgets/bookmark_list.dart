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
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/ahadith/presentation/ui/widgets/chapter_hadith_tile.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/entities/user_bookmark.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/get_bookmarks/user_bookmarks_cubit.dart';
import 'package:mishkat_almasabih/features/chapters/domain/entities/book_chapter.dart';
import 'package:mishkat_almasabih/features/chapters/presentation/ui/helpers/open_chapter.dart';
import 'package:mishkat_almasabih/features/chapters/presentation/ui/models/book_chapters_args.dart';
import 'package:mishkat_almasabih/features/hadith_details/presentation/ui/screens/hadith_details_screen.dart';
import 'package:mishkat_almasabih/features/reading_preferences/presentation/ui/hadith_text.dart';

/// Saved hadiths (filtered by collection and text) or saved chapters, as a
/// sliver.
class BookmarkList extends StatelessWidget {
  /// Collection to show; null shows every collection.
  final String? selectedCollection;
  final String query;
  final bool showHadiths;

  const BookmarkList({
    super.key,
    required this.selectedCollection,
    required this.query,
    required this.showHadiths,
  });

  List<UserBookmark> _visibleHadiths(List<UserBookmark> bookmarks) {
    final normalizedQuery = normalizeArabic(query).toLowerCase();
    return [
      for (final bookmark in bookmarks)
        if (bookmark.type == 'hadith' &&
            (selectedCollection == null ||
                bookmark.collection == selectedCollection) &&
            (normalizedQuery.isEmpty ||
                normalizeArabic(
                  '${bookmark.hadithText ?? ''} ${bookmark.notes ?? ''}',
                ).toLowerCase().contains(normalizedQuery)))
          bookmark,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetBookmarksCubit, GetBookmarksState>(
      builder: (context, state) {
        switch (state) {
          case UserBookmarksSuccess(:final bookmarks):
            return showHadiths
                ? _hadiths(_visibleHadiths(bookmarks))
                : _chapters([
                  for (final bookmark in bookmarks)
                    if (bookmark.type == 'chapter') bookmark,
                ]);
          case GetBookmarksFailure(:final message):
            return SliverToBoxAdapter(
              child: StateMessage.error(
                message: message,
                onRetry:
                    () => context.read<GetBookmarksCubit>().getUserBookmarks(),
              ),
            );
          default:
            return SliverList.builder(
              itemCount: 4,
              itemBuilder: (_, _) => const ChapterHadithTileShimmer(),
            );
        }
      },
    );
  }

  Widget _hadiths(List<UserBookmark> hadiths) {
    if (hadiths.isEmpty) {
      return SliverToBoxAdapter(
        child:
            query.isNotEmpty
                ? const StateMessage(
                  icon: Icons.search_off_rounded,
                  title: 'لا توجد نتائج مطابقة',
                )
                : StateMessage.empty(
                  title:
                      selectedCollection != null
                          ? 'لا توجد أحاديث في هذه المجموعة'
                          : 'لم تحفظ أي حديث بعد',
                  subtitle:
                      selectedCollection == null
                          ? 'اضغط على أيقونة الحفظ في أي حديث ليظهر هنا'
                          : null,
                ),
      );
    }
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
      sliver: SliverList.separated(
        itemCount: hadiths.length,
        separatorBuilder: (_, _) => SizedBox(height: 12.h),
        itemBuilder: (context, index) => _SavedHadithTile(hadiths[index]),
      ),
    );
  }

  Widget _chapters(List<UserBookmark> chapters) {
    if (chapters.isEmpty) {
      return SliverToBoxAdapter(
        child: StateMessage.empty(
          title: 'لم تحفظ أي باب بعد',
          subtitle: 'احفظ الأبواب من صفحة الباب للرجوع إليها بسرعة',
        ),
      );
    }
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      sliver: SliverList.separated(
        itemCount: chapters.length,
        separatorBuilder: (_, _) => SizedBox(height: 8.h),
        itemBuilder: (context, index) => _SavedChapterTile(chapters[index]),
      ),
    );
  }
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
  const _SavedHadithTile(this.bookmark);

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
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (collection.isNotEmpty || savedWhen != null) ...[
                  Row(
                    children: [
                      if (collection.isNotEmpty) ...[
                        Flexible(
                          child: AppBadge(
                            label: collection,
                            icon: Icons.folder_rounded,
                            background: palette.primarySoft,
                            foreground: palette.purpleText,
                          ),
                        ),
                        SizedBox(width: 8.w),
                      ],
                      if (savedWhen != null)
                        Text(
                          savedWhen,
                          style: TextStyles.caption.copyWith(
                            color: palette.gray,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                ],
                HadithText(
                  HadithTextParts.split(text).matn,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.readingMedium.copyWith(
                    color: palette.primaryText,
                  ),
                ),
                if (source.isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Text(
                    source,
                    style: TextStyles.caption.copyWith(color: palette.gray),
                  ),
                ],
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
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AppIconButton(
                          tooltip: 'إزالة من المحفوظات',
                          variant: AppIconButtonVariant.ghost,
                          onPressed: () => _confirmRemove(context, bookmark),
                          child: Icon(
                            Icons.bookmark_rounded,
                            color: palette.purpleText,
                          ),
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
                                  value: () => _open(context),
                                  child: const Text('فتح الحديث'),
                                ),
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
  const _SavedChapterTile(this.bookmark);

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
