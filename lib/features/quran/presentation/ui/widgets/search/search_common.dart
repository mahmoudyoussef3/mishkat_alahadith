import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/quran/domain/repos/quran_search_history_repo.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/quran_search_history/quran_search_history_cubit.dart';
import 'package:shimmer/shimmer.dart';

/// A state message that stays reachable above the keyboard.
class QuranSearchCentered extends StatelessWidget {
  final Widget child;

  const QuranSearchCentered({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(top: 24.h),
      children: [child],
    );
  }
}

/// Placeholder cards while results load.
class QuranSearchResultsShimmer extends StatelessWidget {
  const QuranSearchResultsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final block = palette.shimmerBase;
    return Shimmer.fromColors(
      baseColor: palette.shimmerBase,
      highlightColor: palette.shimmerHighlight,
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        itemCount: 4,
        separatorBuilder: (_, __) => SizedBox(height: 12.h),
        itemBuilder:
            (context, index) => Container(
              height: 128.h,
              decoration: BoxDecoration(
                color: block,
                borderRadius: BorderRadius.circular(AppRadius.lg.r),
              ),
            ),
      ),
    );
  }
}

/// Search guidance and tappable examples for the active search mode.
class QuranSearchSuggestions extends StatelessWidget {
  const QuranSearchSuggestions({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.scope,
    required this.examplesLabel,
    required this.examples,
    required this.onPick,
  });

  final IconData icon;
  final String title;
  final String description;
  final QuranSearchScope scope;
  final String examplesLabel;
  final List<String> examples;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 16.h, 16.w, 24.h),
      children: [
        Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            color: palette.cardBackground,
            borderRadius: BorderRadius.circular(AppRadius.lg.r),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.goldSoft,
                  borderRadius: BorderRadius.circular(AppRadius.md.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(10.r),
                  child: Icon(icon, color: palette.goldInk, size: 22.r),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyles.chipLabel.copyWith(
                        color: palette.primaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      description,
                      style: TextStyles.caption.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _RecentSearches(scope: scope, onPick: onPick),
        SizedBox(height: 20.h),
        Semantics(
          header: true,
          child: Text(
            examplesLabel,
            style: TextStyles.chipLabel.copyWith(color: palette.primaryText),
          ),
        ),
        SizedBox(height: 4.h),
        Wrap(
          spacing: 8.w,
          children: [
            for (final example in examples)
              ActionChip(
                label: Text(example),
                labelStyle: TextStyles.chipLabel.copyWith(
                  color: palette.primaryText,
                ),
                backgroundColor: palette.cardBackground,
                side: BorderSide(color: palette.border),
                shape: const StadiumBorder(),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onPressed: () => onPick(example),
              ),
          ],
        ),
      ],
    );
  }
}

class _RecentSearches extends StatelessWidget {
  const _RecentSearches({required this.scope, required this.onPick});

  final QuranSearchScope scope;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final entries = context.select(
      (QuranSearchHistoryCubit cubit) => cubit.state.entries[scope],
    );
    if (entries == null || entries.isEmpty) return const SizedBox.shrink();

    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'عمليات البحث الأخيرة',
                    style: TextStyles.chipLabel.copyWith(
                      color: palette.primaryText,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed:
                    () => context.read<QuranSearchHistoryCubit>().clear(scope),
                child: const Text('مسح السجل'),
              ),
            ],
          ),
          Wrap(
            spacing: 8.w,
            children: [
              for (final query in entries)
                ActionChip(
                  avatar: const Icon(Icons.history_rounded, size: 18),
                  label: Text(
                    query,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () => onPick(query),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
