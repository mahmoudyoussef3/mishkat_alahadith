import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_category.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_categories/dua_categories_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/helpers/dua_category_style.dart';

/// The "all duas" entry and the grid of categories, as slivers.
class DuaCategoriesSlivers extends StatelessWidget {
  const DuaCategoriesSlivers({
    super.key,
    required this.onOpenCategory,
    required this.onOpenAll,
  });

  final ValueChanged<DuaCategory> onOpenCategory;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DuaCategoriesCubit, DuaCategoriesState>(
      builder:
          (context, state) => switch (state) {
            DuaCategoriesLoading() => UmmahLoadingSliver(
              count: 4,
              itemHeight: 120.h,
            ),
            DuaCategoriesFailure(:final message) => UmmahErrorSliver(
              message: message,
              onRetry: context.read<DuaCategoriesCubit>().load,
            ),
            DuaCategoriesEmpty() => const UmmahEmptySliver(
              title: 'لا توجد تصنيفات بعد',
              icon: Icons.category_outlined,
            ),
            DuaCategoriesLoaded() => SliverMainAxisGroup(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.gutter.w,
                    AppSpacing.s4.h,
                    AppSpacing.gutter.w,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: UmmahGradientTile(
                      title: 'كل الأدعية',
                      subtitle:
                          '${arabicCount(state.totalDuas, duaNoun)} في '
                          '${arabicCount(state.categories.length, duaCategoryNoun)}',
                      icon: Icons.format_list_bulleted_rounded,
                      tint: UmmahTint.night,
                      onTap: onOpenAll,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: UmmahSection(
                    title: 'التصنيفات',
                    child: const SizedBox.shrink(),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutter.w,
                  ),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: AppSpacing.s3.h,
                      crossAxisSpacing: AppSpacing.s3.w,
                      mainAxisExtent: 132.h,
                    ),
                    itemCount: state.categories.length,
                    itemBuilder: (context, index) {
                      final category = state.categories[index];
                      return _CategoryTile(
                        category: category,
                        onTap: () => onOpenCategory(category),
                      );
                    },
                  ),
                ),
              ],
            ),
          },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});

  final DuaCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = DuaCategoryStyle.of(category.id, fallbackName: category.name);
    final count = category.count;
    return UmmahGradientTile(
      title: style.title,
      subtitle: count == null ? null : arabicCount(count, duaNoun),
      icon: style.icon,
      tint: style.tint,
      onTap: onTap,
    );
  }
}
