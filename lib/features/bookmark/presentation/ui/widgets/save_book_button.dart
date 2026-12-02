import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';

import '../../../domain/repos/saved_books_repo.dart';
import '../../logic/saved_library/book_save_cubit.dart';

class SaveBookButton extends StatelessWidget {
  const SaveBookButton({super.key, required this.book});

  final SavedBook book;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<BookSaveCubit>()..load(book),
      child: BlocBuilder<BookSaveCubit, BookSaveState>(
        builder: (context, state) {
          final saved = state == BookSaveState.saved;
          return AppIconButton(
            tooltip: switch (state) {
              BookSaveState.saved => 'إزالة الكتاب من المحفوظات',
              BookSaveState.unavailable => 'إعادة تحميل حالة الحفظ',
              BookSaveState.loading => 'جارٍ تحديث حالة الحفظ',
              BookSaveState.unsaved => 'حفظ الكتاب',
            },
            icon:
                saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            onPressed:
                state == BookSaveState.loading
                    ? null
                    : () async {
                      final success = await context
                          .read<BookSaveCubit>()
                          .toggle(book);
                      if (!success && context.mounted) {
                        showErrorSnackbar(context, 'تعذر تحديث حفظ الكتاب');
                      }
                    },
          );
        },
      ),
    );
  }
}
