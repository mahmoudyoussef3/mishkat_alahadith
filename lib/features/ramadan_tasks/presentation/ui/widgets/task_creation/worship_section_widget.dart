import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import '../../../logic/worship_templates.dart';
import 'worship_tile.dart';

class WorshipSectionWidget extends StatelessWidget {
  final WorshipSection section;
  final void Function(WorshipTemplate template) onItemTap;

  const WorshipSectionWidget({
    super.key,
    required this.section,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.s1.w,
            bottom: AppSpacing.s2.h,
            top: AppSpacing.s1.h,
          ),
          child: Row(
            children: [
              Icon(section.icon, size: 20.r, color: palette.secondaryText),
              SizedBox(width: AppSpacing.s2.w),
              Semantics(
                header: true,
                child: Text(
                  section.title,
                  style: TextStyles.titleLarge.copyWith(
                    color: palette.primaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: section.items.length,
          separatorBuilder: (_, __) => SizedBox(height: AppSpacing.s2.h),
          itemBuilder: (_, i) {
            final item = section.items[i];
            return WorshipTile(
              title: item.title,
              icon: item.icon,
              accentColor: section.accentColor,
              onTap: () => onItemTap(item),
            );
          },
        ),
      ],
    );
  }
}
