import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_search_results.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_search/asma_search_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/helpers/asma_labels.dart';

/// What a search of the names found, as slivers, in place of the home.
class AsmaSearchResultsSlivers extends StatelessWidget {
  const AsmaSearchResultsSlivers({super.key, required this.onOpen});

  final ValueChanged<AsmaName> onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AsmaSearchCubit, AsmaSearchState>(
      builder:
          (context, state) => switch (state) {
            AsmaSearchIdle() => const SliverToBoxAdapter(),
            AsmaSearchLoading() => UmmahLoadingSliver(itemHeight: 72.h),
            AsmaSearchEmpty(:final query) => UmmahEmptySliver(
              title: 'لا نتائج لـ «$query»',
              subtitle: 'جرّب معنى بالإنجليزية مثل merciful أو اسماً بالعربية',
            ),
            AsmaSearchFailure(:final query, :final message) => UmmahErrorSliver(
              message: message,
              onRetry: () => context.read<AsmaSearchCubit>().search(query),
            ),
            AsmaSearchSuccess(:final results) => _Results(
              results: results,
              onOpen: onOpen,
            ),
          },
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.results, required this.onOpen});

  final AsmaSearchResults results;
  final ValueChanged<AsmaName> onOpen;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter.w,
              AppSpacing.s4.h,
              AppSpacing.gutter.w,
              AppSpacing.s2.h,
            ),
            child: Text(
              arabicCount(results.names.length, asmaNameNoun),
              style: TextStyles.caption.copyWith(color: palette.gray),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
          sliver: SliverList.builder(
            itemCount: results.names.length,
            itemBuilder: (context, index) {
              final name = results.names[index];
              return _NameRow(name: name, onTap: () => onOpen(name));
            },
          ),
        ),
      ],
    );
  }
}

class _NameRow extends StatelessWidget {
  const _NameRow({required this.name, required this.onTap});

  final AsmaName name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final latin = [
      name.transliteration,
      name.english,
    ].where((part) => part.isNotEmpty).join(' · ');
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.s2.h),
      child: UmmahCard(
        onTap: onTap,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.s4.w,
          vertical: AppSpacing.s3.h,
        ),
        child: Row(
          children: [
            UmmahNumberBadge(number: name.number),
            SizedBox(width: AppSpacing.s3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    name.arabic,
                    style: TextStyles.arabicTitle.copyWith(
                      color: palette.primaryText,
                    ),
                  ),
                  Text(
                    latin,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.caption.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20.r, color: palette.gray),
          ],
        ),
      ),
    );
  }
}
