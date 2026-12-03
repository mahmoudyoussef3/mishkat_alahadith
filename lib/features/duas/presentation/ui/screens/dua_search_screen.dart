import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_search_results.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_search/dua_search_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/helpers/dua_category_style.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/helpers/duas_routes.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/models/dua_detail_args.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/widgets/dua_tile.dart';

/// Searches the duas' Arabic text as the reader types.
///
/// Needs a [DuaSearchCubit] above it.
class DuaSearchScreen extends StatefulWidget {
  const DuaSearchScreen({super.key});

  @override
  State<DuaSearchScreen> createState() => _DuaSearchScreenState();
}

class _DuaSearchScreenState extends State<DuaSearchScreen> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DuaSearchCubit>();
    return UmmahScreen(
      title: 'البحث في الأدعية',
      headerBottom: UmmahSearchField(
        controller: _query,
        hint: 'مثال: اللهم',
        autofocus: true,
        onChanged: cubit.onQueryChanged,
        onSubmitted: cubit.search,
        onClear: cubit.clear,
      ),
      slivers: const [_SearchResultsSlivers()],
    );
  }
}

class _SearchResultsSlivers extends StatelessWidget {
  const _SearchResultsSlivers();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DuaSearchCubit, DuaSearchState>(
      builder:
          (context, state) => switch (state) {
            DuaSearchIdle() => const UmmahEmptySliver(
              title: 'ابحث في الأدعية',
              subtitle: 'اكتب كلمة من نص الدعاء',
              icon: Icons.manage_search_rounded,
            ),
            DuaSearchLoading() => UmmahLoadingSliver(itemHeight: 92.h),
            DuaSearchEmpty(:final query) => UmmahEmptySliver(
              title: 'لا نتائج لـ «$query»',
              subtitle: 'جرّب كلمة أخرى أو تهجئة مختلفة',
            ),
            DuaSearchFailure(:final query, :final message) => UmmahErrorSliver(
              message: message,
              onRetry: () => context.read<DuaSearchCubit>().search(query),
            ),
            DuaSearchSuccess(:final results) => _ResultsList(results: results),
          },
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.results});

  final DuaSearchResults results;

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
              arabicCount(results.duas.length, duaNoun),
              style: TextStyles.caption.copyWith(color: palette.gray),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
          sliver: SliverList.builder(
            itemCount: results.duas.length,
            itemBuilder: (context, index) {
              final dua = results.duas[index];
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
    );
  }
}
