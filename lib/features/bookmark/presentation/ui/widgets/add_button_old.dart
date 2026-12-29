import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/entities/user_bookmark.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/add_bookmark/add_cubit_cubit.dart';
import 'package:mishkat_almasabih/core/theming/bookmark_styles.dart';

class AddButton extends StatelessWidget {
  final String bookName;
  final String bookSlug;
  final String chapter;
  final String hadithNumber;
  final String hadithText;
  final TextEditingController notesController;
  final String collection;

  const AddButton({
    super.key,
    required this.bookName,
    required this.bookSlug,
    required this.chapter,
    required this.hadithNumber,
    required this.hadithText,
    required this.notesController,
    required this.collection,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddCubitCubit, AddCubitState>(
      listener: (context, state) {
        if (state is AddSuccess) {
          showBookmarkSnackbar(
            context,
            state.addBookmarkResponse.message ??
                "تمت إضافة الحديث إلي المحفوظات.",
          );
          context.pop();
        } else if (state is AddFailure) {
          showErrorSnackbar(context, state.message);
          context.pop();
        }
      },
      builder: (context, state) {
        final saving = state is AddLoading;
        return FilledButton.icon(
          onPressed:
              saving
                  ? null
                  : () {
                    context.read<AddCubitCubit>().addBookmark(
                      UserBookmark(
                        notes: notesController.text,
                        collection: collection,
                        bookName: bookName,
                        chapterName: chapter,
                        hadithId: hadithNumber,
                        hadithText: hadithText,
                        type: 'hadith',
                        bookSlug: bookSlug,
                      ),
                    );
                  },
          icon:
              saving
                  ? SizedBox.square(
                    dimension: 20.r,
                    child: const CircularProgressIndicator(strokeWidth: 2.5),
                  )
                  : const Icon(Icons.bookmark_add_outlined),
          label: Text("حفظ", style: BookmarkTextStyles.primaryButtonLabel),
        );
      },
    );
  }
}
