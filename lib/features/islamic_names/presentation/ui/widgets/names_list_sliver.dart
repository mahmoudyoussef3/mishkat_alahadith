import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/names_list/names_list_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/helpers/name_labels.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/widgets/islamic_name_tile.dart';

/// The filtered names, a page at a time, with what the next page is doing
/// at its foot.
class NamesListSliver extends StatelessWidget {
  const NamesListSliver({super.key, required this.onOpen});

  final ValueChanged<IslamicName> onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NamesListCubit, NamesListState>(
      builder: (context, state) {
        return switch (state) {
          NamesListLoading() => UmmahLoadingSliver(itemHeight: 96.h),
          NamesListFailure(:final message) => UmmahErrorSliver(
            message: message,
            onRetry: () => context.read<NamesListCubit>().load(),
          ),
          NamesListEmpty() => const UmmahEmptySliver(
            title: 'لا توجد أسماء بهذا التصنيف',
            subtitle: 'جرّب أصلاً آخر أو اعرض كل الأسماء',
            icon: Icons.badge_outlined,
          ),
          NamesListLoaded(:final names) => SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
            sliver: SliverList.builder(
              itemCount: names.length + 1,
              itemBuilder:
                  (context, index) =>
                      index == names.length
                          ? _ListFooter(state: state)
                          : IslamicNameTile(
                            name: names[index],
                            onTap: () => onOpen(names[index]),
                          ),
            ),
          ),
        };
      },
    );
  }
}

/// How many names the filter holds, above the list.
class NamesCountLabel extends StatelessWidget {
  const NamesCountLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return BlocSelector<NamesListCubit, NamesListState, int?>(
      selector:
          (state) => switch (state) {
            NamesListLoaded(:final total) => total,
            NamesListEmpty() => 0,
            _ => null,
          },
      builder: (context, total) {
        if (total == null) return const SizedBox.shrink();
        return Text(
          arabicCount(total, nameNoun),
          style: TextStyles.caption.copyWith(color: palette.gray),
        );
      },
    );
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state});

  final NamesListLoaded state;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final error = state.loadMoreError;
    final Widget child;
    if (state.loadingMore) {
      child = Semantics(
        label: 'جارٍ تحميل المزيد',
        child: SizedBox.square(
          dimension: 24.r,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: palette.primaryPurple,
          ),
        ),
      );
    } else if (error != null) {
      child = Column(
        children: [
          Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyles.bodyMedium.copyWith(
              fontSize: 13.sp,
              color: palette.secondaryText,
            ),
          ),
          TextButton.icon(
            onPressed: () => context.read<NamesListCubit>().loadMore(),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('تحميل المزيد'),
          ),
        ],
      );
    } else if (state.hasMore) {
      child = TextButton(
        onPressed: () => context.read<NamesListCubit>().loadMore(),
        child: Text(
          'تحميل المزيد',
          style: TextStyles.actionLabel.copyWith(color: palette.purpleText),
        ),
      );
    } else {
      child = Text(
        'عُرضت كل الأسماء',
        style: TextStyles.caption.copyWith(color: palette.gray),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.s3.h),
      child: Center(child: child),
    );
  }
}
