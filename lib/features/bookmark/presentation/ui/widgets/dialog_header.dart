import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/theming/bookmark_decorations.dart';
import 'package:mishkat_almasabih/core/theming/bookmark_styles.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

class DialogHeader extends StatelessWidget {
  final String title;
  const DialogHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BookmarkDecorations.iconCircleGradient(),
          child: Icon(
            Icons.bookmark_rounded,
            color: ColorsManager.purpleText,
            size: AppSizes.icon,
          ),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(child: Text(title, style: BookmarkTextStyles.dialogTitle)),
      ],
    );
  }
}
