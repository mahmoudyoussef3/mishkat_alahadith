import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/features/profile/domain/entities/user_profile.dart';
import 'package:mishkat_almasabih/features/profile/presentation/logic/edit_profile/edit_profile_cubit.dart';
import 'package:mishkat_almasabih/features/profile/presentation/logic/profile/profile_cubit.dart';
import 'package:mishkat_almasabih/features/profile/presentation/logic/user_stats/user_stats_cubit.dart';
import 'package:mishkat_almasabih/features/profile/presentation/ui/edit_profile_screen.dart';
import 'package:shimmer/shimmer.dart';

/// The account card's surface: surface-100 with a hairline, like the
/// settings groups under it.
class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: AppSurfaces.card(
        AppPaletteOverride.of(context),
        radius: AppRadius.lg.r,
        shadow: false,
      ),
      child: Padding(padding: EdgeInsets.all(AppSpacing.s4.r), child: child),
    );
  }
}

/// Signed-in account card: avatar, name, email and activity counts.
class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      buildWhen: (previous, current) => current is! ProfileInitial,
      builder:
          (context, state) => switch (state) {
            ProfileLoaded(:final user) => _AccountHero(user: user),
            ProfileError(:final message) => _HeroError(
              message: message,
              onRetry: context.read<ProfileCubit>().refreshProfile,
            ),
            _ => const _HeroLoading(),
          },
    );
  }
}

/// Invitation to sign in, shown in place of the account card for guests.
class GuestHeroCard extends StatelessWidget {
  const GuestHeroCard({super.key, required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return _AccountCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _AvatarFrame(
                color: palette.primarySoft,
                child: Icon(
                  Icons.person_rounded,
                  size: 28.r,
                  color: palette.purpleText,
                ),
              ),
              SizedBox(width: AppSpacing.s4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مرحباً بك',
                      style: TextStyles.titleLarge.copyWith(
                        color: palette.primaryText,
                      ),
                    ),
                    Text(
                      'سجّل دخولك لتحفظ الأحاديث وتنظّمها في مجموعات تصلك على كل أجهزتك.',
                      style: TextStyles.caption.copyWith(
                        fontSize: 13.sp,
                        height: 1.6,
                        color: palette.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s4.h),
          FilledButton.icon(
            onPressed: onLogin,
            style: FilledButton.styleFrom(
              minimumSize: Size.fromHeight(AppSizes.button.h),
            ),
            icon: const Icon(Icons.login_rounded),
            label: const Text('تسجيل الدخول'),
          ),
        ],
      ),
    );
  }
}

class _AccountHero extends StatelessWidget {
  const _AccountHero({required this.user});

  final UserProfile user;

