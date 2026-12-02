import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/helpers/functions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/screen_title_header.dart';
import 'package:mishkat_almasabih/core/widgets/search_bar_widget.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/domain/entities/category_entity.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/logic/categories/categories_cubit.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/logic/categories/categories_state.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/ui/category_style.dart';
import 'package:shimmer/shimmer.dart';

/// Browse and search the main hadith topics.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _open(CategoryEntity category, CategoriesLoaded state) {
    FocusManager.instance.primaryFocus?.unfocus();
    context.pushNamed(
      Routes.ahadithListScreen,
      arguments: CategoryHadithsArgs(
        categoryId: category.id,
        title: category.title,
        hadithsCount: category.hadeethsCount,
        subcategories: state.childrenOf(category.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsManager.secondaryBackground,
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<CategoriesCubit, CategoriesState>(
            builder: (context, state) {
              final roots =
                  state is CategoriesLoaded
                      ? state.roots
                      : const <CategoryEntity>[];
              final total = state is CategoriesLoaded ? state.totalHadiths : 0;

              return CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                    child: ScreenTitleHeader(
                      title: 'تصنيفات الأحاديث',
                      subtitle:
                          roots.isEmpty
                              ? 'استكشف الأحاديث حسب الموضوع'
                              : '${arabicCount(roots.length, _category)} · '
                                  '${arabicCount(total, ArabicNoun.hadith)} حسب الموضوع',
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      20.w,
                      14.h,
                      20.w,
                      28.h,
                    ),
                    sliver: switch (state) {
                      CategoriesLoaded() => _content(state, roots),
                      CategoriesError(:final message) => SliverToBoxAdapter(
                        child: StateMessage.error(
                          message: message,
                          onRetry:
                              context.read<CategoriesCubit>().getCategories,
                        ),
                      ),
                      _ => const SliverToBoxAdapter(
                        child: _CategoriesLoading(),
                      ),
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _content(CategoriesLoaded state, List<CategoryEntity> roots) {
    final query = normalizeArabic(_query);
    final searching = query.isNotEmpty;
    final matches =
        searching
            ? roots
                .where((c) => normalizeArabic(c.title).contains(query))
                .toList()
            : roots;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: SearchBarWidget(
            controller: _searchController,
            hintText: 'ابحث باسم التصنيف…',
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 14.h)),
        if (matches.isEmpty)
          SliverToBoxAdapter(
            child:
                searching
                    ? const StateMessage(
                      icon: Icons.search_off_rounded,
                      title: 'لا يوجد تصنيف بهذا الاسم',
                      subtitle: 'جرّب كلمة أخرى',
                    )
                    : const StateMessage(
                      icon: Icons.category_outlined,
                      title: 'لا توجد تصنيفات متاحة حالياً',
                    ),
          )
        else
          SliverList.separated(
            itemCount: matches.length,
            separatorBuilder: (_, _) => SizedBox(height: 8.h),
            itemBuilder: (context, index) {
              final category = matches[index];
              return _CategoryTile(
                category: category,
                onTap: () => _open(category, state),
              );
            },
          ),
      ],
    );
  }

  static const _category = ArabicNoun(
    singular: 'تصنيف',
    dual: 'تصنيفان',
    plural: 'تصنيفات',
    accusative: 'تصنيفاً',
  );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});

  final CategoryEntity category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(category.title);
    return Material(
      color: ColorsManager.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: BorderSide(color: ColorsManager.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: EdgeInsetsDirectional.fromSTEB(14.w, 6.h, 14.w, 6.h),
        leading: CircleAvatar(
          backgroundColor: style.background,
          foregroundColor: style.foreground,
          child: Icon(style.icon, size: 22.r),
        ),
        title: Text(category.title, style: TextStyles.titleSmall),
        subtitle: Text(
          arabicCount(category.hadeethsCount, ArabicNoun.hadith),
          style: TextStyles.caption,
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: ColorsManager.purpleText,
        ),
        onTap: onTap,
      ),
    );
  }
}

class _CategoriesLoading extends StatelessWidget {
  const _CategoriesLoading();

  @override
  Widget build(BuildContext context) {
    Widget block(double height, {double radius = 20}) => Container(
      height: height,
      decoration: BoxDecoration(
        color: ColorsManager.shimmerBase,
        borderRadius: BorderRadius.circular(radius.r),
      ),
    );

    return Shimmer.fromColors(
      baseColor: ColorsManager.shimmerBase,
      highlightColor: ColorsManager.shimmerHighlight,
      child: Column(
        children: [
          block(52.h, radius: 16),
          SizedBox(height: 14.h),
          for (var row = 0; row < 5; row++) ...[
            block(72.h, radius: 16),
            SizedBox(height: 8.h),
          ],
        ],
      ),
    );
  }
}
