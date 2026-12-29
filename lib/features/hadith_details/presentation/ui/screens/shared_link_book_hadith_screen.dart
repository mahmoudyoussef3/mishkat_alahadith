import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/deep_links/hadith_link.dart';
import 'package:mishkat_almasabih/core/deep_links/ui/link_opening_view.dart';
import 'package:mishkat_almasabih/core/networking/api_constants.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/features/hadith_details/domain/entities/book_hadith.dart';
import 'package:mishkat_almasabih/features/hadith_details/presentation/logic/book_hadith_link/book_hadith_link_cubit.dart';

/// Loads the library book hadith [link] points to, then resets the stack to
/// Home → hadith.
class SharedLinkBookHadithScreen extends StatefulWidget {
  const SharedLinkBookHadithScreen({super.key, required this.link});

  final BookHadithLink link;

  @override
  State<SharedLinkBookHadithScreen> createState() =>
      _SharedLinkBookHadithScreenState();
}

class _SharedLinkBookHadithScreenState
    extends State<SharedLinkBookHadithScreen> {
  bool _navigated = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BookHadithLinkCubit, BookHadithLinkState>(
      listener: (context, state) {
        if (_navigated || state is! BookHadithLinkLoaded) return;
        _navigated = true;
        openLinkedHadith(
          context,
          Routes.hadithDetail,
          arguments: _detailArguments(state.hadith),
        );
      },
      builder:
          (context, state) => LinkOpeningView(
            error: switch (state) {
              BookHadithLinkError(:final message) => message,
              _ => null,
            },
            onRetry:
                () => context.read<BookHadithLinkCubit>().load(
                  bookSlug: widget.link.bookSlug,
                  chapterNumber: widget.link.chapterNumber,
                  hadithNumber: widget.link.hadithNumber,
                ),
          ),
    );
  }

  /// What [Routes.hadithDetail] reads, with the book named in Arabic.
  static Map<String, Object?> _detailArguments(BookHadith hadith) {
    final bookName = hadith.bookName;
    return {
      'hadithText': hadith.text,
      'chapterNumber': hadith.chapterNumber,
      'hadithNumber': hadith.hadithNumber,
      'bookSlug': hadith.bookSlug,
      'isLocal': hadith.isLocal,
      'bookName': bookNamesArabic[bookName] ?? bookName,
      'author': bookWriters[bookName],
      'authorDeath': hadith.authorDeath,
      'chapter': hadith.chapterName,
      'grade': hadith.grade,
    };
  }
}
