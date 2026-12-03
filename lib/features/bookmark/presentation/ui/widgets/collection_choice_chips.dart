import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/theming/bookmark_decorations.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';

/// The reader's collections as single-choice pills.
class CollectionsChoiceChips extends StatelessWidget {
  final List<String> collections;
  final String selectedCollection;
  final void Function(String) onSelected;

  const CollectionsChoiceChips({
    super.key,
    required this.collections,
    required this.selectedCollection,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BookmarkDecorations.collectionsContainer(),
      child: Wrap(
        spacing: AppSpacing.s2,
        runSpacing: AppSpacing.s2,
        alignment: WrapAlignment.center,
        children: [
          for (final c in collections)
            FilterPill(
              label: c.isEmpty ? "بدون اسم" : c,
              selected: selectedCollection == c,
              onTap: () => onSelected(c),
            ),
        ],
      ),
    );
  }
}
