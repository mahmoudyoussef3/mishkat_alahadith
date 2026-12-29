import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_daily/asma_daily_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_home/asma_home_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_random/asma_random_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_search/asma_search_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/helpers/asma_routes.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/models/asma_name_detail_args.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/widgets/asma_daily_carousel.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/widgets/asma_hadith_card.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/widgets/asma_name_of_moment_card.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/widgets/asma_names_grid.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/widgets/asma_search_results.dart';

/// The 99 Names home: a name of the moment, today's names, the hadith on
/// learning them and all 99 in a grid, or search results while a query is
/// typed.
///
/// Needs an [AsmaHomeCubit], [AsmaRandomCubit], [AsmaDailyCubit] and
/// [AsmaSearchCubit] above it.
class AsmaUlHusnaHomeScreen extends StatefulWidget {
  const AsmaUlHusnaHomeScreen({super.key});

  @override
  State<AsmaUlHusnaHomeScreen> createState() => _AsmaUlHusnaHomeScreenState();
}

class _AsmaUlHusnaHomeScreenState extends State<AsmaUlHusnaHomeScreen> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = context.read<AsmaSearchCubit>();
    return UmmahScreen(
      title: 'أسماء الله الحسنى',
      subtitle: 'تسعة وتسعون اسماً بمعانيها',
      headerBottom: UmmahSearchField(
        controller: _query,
        hint: 'ابحث باسم عربي أو معنى بالإنجليزية',
        onChanged: search.onQueryChanged,
        onSubmitted: search.search,
        onClear: search.clear,
      ),
      onRefresh: _refresh,
      slivers: [
        BlocSelector<AsmaSearchCubit, AsmaSearchState, bool>(
          selector: (state) => state is! AsmaSearchIdle,
          builder:
              (context, searching) =>
                  searching
                      ? AsmaSearchResultsSlivers(onOpen: _open)
                      : _BrowseSlivers(onOpen: _open),
        ),
      ],
    );
  }

  Future<void> _refresh() {
    final search = context.read<AsmaSearchCubit>();
    if (search.state is! AsmaSearchIdle) return search.search(_query.text);
    return Future.wait([
      context.read<AsmaRandomCubit>().load(),
      context.read<AsmaDailyCubit>().load(),
      context.read<AsmaHomeCubit>().load(),
    ]);
  }

  void _open(AsmaName name) => Navigator.of(
    context,
  ).pushNamed(AsmaRoutes.detail, arguments: AsmaNameDetailArgs(name.number));
}

class _BrowseSlivers extends StatelessWidget {
  const _BrowseSlivers({required this.onOpen});

  final ValueChanged<AsmaName> onOpen;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter.w,
            AppSpacing.s4.h,
            AppSpacing.gutter.w,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: AsmaNameOfMomentCard(onOpen: onOpen),
          ),
        ),
        SliverToBoxAdapter(child: AsmaDailyCarousel(onOpen: onOpen)),
        const SliverToBoxAdapter(child: AsmaHadithCard()),
        AsmaNamesGrid(onOpen: onOpen),
      ],
    );
  }
}
