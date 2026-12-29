import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/delete_bookmark/delete_cubit_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/get_bookmarks/user_bookmarks_cubit.dart';
import 'package:mishkat_almasabih/core/theming/bookmark_decorations.dart';
import 'package:mishkat_almasabih/core/theming/bookmark_styles.dart';

class BookmarkHadithCard extends StatelessWidget {
  const BookmarkHadithCard({
    super.key,
    required this.hadithNumber,
    required this.hadithText,
    required this.bookName,
    required this.chapterName,
    this.collection,
    this.notes,
  });

  final int hadithNumber;
  final String hadithText;
  final String bookName;
  final String? chapterName;
  final String? collection;
  final String? notes;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final chapterName = this.chapterName;
    final notes = this.notes;

    return BlocProvider(
      create: (context) => getIt<DeleteCubitCubit>(),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 6.h, horizontal: 16.w),
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 8.h),
        decoration: BookmarkDecorations.hadithCard(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'حديث رقم $hadithNumber',
              style: TextStyles.chipLabel.copyWith(color: palette.gray),
            ),
            SizedBox(height: 12.h),
            Text(
              hadithText,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.readingMedium.copyWith(
                color: palette.primaryText,
              ),
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                _SourceChip(bookName),
                if (chapterName != null && chapterName.isNotEmpty)
                  _SourceChip(chapterName),
              ],
            ),
            if (notes != null && notes.isNotEmpty) ...[
              SizedBox(height: 12.h),
              Text("ملاحظة: $notes", style: BookmarkTextStyles.notesText),
            ],
            SizedBox(height: 12.h),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: palette.border)),
              ),
              child: Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: BlocConsumer<DeleteCubitCubit, DeleteCubitState>(
                    listener: (context, state) {
                      if (state is DeleteSuccess) {
                        showInfoSnackbar(context, 'تم حذف الحديث من المحفوظات');
                        context.read<GetBookmarksCubit>().getUserBookmarks();
                      } else if (state is DeleteFaliure) {
                        showErrorSnackbar(context, 'حدث خطأ. حاول مرة اخري');
                      }
                    },
                    builder: (context, state) {
                      final deleting = state is DeleteLoading;
                      return TextButton.icon(
                        onPressed:
                            deleting
                                ? null
                                : () => context.read<DeleteCubitCubit>().delete(
                                  hadithNumber,
                                ),
                        style: TextButton.styleFrom(
                          foregroundColor: palette.error,
                        ),
                        icon:
                            deleting
                                ? SizedBox.square(
                                  dimension: 18.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                                : Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20.r,
                                ),
                        label: Text(
                          'حذف الحديث',
                          style: BookmarkTextStyles.deleteAction,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the hadith is recorded, as a sunken chip that wraps rather than
/// truncating.
class _SourceChip extends StatelessWidget {
  const _SourceChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: AppSurfaces.sunken(palette),
      child: Text(
        text,
        style: TextStyles.caption.copyWith(color: palette.secondaryText),
      ),
    );
  }
}
