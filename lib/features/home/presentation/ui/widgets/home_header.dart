import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/utils/app_name.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/welcome_artwork.dart';
import 'package:mishkat_almasabih/features/theme/presentation/ui/widgets/theme_toggle_button.dart';

/// The app icon, name, motto, and controls at the top of Home.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm.r),
          child: Image.asset(
            WelcomeArtwork.logoAsset,
            width: 36.r,
            height: 36.r,
            excludeFromSemantics: true,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  mishkatAppName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      ColorsManager.isDark
                          ? TextStyles.sectionTitle
                          : TextStyles.arabicTitle.copyWith(
                            color: ColorsManager.purpleText,
                          ),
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