  Future<void> _edit(BuildContext context) async {
    final profile = context.read<ProfileCubit>();
    final updated = await Navigator.of(context).push<UserProfile>(
      MaterialPageRoute(
        builder:
            (_) => BlocProvider(
              create: (_) => getIt<EditProfileCubit>(),
              child: EditProfileScreen(userData: user),
            ),
      ),
    );
    if (updated != null && !profile.isClosed) {
      profile.applyUpdatedProfile(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final name = user.username?.trim();
    final email = user.email?.trim();

    return _AccountCard(
      child: Column(
        children: [
          Row(
            children: [
              _Avatar(user: user),
              SizedBox(width: AppSpacing.s4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name == null || name.isEmpty ? 'المستخدم' : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.titleLarge.copyWith(
                        color: palette.primaryText,
                      ),
                    ),
                    if (email != null && email.isNotEmpty)
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: TextStyles.caption.copyWith(
                          fontSize: 13.sp,
                          color: palette.gray,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.s2.w),
              OutlinedButton(
                onPressed: () => _edit(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(0, 40.h),
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  textStyle: TextStyles.labelLarge,
                ),
                child: const Text(
                  'تعديل',
                  semanticsLabel: 'تعديل الملف الشخصي',
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s4.h),
          Divider(height: 1, color: palette.border),
          SizedBox(height: AppSpacing.s3.h),
          const _StatsStrip(),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.user});

  final UserProfile user;

  static const _defaultAvatarName = 'default-avatar';
  static const _apiBase = 'https://api.hadith-shareef.com/api';

  /// The user's own photo, or null when they still have the default one.
  String? get _photoUrl {
    final url = user.avatarUrl?.trim();
    if (url == null || url.isEmpty || url.contains(_defaultAvatarName)) {
      return null;
    }
    if (url.startsWith('http')) return url;
    if (url.startsWith('/uploads/')) return '$_apiBase$url';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final initial = Text(
      _initialOf(user.username),
      style: TextStyles.sectionTitle.copyWith(
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: palette.onHeader,
      ),
    );
    final photo = _photoUrl;

    return _AvatarFrame(
      color: palette.heroBackground,
      child:
          photo == null
              ? initial
              : Image.network(
                photo,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (_, _, _) => Center(child: initial),
              ),
    );
  }

  static String _initialOf(String? name) {
    final trimmed = name?.trim() ?? '';
    return trimmed.isEmpty ? '؟' : trimmed.characters.first.toUpperCase();
  }
}

/// The 56 round avatar slot.
class _AvatarFrame extends StatelessWidget {
  const _AvatarFrame({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56.r,
      height: 56.r,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: child,
    );
  }
}

/// Saved, collections, cards and searches counts under a hairline.
class _StatsStrip extends StatelessWidget {
  const _StatsStrip();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return BlocBuilder<UserStatsCubit, UserStatsState>(
      builder: (context, state) {
        final stats = state is UserStatsLoaded ? state.stats : null;
        final items = [
          ('المحفوظات', stats?.bookmarksCount),
          ('المجموعات', stats?.collectionsCount),
          ('البطاقات', stats?.cardsCount),
          ('عمليات البحث', stats?.searchesCount),
        ];

        return IntrinsicHeight(
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: palette.border,
                  ),
                Expanded(
                  child: _Stat(
                    palette: palette,
                    label: items[i].$1,
                    value: items[i].$2,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.palette,
    required this.label,
    required this.value,
  });

  final AppPalette palette;
  final String label;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return Semantics(
      label: '$label: ${value ?? 'غير متاح'}',
      excludeSemantics: true,
      child: Column(
        children: [
          Text(
            value == null ? '–' : toArabicDigits('$value'),
            style: TextStyles.titleLarge.copyWith(
              height: 1.3,
              fontWeight: FontWeight.w700,
              color: palette.primaryText,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyles.caption.copyWith(color: palette.gray),
          ),
        ],
      ),
    );
  }
}

class _HeroLoading extends StatelessWidget {
  const _HeroLoading();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: palette.shimmerBase,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
      ),
    );

    return _AccountCard(
      child: Shimmer.fromColors(
        baseColor: palette.shimmerBase,
        highlightColor: palette.shimmerHighlight,
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 56.r,
                  height: 56.r,
                  decoration: BoxDecoration(
                    color: palette.shimmerBase,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: AppSpacing.s4.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bar(120.w, 16.h),
                    SizedBox(height: AppSpacing.s2.h),
                    bar(168.w, 12.h),
                  ],
                ),
              ],
            ),
            SizedBox(height: AppSpacing.s4.h),
            bar(double.infinity, 44.h),
          ],
        ),
      ),
    );
  }
}

class _HeroError extends StatelessWidget {
  const _HeroError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return _AccountCard(
      child: Row(
        children: [
          Icon(
            Icons.cloud_off_rounded,
            size: AppSizes.icon.r,
            color: palette.error,
          ),
          SizedBox(width: AppSpacing.s3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تعذر تحميل حسابك',
                  style: TextStyles.titleMedium.copyWith(
                    color: palette.primaryText,
                  ),
                ),
                Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.caption.copyWith(
                    fontSize: 13.sp,
                    color: palette.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.s2.w),
          AppIconButton(
            tooltip: 'إعادة المحاولة',
            icon: Icons.refresh_rounded,
            variant: AppIconButtonVariant.outlined,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
