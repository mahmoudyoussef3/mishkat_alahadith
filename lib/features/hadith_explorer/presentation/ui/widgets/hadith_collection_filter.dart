import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_collection_keys.dart';

import '../hadith_collection_labels.dart';

/// A row of pills to pick a collection: «الكل», then each of the ten.
class HadithCollectionFilter extends StatelessWidget {
  const HadithCollectionFilter({
    super.key,
    required this.selected,
    required this.onSelected,
    this.padding,
  });

  /// The key picked; null for all collections.
  final String? selected;
  final ValueChanged<String?> onSelected;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    const keys = HadithCollectionKeys.all;
    return SizedBox(
      height: 38.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding ?? EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: keys.length + 1,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final key = index == 0 ? null : keys[index - 1];
          return Center(
            child: FilterPill(
              label:
                  key == null ? 'الكل' : HadithCollectionLabels.shortName(key),
              selected: key == selected,
              onTap: () => onSelected(key),
            ),
          );
        },
      ),
    );
  }
}
