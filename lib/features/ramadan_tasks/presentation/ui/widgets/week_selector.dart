import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';

class WeekSelector extends StatelessWidget {
  final int selectedWeek;
  final ValueChanged<int> onSelected;

  const WeekSelector({
    super.key,
    required this.selectedWeek,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const labels = ['الأسبوع ١', 'الأسبوع ٢', 'الأسبوع ٣', 'الأسبوع ٤'];
    return SizedBox(
      height: 36.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsetsDirectional.zero,
        itemCount: 4,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (_, i) {
          final week = i + 1;
          return FilterPill(
            label: labels[i],
            selected: week == selectedWeek,
            onTap: () => onSelected(week),
          );
        },
      ),
    );
  }
}
