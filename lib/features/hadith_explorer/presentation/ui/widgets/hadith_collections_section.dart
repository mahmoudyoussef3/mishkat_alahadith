import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_collection.dart';

import '../../logic/hadith_collections/hadith_collections_cubit.dart';
import '../hadith_collection_labels.dart';

/// The collections as a grid of gradient tiles.
class HadithCollectionsSection extends StatelessWidget {
  const HadithCollectionsSection({super.key, required this.onOpen});

  final ValueChanged<HadithCollection> onOpen;

  @override
  Widget build(BuildContext context) {
    return UmmahSection(
      title: 'كتب الحديث',
      child: BlocBuilder<HadithCollectionsCubit, HadithCollectionsState>(
        builder:
            (context, state) => switch (state) {
              HadithCollectionsLoading() => UmmahLoadingList(
                count: 3,
                itemHeight: 132.h,
              ),
              HadithCollectionsFailure(:final message) => StateMessage.error(
                message: message,
                onRetry: context.read<HadithCollectionsCubit>().load,
              ),
              HadithCollectionsLoaded(:final overview)
                  when overview.collections.isEmpty =>
                const StateMessage(
                  icon: Icons.menu_book_outlined,
                  title: 'لا توجد كتب حالياً',
                ),
              HadithCollectionsLoaded(:final overview) => _CollectionsGrid(
                collections: overview.collections,
                onOpen: onOpen,
              ),
            },
      ),
    );
  }
}

class _CollectionsGrid extends StatelessWidget {
  const _CollectionsGrid({required this.collections, required this.onOpen});

  final List<HadithCollection> collections;
  final ValueChanged<HadithCollection> onOpen;

  static const List<UmmahTint> _tints = [
    UmmahTint.purple,
    UmmahTint.emerald,
    UmmahTint.gold,
    UmmahTint.ocean,
    UmmahTint.dusk,
    UmmahTint.night,
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: collections.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12.h,
        crossAxisSpacing: 12.w,
        mainAxisExtent: 140.h,
      ),
      itemBuilder: (context, index) {
        final collection = collections[index];
        return _CollectionTile(
          collection: collection,
          tint: _tints[index % _tints.length],
          onTap: () => onOpen(collection),
        );
      },
    );
  }
}

/// A collection's gradient tile, its grading in a chip in the top corner.
///
/// The chip is laid over the tile rather than passed as its `badge`, so a
/// long grading is cut short instead of overflowing a narrow tile.
class _CollectionTile extends StatelessWidget {
  const _CollectionTile({
    required this.collection,
    required this.tint,
    required this.onTap,
  });

  final HadithCollection collection;
  final UmmahTint tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final reliability = HadithCollectionLabels.reliability(
      collection.reliability,
    );
    return Stack(
      children: [
        UmmahGradientTile(
          title: collection.arabicName,
          subtitle: [
            if (collection.totalHadiths case final total?)
              arabicCount(total, ArabicNoun.hadith),
            if (collection.author.isNotEmpty) collection.author,
          ].join(' · '),
          icon: Icons.menu_book_rounded,
          tint: tint,
          height: 140.h,
          onTap: onTap,
        ),
        if (reliability.isNotEmpty)
          PositionedDirectional(
            top: 14.r,
            end: 14.r,
            child: IgnorePointer(
              child: Semantics(
                label: 'الدرجة: $reliability',
                excludeSemantics: true,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 84.w),
                  child: UmmahChip(
                    label: reliability,
                    foreground: palette.onGoldBright,
                    background: palette.goldBright,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
