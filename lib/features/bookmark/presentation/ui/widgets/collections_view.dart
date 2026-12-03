import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/collections/get_collections_bookmark_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/ui/widgets/add_button_old.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/ui/widgets/collection_choice_chips.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/ui/widgets/dialog_header.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/ui/widgets/input_label.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/ui/widgets/styled_text_field.dart';
import 'package:mishkat_almasabih/core/theming/bookmark_styles.dart';

class CollectionsView extends StatelessWidget {
  final String bookName;
  final String bookSlug;
  final String chapter;
  final String hadithNumber;
  final String hadithText;

  final TextEditingController notesController;
  final void Function(String) onCollectionSelected;
  final String selectedCollection;
  final VoidCallback onCreateNewPressed;

  const CollectionsView({
    super.key,
    required this.bookName,
    required this.bookSlug,
    required this.chapter,
    required this.hadithNumber,
    required this.hadithText,
    required this.notesController,
    required this.onCollectionSelected,
    required this.selectedCollection,
    required this.onCreateNewPressed,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      GetCollectionsBookmarkCubit,
      GetCollectionsBookmarkState
    >(
      builder: (context, state) {
        if (state is GetCollectionsBookmarkLoading) {
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.s6),
            child: Center(
              child: SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          );
        } else if (state is GetCollectionsBookmarkError) {
          return StateMessage.error(
            message: state.errMessage,
            onRetry:
                () =>
                    context
                        .read<GetCollectionsBookmarkCubit>()
                        .getBookMarkCollections(),
          );
        } else if (state is GetCollectionsBookmarkSuccess) {
          final collections = state.collections;
          final uniqueCollections =
              collections
                  .where(
                    (c) => c.collection != null && c.collection!.isNotEmpty,
                  )
                  .map((c) => c.collection!)
                  .toSet()
                  .toList();

          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DialogHeader(title: "إضافة للمفضلة"),
                const SizedBox(height: 8),
                Text(
                  "اختر مجموعة من الإشارات المرجعية",
                  textAlign: TextAlign.center,
                  style: BookmarkTextStyles.sectionDescription,
                ),
                const SizedBox(height: 16),
                CollectionsChoiceChips(
                  collections: uniqueCollections,
                  selectedCollection: selectedCollection,
                  onSelected: onCollectionSelected,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onCreateNewPressed,
                  icon: const Icon(Icons.add_circle_outline),
                  label: Text(
                    "إنشاء مجموعة جديدة",
                    style: BookmarkTextStyles.createNewLabel,
                  ),
                ),
                const SizedBox(height: 20),
                InputLabel("ملاحظات (اختياري)"),
                const SizedBox(height: 6),
                StyledTextField(
                  controller: notesController,
                  hint: "أدخل ملاحظاتك هنا",
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                AddButton(
                  bookName: bookName,
                  bookSlug: bookSlug,
                  chapter: chapter,
                  hadithNumber: hadithNumber,
                  hadithText: hadithText,
                  notesController: notesController,
                  collection: selectedCollection,
                ),
              ],
            ),
          );
        }
        return const SizedBox();
      },
    );
  }
}
