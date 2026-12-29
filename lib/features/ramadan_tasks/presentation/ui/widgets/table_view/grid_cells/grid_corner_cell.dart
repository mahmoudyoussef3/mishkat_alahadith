import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

class GridCornerCell extends StatelessWidget {
  const GridCornerCell({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'اليوم',
        style: TextStyles.caption.copyWith(
          color: ColorsManager.secondaryText,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
