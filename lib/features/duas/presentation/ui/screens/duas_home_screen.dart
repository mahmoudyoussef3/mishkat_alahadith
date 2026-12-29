import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_category.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_detail.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_categories/dua_categories_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/random_dua/random_dua_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/helpers/duas_routes.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/models/dua_category_args.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/models/dua_detail_args.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/widgets/dua_categories_grid.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/widgets/dua_of_moment_card.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/widgets/duas_search_pill.dart';

/// The duas home: a dua of the moment, every dua, and the categories.
///
/// Needs a [RandomDuaCubit] and a [DuaCategoriesCubit] above it.
class DuasHomeScreen extends StatelessWidget {
  const DuasHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'الأدعية',
      subtitle: 'أدعية من القرآن والسنة مع مصادرها',
      actions: [
        AppIconButton(
          tooltip: 'البحث في الأدعية',
          icon: Icons.search_rounded,
          onPressed: () => _openSearch(context),
        ),
      ],
      headerBottom: DuasSearchPill(onTap: () => _openSearch(context)),
      onRefresh: () => _refresh(context),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter.w,
            AppSpacing.s4.h,
            AppSpacing.gutter.w,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: DuaOfMomentCard(
              onOpen: (detail) => _openDua(context, detail),
            ),
          ),
        ),
        DuaCategoriesSlivers(
          onOpenCategory: (category) => _openCategory(context, category),
          onOpenAll:
              () => Navigator.of(context).pushNamed(
                DuasRoutes.category,
                arguments: const DuaCategoryArgs.all(),
              ),
        ),
      ],
    );
  }

  Future<void> _refresh(BuildContext context) => Future.wait([
    context.read<RandomDuaCubit>().load(),
    context.read<DuaCategoriesCubit>().load(),
  ]);

  void _openSearch(BuildContext context) =>
      Navigator.of(context).pushNamed(DuasRoutes.search);

  void _openDua(BuildContext context, DuaDetail detail) => Navigator.of(
    context,
  ).pushNamed(DuasRoutes.detail, arguments: DuaDetailArgs(detail.dua.id));

  void _openCategory(BuildContext context, DuaCategory category) =>
      Navigator.of(context).pushNamed(
        DuasRoutes.category,
        arguments: DuaCategoryArgs(
          categoryId: category.id,
          name: category.name,
        ),
      );
}
