import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/random_name/random_name_cubit.dart';

/// The featured name on the names home: suggested at random for a boy, a
/// girl or either, with a button for another.
class RandomNameHero extends StatelessWidget {
  const RandomNameHero({super.key, required this.onOpen});

  /// Opens the name shown in full.
  final ValueChanged<IslamicName> onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
      child: HeroSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _HeroHeader(),
            SizedBox(height: 10.h),
            const _HeroGenderToggle(),
            SizedBox(height: 14.h),
            _HeroBody(onOpen: onOpen),
          ],
        ),
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Row(
      children: [
        Icon(Icons.auto_awesome_rounded, color: palette.goldBright, size: 20.r),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            'اسم مقترح',
            style: TextStyles.titleSmall.copyWith(
              color: ColorsManager.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        AppIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'اقترح اسماً آخر',
          variant: AppIconButtonVariant.glass,
          size: 38.r,
          onPressed: () => context.read<RandomNameCubit>().load(),
        ),
      ],
    );
  }
}

class _HeroGenderToggle extends StatelessWidget {
  const _HeroGenderToggle();

  static const _options = <(NameGender?, String)>[
    (null, 'الكل'),
    (NameGender.male, 'ولد'),
    (NameGender.female, 'بنت'),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocSelector<RandomNameCubit, RandomNameState, NameGender?>(
      selector: (state) => state.gender,
      builder: (context, gender) {
        return Wrap(
          spacing: 8.w,
          children: [
            for (final (value, label) in _options)
              _GlassChoice(
                label: label,
                selected: value == gender,
                onTap: () => context.read<RandomNameCubit>().setGender(value),
              ),
          ],
        );
      },
    );
  }
}

class _GlassChoice extends StatelessWidget {
  const _GlassChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color:
            selected
                ? palette.goldBright
                : ColorsManager.white.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
            child: Text(
              label,
              style: TextStyles.chipLabel.copyWith(
                color: selected ? palette.onGoldBright : ColorsManager.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroBody extends StatelessWidget {
  const _HeroBody({required this.onOpen});

  final ValueChanged<IslamicName> onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RandomNameCubit, RandomNameState>(
      builder: (context, state) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: switch (state) {
            RandomNameLoaded(:final name) => _HeroName(
              key: ValueKey(name.id),
              name: name,
              onTap: () => onOpen(name),
            ),
            RandomNameLoading(previous: final name?) => Opacity(
              key: ValueKey('loading-${name.id}'),
              opacity: 0.5,
              child: _HeroName(name: name),
            ),
            RandomNameLoading() => const _HeroPlaceholder(),
            RandomNameFailure(:final message) => _HeroFailure(
              message: message,
              onRetry: () => context.read<RandomNameCubit>().load(),
            ),
          },
        );
      },
    );
  }
}

class _HeroName extends StatelessWidget {
  const _HeroName({super.key, required this.name, this.onTap});

  final IslamicName name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      button: onTap != null,
      label: '${name.arabic}، ${name.name}، ${name.meaning}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.arabic,
                style: TextStyle(
                  fontFamily: 'Almarai',
                  fontSize: 38.sp,
                  height: 1.5,
                  fontWeight: FontWeight.w800,
                  color: ColorsManager.white,
                ),
              ),
              Text(
                name.name,
                textDirection: TextDirection.ltr,
                style: TextStyles.titleMedium.copyWith(
                  color: palette.goldBright,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                name.meaning,
                textDirection: TextDirection.ltr,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.bodyMedium.copyWith(
                  color: ColorsManager.white.withValues(alpha: 0.8),
                ),
              ),
              if (onTap != null) ...[
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Text(
                      'عرض التفاصيل',
                      style: TextStyles.actionLabel.copyWith(
                        color: palette.goldBright,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: palette.goldBright,
                      size: 20.r,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPlaceholder extends StatelessWidget {
  const _HeroPlaceholder();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120.h,
      child: Center(
        child: Semantics(
          label: 'جارٍ التحميل',
          child: SizedBox.square(
            dimension: 26.r,
            child: const CircularProgressIndicator(
              strokeWidth: 2.4,
              color: ColorsManager.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroFailure extends StatelessWidget {
  const _HeroFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return SizedBox(
      height: 120.h,
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyles.bodySmall.copyWith(
              color: ColorsManager.white.withValues(alpha: 0.85),
            ),
          ),
          TextButton.icon(
            onPressed: onRetry,
            icon: Icon(Icons.refresh_rounded, color: palette.goldBright),
            label: Text(
              'إعادة المحاولة',
              style: TextStyles.actionLabel.copyWith(color: palette.goldBright),
            ),
          ),
        ],
      ),
    );
  }
}
