import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';

import '../../logic/hadith_collection/hadith_collection_cubit.dart';
import 'hadith_preview_tile.dart';

/// A collection's hadiths read so far, as a sliver, with the next page's
/// progress at the end.
class HadithCollectionList extends StatelessWidget {
  const HadithCollectionList({super.key, required this.onOpen});

  final ValueChanged<UmmahHadith> onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HadithCollectionCubit, HadithCollectionState>(
      builder:
          (context, state) => switch (state) {
            HadithCollectionLoading() => UmmahLoadingSliver(itemHeight: 150.h),
            HadithCollectionEmpty() => const UmmahEmptySliver(
              title: 'لا توجد أحاديث في هذا الكتاب',
              icon: Icons.menu_book_outlined,
            ),
            HadithCollectionFailure(:final message) => UmmahErrorSliver(
              message: message,
              onRetry: context.read<HadithCollectionCubit>().refresh,
            ),
            HadithCollectionLoaded(:final hadiths) => SliverPadding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
              sliver: SliverList.builder(
                itemCount: hadiths.length + 1,
                itemBuilder:
                    (context, index) =>
                        index < hadiths.length
                            ? HadithPreviewTile(
                              hadith: hadiths[index],
                              onTap: () => onOpen(hadiths[index]),
                            )
                            : _ListFooter(state: state),
              ),
            ),
          },
    );
  }
}

/// The next page loading, failing with a retry, or the collection's end.
class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state});

  final HadithCollectionLoaded state;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final error = state.loadMoreError;
    final Widget child;
    if (state.isLoadingMore) {
      child = SizedBox.square(
        dimension: 24.r,
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          color: palette.primaryPurple,
        ),
      );
    } else if (error != null) {
      child = Column(
        children: [
          Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyles.caption.copyWith(color: palette.error),
          ),
          TextButton.icon(
            onPressed: context.read<HadithCollectionCubit>().retryLoadMore,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('إعادة المحاولة'),
          ),
        ],
      );
    } else if (!state.hasMore) {
      child = Text(
        'نهاية الكتاب',
        style: TextStyles.caption.copyWith(color: palette.secondaryText),
      );
    } else {
      child = const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Center(child: child),
    );
  }
}
