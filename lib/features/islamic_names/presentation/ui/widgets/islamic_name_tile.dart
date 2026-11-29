import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/helpers/name_labels.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/widgets/name_gender_badge.dart';

/// A name in a list: the Arabic large, its transliteration and meaning
/// under it, and a gender badge.
class IslamicNameTile extends StatelessWidget {
  const IslamicNameTile({super.key, required this.name, required this.onTap});

  final IslamicName name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Semantics(
        button: true,
        label:
            '${name.arabic}، ${name.name}، ${NameLabels.gender(name.gender)}',
        child: Material(
          color: palette.cardBackground,
          borderRadius: BorderRadius.circular(20.r),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: palette.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.arabic,
                          style: TextStyles.arabicTitle.copyWith(
                            fontFamily: 'Almarai',
                            fontSize: 24.sp,
                            height: 1.5,
                            color: palette.purpleText,
                          ),
                        ),
                        Text(
                          name.name,
                          textDirection: TextDirection.ltr,
                          style: TextStyles.titleSmall.copyWith(
                            color: palette.primaryText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          name.meaning,
                          textDirection: TextDirection.ltr,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.caption.copyWith(
                            color: palette.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  ExcludeSemantics(child: NameGenderBadge(gender: name.gender)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
