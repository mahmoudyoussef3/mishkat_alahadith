import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/section_header.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/ui/models/azkar_reader_args.dart';
import 'package:mishkat_almasabih/features/chapters/presentation/ui/models/book_chapters_args.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_bookmark.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/models/mushaf_reader_args.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/widgets/index/quran_bookmark_tile.dart';

import '../../logic/saved_library/saved_library_cubit.dart';

enum SavedCategory {
  all('الكل', Icons.grid_view_rounded),
  hadith('الأحاديث', Icons.format_quote_rounded),
  books('الكتب', Icons.menu_book_rounded),
  chapters('الأبواب', Icons.folder_outlined),
  quran('المصحف', Icons.auto_stories_outlined),
  ayahs('الآيات', Icons.bookmark_outline_rounded),
  surahs('السور', Icons.star_border_rounded),
  azkar('الأذكار', Icons.favorite_border_rounded);

  const SavedCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

List<Widget> savedLibrarySections(
  BuildContext context,
  SavedLibrary data,
  SavedCategory selected, {
  required bool searching,
  required VoidCallback onClear,
  required ValueChanged<SavedCategory> onSelect,
}) {
  final cubit = context.read<SavedLibraryCubit>();
  final showAll = selected == SavedCategory.all;
  Widget section<T>(
    SavedCategory category,
    ApiResult<List<T>> result, {
    required String emptyHint,
    required Widget Function(BuildContext, T, int, int) tile,
  }) => _section(
    category,
    result,
    showAll: showAll,
    searching: searching,
    retry: cubit.load,
    onClear: onClear,
    onSelect: () => onSelect(category),
    emptyHint: emptyHint,
    tile: tile,
  );

  return [
    if (showAll || selected == SavedCategory.books)
      section(
        SavedCategory.books,
        data.books,
        emptyHint: 'احفظ كتابًا من صفحة أبوابه.',
        tile:
            (context, book, _, _) => _SavedTile(
              title: book.title,
              icon: SavedCategory.books.icon,
              onOpen:
                  () => Navigator.pushNamed(
                    context,
                    Routes.bookChaptersScreen,
                    arguments: BookChaptersArgs(
                      bookSlug: book.slug,
                      bookName: book.title,
                    ),
                  ),
              onRemove: () => _remove(context, cubit.removeBook(book)),
            ),
      ),
    for (final (category, isPage) in [
      (SavedCategory.quran, true),
      (SavedCategory.ayahs, false),
    ])
      if (selected == category ||
          (showAll && (isPage || data.quran is ApiSuccess)))
        section<QuranBookmark>(
          category,
          data.quran.when(
            success:
                (bookmarks) => ApiResult.success(
                  bookmarks
                      .where((bookmark) => bookmark.isPageBookmark == isPage)
                      .toList(),
                ),
            failure: ApiResult.failure,
          ),
          emptyHint:
              isPage
                  ? 'احفظ صفحة من شريط القراءة في المصحف.'
                  : 'اضغط على آية في المصحف لحفظها.',
          tile:
              (context, bookmark, index, count) => QuranBookmarkTile(
                bookmark: bookmark,
                isFirst: index == 0,
                isLast: index == count - 1,
                onTap:
                    () => Navigator.pushNamed(
                      context,
                      Routes.mushafReader,
                      arguments: MushafReaderArgs(
                        initialPage: bookmark.page,
                        surahNumber: bookmark.surahNumber,
                        highlightAyahId: bookmark.ayahId,
                      ),
                    ),
                onDelete: () => _remove(context, cubit.removeQuran(bookmark)),
              ),
        ),
    if (showAll || selected == SavedCategory.surahs)
      section(
        SavedCategory.surahs,
        data.surahs,
        emptyHint: 'أضف سورة إلى المفضلة من قسم القرآن.',
        tile:
            (context, surah, _, _) => _SavedTile(
              title: surah.nameArabic,
              icon: SavedCategory.surahs.icon,
              onOpen:
                  () => Navigator.pushNamed(
                    context,
                    Routes.mushafReader,
                    arguments: MushafReaderArgs(
                      initialPage: surah.startPage,
                      surahNumber: surah.number,
                    ),
                  ),
            ),
      ),
    if (showAll || selected == SavedCategory.azkar)
      section(
        SavedCategory.azkar,
        data.azkar,
        emptyHint: 'أضف بابًا إلى المفضلة من قارئ الأذكار.',
        tile:
            (context, category, _, _) => _SavedTile(
              title: category.title,
              icon: SavedCategory.azkar.icon,
              onOpen:
                  () => Navigator.pushNamed(
                    context,
                    Routes.azkarReader,
                    arguments: AzkarReaderArgs(categoryId: category.id),
                  ),
            ),
      ),
  ];
}

Future<void> _remove(BuildContext context, Future<bool> removal) async {
  if (!await removal && context.mounted) {
    showErrorSnackbar(context, 'تعذرت الإزالة من المحفوظات');
  }
}

Widget _section<T>(
  SavedCategory category,
  ApiResult<List<T>> result, {
  required bool showAll,
  required VoidCallback retry,
  required String emptyHint,
  required Widget Function(BuildContext, T, int, int) tile,
  required bool searching,
  required VoidCallback onClear,
  required VoidCallback onSelect,
}) {
  return switch (result) {
    ApiFailure(:final failure) => SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: SectionHeader(title: category.label)),
        SliverToBoxAdapter(
          child: StateMessage.error(message: failure.message, onRetry: retry),
        ),
      ],
    ),
    ApiSuccess(data: final items) when items.isEmpty => SliverToBoxAdapter(
      child:
          showAll
              ? null
              : searching
              ? StateMessage(
                icon: Icons.search_off_rounded,
                title: 'لا توجد نتائج مطابقة',
                actionLabel: 'مسح البحث',
                onAction: onClear,
              )
              : StateMessage.empty(
                title: 'لا توجد محفوظات هنا بعد',
                subtitle: emptyHint,
              ),
    ),
    ApiSuccess(data: final items) => SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: SectionHeader(
            title: '${category.label} · ${toArabicDigits('${items.length}')}',
            actionLabel: showAll && items.length > 2 ? 'عرض الكل' : null,
            onAction: onSelect,
          ),
        ),
        SliverPadding(
          padding: EdgeInsetsDirectional.fromSTEB(16.w, 4.h, 16.w, 8.h),
          sliver: SliverList.separated(
            itemCount: showAll ? math.min(2, items.length) : items.length,
            itemBuilder:
                (context, index) => tile(
                  context,
                  items[index],
                  index,
                  showAll ? math.min(2, items.length) : items.length,
                ),
            separatorBuilder: (_, _) => SizedBox(height: 8.h),
          ),
        ),
      ],
    ),
  };
}

class _SavedTile extends StatelessWidget {
  const _SavedTile({
    required this.title,
    required this.icon,
    required this.onOpen,
    this.onRemove,
  });

  final String title;
  final IconData icon;
  final VoidCallback onOpen;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return DecoratedBox(
      decoration: AppSurfaces.card(palette),
      child: Material(
        type: MaterialType.transparency,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
        ),
        child: ListTile(
          contentPadding: EdgeInsetsDirectional.fromSTEB(16.w, 4.h, 8.w, 4.h),
          leading: Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.md.r),
            ),
            child: Icon(icon, size: AppSizes.icon.r, color: palette.purpleText),
          ),
          title: Text(
            title,
            style: TextStyles.titleMedium.copyWith(color: palette.primaryText),
          ),
          onTap: onOpen,
          trailing:
              onRemove == null
                  ? Icon(Icons.chevron_left_rounded, color: palette.gray)
                  : AppIconButton(
                    tooltip: 'إزالة من المحفوظات',
                    variant: AppIconButtonVariant.ghost,
                    onPressed: onRemove,
                    child: Icon(
                      Icons.bookmark_rounded,
                      color: palette.purpleText,
                    ),
                  ),
        ),
      ),
    );
  }
}
