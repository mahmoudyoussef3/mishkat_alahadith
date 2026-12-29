import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_collection.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_list/dua_list_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/helpers/dua_category_style.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/helpers/duas_routes.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/models/dua_category_args.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/models/dua_detail_args.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/widgets/dua_tile.dart';

/// The duas of one category, or every dua grouped by category.
///
/// Needs a [DuaListCubit] above it, loaded for [args].
class DuaCategoryScreen extends StatelessWidget {
  const DuaCategoryScreen({super.key, required this.args});

  final DuaCategoryArgs args;

  @override
  Widget build(BuildContext context) {
    final categoryId = args.categoryId;
    return UmmahScreen(
      title:
          categoryId == null
              ? 'كل الأدعية'
              : DuaCategoryStyle.of(categoryId, fallbackName: args.name).title,
      subtitle: categoryId == null ? 'مرتبة حسب التصنيف' : null,
      actions: [
        AppIconButton(
          tooltip: 'البحث في الأدعية',
          icon: Icons.search_rounded,
          onPressed: () => Navigator.of(context).pushNamed(DuasRoutes.search),
        ),
      ],
      onRefresh: () => context.read<DuaListCubit>().retry(),
      slivers: [_DuaListSlivers(showGroupHeaders: categoryId == null)],
    );
  }
}

class _DuaListSlivers extends StatelessWidget {
  const _DuaListSlivers({required this.showGroupHeaders});

  final bool showGroupHeaders;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DuaListCubit, DuaListState>(
      builder:
          (context, state) => switch (state) {
            DuaListLoading() => UmmahLoadingSliver(itemHeight: 92.h),
            DuaListFailure(:final message) => UmmahErrorSliver(
              message: message,
              onRetry: context.read<DuaListCubit>().retry,
            ),
            DuaListEmpty() => const UmmahEmptySliver(
              title: 'لا توجد أدعية هنا',
              subtitle: 'لم نجد أدعية في هذا التصنيف',
              icon: Icons.menu_book_outlined,
            ),
            DuaListLoaded(:final groups) => SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(child: _Summary(total: state.total)),
                for (final group in groups) ...[
                  if (showGroupHeaders)
                    SliverToBoxAdapter(child: _GroupHeader(group: group)),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutter.w,
                    ),
                    sliver: SliverList.builder(
                      itemCount: group.duas.length,
                      itemBuilder: (context, index) {
                        final dua = group.duas[index];
                        return DuaTile(
                          dua: dua,
                          number: index + 1,
                          onTap:
                              () => Navigator.of(context).pushNamed(
                                DuasRoutes.detail,
                                arguments: DuaDetailArgs(dua.id),
                              ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter.w,
        AppSpacing.s4.h,
        AppSpacing.gutter.w,
        AppSpacing.s2.h,
      ),
      child: Text(
        arabicCount(total, duaNoun),
        style: TextStyles.caption.copyWith(color: palette.gray),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.group});

  final DuaGroup group;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final style = DuaCategoryStyle.of(
      group.category.id,
      fallbackName: group.category.name,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter.w,
        AppSpacing.s6.h,
        AppSpacing.gutter.w,
        AppSpacing.s3.h,
      ),
      child: Row(
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.md.r),
            ),
            child: Icon(style.icon, size: 18.r, color: palette.purpleText),
          ),
          SizedBox(width: AppSpacing.s3.w),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                style.title,
                style: TextStyles.titleLarge.copyWith(
                  color: palette.primaryText,
                ),
              ),
            ),
          ),
          Text(
            arabicCount(group.duas.length, duaNoun),
            style: TextStyles.caption.copyWith(color: palette.gray),
          ),
        ],
      ),
    );
  }
}
