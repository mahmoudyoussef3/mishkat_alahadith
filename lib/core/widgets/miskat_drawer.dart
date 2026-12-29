import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/utils/app_name.dart';
import 'package:mishkat_almasabih/features/authentication/session/presentation/ui/session_builder.dart';
import 'package:mishkat_almasabih/features/authentication/session/presentation/ui/sign_out_dialog.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/features/authentication/session/presentation/logic/session_cubit.dart';
import 'package:mishkat_almasabih/features/main_navigation/presentation/logic/main_navigation_cubit.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/welcome_artwork.dart';

class MishkatDrawer extends StatefulWidget {
  const MishkatDrawer({super.key});

  @override
  State<MishkatDrawer> createState() => _MishkatDrawerState();
}

class _MishkatDrawerState extends State<MishkatDrawer> {
  @override
  void initState() {
    super.initState();
    context.read<SessionCubit>().checkSession();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ColorsManager.palette;
    return Drawer(
      backgroundColor: palette.secondaryBackground,
      child: Column(
        children: [
          // Drawer branding.
          Container(
            width: double.infinity,
            color: palette.heroBackground,
            padding: EdgeInsets.fromLTRB(
              20.w,
              MediaQuery.paddingOf(context).top + 24.h,
              20.w,
              24.h,
            ),
            child: Row(
              children: [
                Image.asset(
                  WelcomeArtwork.logoAsset,
                  width: 28.r,
                  height: 36.r,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mishkatAppName,
                        style: TextStyles.sectionTitle.copyWith(
                          color: palette.onHeader,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'نُحْيِي السُّنَّةَ فَتُحْيِينَا',
                        style: TextStyles.caption.copyWith(
                          fontSize: 13.sp,
                          color: palette.onHeaderMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),

          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              children: [
                _buildDrawerItem(
                  context,
                  icon: Icons.home_outlined,
                  title: 'الرئيسية',
                  onTap: () => _openTab(context, MainTab.home),
                ),

                /*
                _buildDrawerItem(
                  context,
                  icon: Icons.auto_stories_rounded,
                  title: 'القرآن الكريم',
                  onTap: () {
                    Navigator.pop(context);
                    context.pushNamed(Routes.quranScreen);
                  },
                ),
*/
                _buildDrawerItem(
                  context,
                  icon: Icons.bookmark_border_rounded,
                  title: 'المحفوظات',
                  onTap: () => _openTab(context, MainTab.saved),
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.grid_view_rounded,
                  title: 'تصنيفات الأحاديث',
                  onTap: () {
                    context.pushNamed(Routes.categoriesScreen);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.menu_book_outlined,
                  title: 'مكتبة مشكاة',
                  onTap: () => _openTab(context, MainTab.library),
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.volunteer_activism_outlined,
                  title: 'الأذكار',
                  onTap: () {
                    Navigator.pop(context);
                    context.pushNamed(Routes.azkarScreen);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.schedule_rounded,
                  title: 'مواقيت الصلاة',
                  onTap: () {
                    Navigator.pop(context);
                    context.pushNamed(Routes.prayerTimesScreen);
                  },
                ),

                _buildDrawerItem(
                  context,

                  icon: Icons.explore_outlined,
                  title: 'القبلة',
                  onTap: () {
                    Navigator.pop(context);
                    context.pushNamed(Routes.qiblahFinder);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.person_outline_rounded,
                  title: 'الملف الشخصي',
                  onTap: () => _openTab(context, MainTab.profile),
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.info_outline_rounded,
                  title: 'من نحن',
                  onTap: () {
                    Navigator.pop(context);
                    context.pushNamed(Routes.aboutUs);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.rate_review_outlined,
                  title: 'أرسل اقتراحًا',
                  onTap: () {
                    Navigator.pop(context);
                    context.pushNamed(Routes.usersSuggestions);
                  },
                ),
              ],
            ),
          ),

          Divider(indent: 16.w, endIndent: 16.w),
          SessionBuilder(
            builder:
                (context, isSignedIn) =>
                    isSignedIn
                        ? Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.w),
                          child: _buildDrawerItem(
                            context,
                            icon: Icons.logout_rounded,
                            title: 'تسجيل الخروج',
                            color: ColorsManager.error,
                            onTap: () => confirmSignOut(context),
                          ),
                        )
                        : const SizedBox.shrink(),
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom + 16.h),
        ],
      ),
    );
  }

  /// Closes the drawer and switches the app shell to [tab].
  void _openTab(BuildContext context, MainTab tab) {
    final navigation = context.read<MainNavigationCubit>();
    Navigator.pop(context);
    navigation.select(tab);
  }

  /// A navigation row: 48 tall, icon in the muted ink, label in ink.
  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 48.h),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: color ?? ColorsManager.secondaryText,
                  size: AppSizes.icon.r,
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyles.bodyLarge.copyWith(
                      fontSize: 15.sp,
                      color: color ?? ColorsManager.primaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
