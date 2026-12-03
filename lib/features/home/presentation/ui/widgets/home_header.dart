import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/mishkat_arch.dart';
import 'package:mishkat_almasabih/features/theme/presentation/ui/widgets/theme_toggle_button.dart';

/// Brand row at the top of Home: the lamp mark, name and motto, then the
/// theme toggle and the menu. Quiet on purpose: the hadith of the day below
/// is the screen's one coloured moment.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        MishkatArch(color: ColorsManager.primaryGold, width: 26.r),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'مشكاة الأحاديث',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.sectionTitle,
                ),
              ),
              Text(
                'نُحْيِي السُّنَّةَ فَتُحْيِينَا',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.caption.copyWith(
                  color: ColorsManager.secondaryText,
                ),
              ),
            ],
          ),
        ),
        const ThemeToggleButton(),
        AppIconButton(
          tooltip: 'القائمة',
          icon: Icons.menu_rounded,
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ],
    );
  }
}
