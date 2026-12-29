import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/domain/entities/category_entity.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/ui/category_style.dart';

/// "التصنيفات": the topics a hadith belongs to, each opening its list.
class HadithCategoriesSection extends StatelessWidget {
  const HadithCategoriesSection({super.key, required this.categories});

  /// The hadith's topics, already matched to their titles.
  final List<CategoryEntity> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text('التصنيفات', style: TextStyles.titleMedium),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 4.h,
          children: [
            for (final category in categories)
              _CategoryChip(category: category),
          ],
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category});

  final CategoryEntity category;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(category.title);
    return ActionChip(
      avatar: Icon(style.icon, size: 18.r, color: style.foreground),
      backgroundColor: style.background,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      label: Text(
        category.title,
        style: TextStyles.actionLabel.copyWith(color: style.foreground),
      ),
      onPressed:
          () => context.pushNamed(
            Routes.ahadithListScreen,
            arguments: CategoryHadithsArgs(
              categoryId: category.id,
              title: category.title,
              hadithsCount:
                  category.hadeethsCount > 0 ? category.hadeethsCount : null,
            ),
          ),
    );
  }
}
