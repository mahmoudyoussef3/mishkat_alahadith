import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/names_list/names_list_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/names_search/names_search_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/random_name/random_name_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/islamic_names_routes.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/models/name_detail_args.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/widgets/names_filters.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/widgets/names_list_sliver.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/widgets/names_search_sliver.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/widgets/random_name_hero.dart';

/// The Islamic names: a name suggested at random, the list filtered by
/// gender and origin a page at a time, and a search that takes its place
/// while a query is typed.
///
/// Needs a [NamesListCubit], a [RandomNameCubit] and a [NamesSearchCubit]
/// above it.
class IslamicNamesHomeScreen extends StatefulWidget {
  const IslamicNamesHomeScreen({super.key});

  @override
  State<IslamicNamesHomeScreen> createState() => _IslamicNamesHomeScreenState();
}

class _IslamicNamesHomeScreenState extends State<IslamicNamesHomeScreen> {
  /// How close to the end of the list the next page is asked for.
  static const double _loadMoreExtent = 600;

  final TextEditingController _query = TextEditingController();
  final ScrollController _scroll = ScrollController();

  /// Whether a query is typed: the search results replace the list.
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    _query.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_searching || !_scroll.hasClients) return;
    if (_scroll.position.extentAfter < _loadMoreExtent) {
      context.read<NamesListCubit>().loadMore();
    }
  }

  void _onQueryChanged(String query) {
    context.read<NamesSearchCubit>().onQueryChanged(query);
    final searching = query.trim().isNotEmpty;
    if (searching != _searching) setState(() => _searching = searching);
  }

  void _open(IslamicName name) {
    Navigator.of(context).pushNamed(
      IslamicNamesRoutes.detail,
      arguments: NameDetailArgs(id: name.id, preview: name),
    );
  }

  Future<void> _refresh() => Future.wait([
    context.read<NamesListCubit>().load(),
    context.read<RandomNameCubit>().load(),
  ]);

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'الأسماء الإسلامية',
      subtitle: 'معاني الأسماء وأصولها وجذورها',
      controller: _scroll,
      onRefresh: _searching ? null : _refresh,
      headerBottom: UmmahSearchField(
        controller: _query,
        hint: 'ابحث بالمعنى أو الاسم (مثل: light)',
        onChanged: _onQueryChanged,
        onSubmitted: (query) => context.read<NamesSearchCubit>().search(query),
      ),
      slivers:
          _searching
              ? [NamesSearchSliver(onOpen: _open)]
              : [
                SliverToBoxAdapter(child: RandomNameHero(onOpen: _open)),
                SliverToBoxAdapter(
                  child: UmmahSection(
                    title: 'تصفح الأسماء',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const NamesGenderFilter(),
                        SizedBox(height: 8.h),
                        const NamesOriginFilter(),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.gutter.w,
                            AppSpacing.s3.h,
                            AppSpacing.gutter.w,
                            AppSpacing.s2.h,
                          ),
                          child: const NamesCountLabel(),
                        ),
                      ],
                    ),
                  ),
                ),
                NamesListSliver(onOpen: _open),
              ],
    );
  }
}
