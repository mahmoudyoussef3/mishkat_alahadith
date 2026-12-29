import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_random_name.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_random/asma_random_cubit.dart';
import 'package:shimmer/shimmer.dart';

/// The name of the moment, large on the header surface, with a dhikr to say
/// with it; another at a tap of refresh, the name in full at a tap.
class AsmaNameOfMomentCard extends StatelessWidget {
  const AsmaNameOfMomentCard({super.key, required this.onOpen});

  final ValueChanged<AsmaName> onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AsmaRandomCubit, AsmaRandomState>(
      builder: (context, state) {
        final cubit = context.read<AsmaRandomCubit>();
        return HeroSurface(
          onTap:
              state is AsmaRandomLoaded
                  ? () => onOpen(state.random.name)
                  : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(
                onRefresh: state is AsmaRandomLoading ? null : cubit.load,
              ),
              SizedBox(height: AppSpacing.s3.h),
              switch (state) {
                AsmaRandomLoading(previous: null) => const _NameShimmer(),
                AsmaRandomLoading(previous: final random?) => Opacity(
                  opacity: 0.45,
                  child: _NameView(random: random),
                ),
                AsmaRandomLoaded(:final random) => _NameView(random: random),
                AsmaRandomFailure(:final message) => _Failure(
                  message: message,
                  onRetry: cubit.load,
                ),
              },
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onRefresh});

  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Row(
      children: [
        Container(
          width: 36.r,
          height: 36.r,
          decoration: BoxDecoration(
            color: palette.onHeader.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.md.r),
          ),
          child: Icon(
            Icons.auto_awesome_outlined,
            size: 18.r,
            color: palette.onHeader,
          ),
        ),
        SizedBox(width: AppSpacing.s3.w),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              'اسم للتأمل',
              style: TextStyles.titleLarge.copyWith(color: palette.onHeader),
            ),
          ),
        ),
        AppIconButton(
          tooltip: 'اسم آخر',
          icon: Icons.refresh_rounded,
          variant: AppIconButtonVariant.glass,
          onPressed: onRefresh,
        ),
      ],
    );
  }
}

class _NameView extends StatelessWidget {
  const _NameView({required this.random});

  final AsmaRandomName random;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final name = random.name;
    final dhikr = random.dhikrSuggestion;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          name.arabic,
          textAlign: TextAlign.center,
          style: TextStyles.arabicTitle.copyWith(
            fontSize: 44.sp,
            height: 1.5,
            color: palette.onHeader,
          ),
        ),
        if (name.transliteration.isNotEmpty)
          Text(
            name.transliteration,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: TextStyles.titleMedium.copyWith(color: palette.onHeader),
          ),
        if (name.english.isNotEmpty)
          Text(
            name.english,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: TextStyles.bodyMedium.copyWith(color: palette.onHeaderMuted),
          ),
        if (dhikr != null) ...[
          SizedBox(height: AppSpacing.s3.h),
          Container(
            height: 1,
            color: palette.onHeaderMuted.withValues(alpha: 0.24),
          ),
          SizedBox(height: AppSpacing.s3.h),
          Row(
            children: [
              Icon(
                Icons.spa_outlined,
                size: 18.r,
                color: palette.onHeaderMuted,
              ),
              SizedBox(width: AppSpacing.s3.w),
              Expanded(
                child: Text(
                  dhikr,
                  textDirection: TextDirection.ltr,
                  style: TextStyles.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    color: palette.onHeaderMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Row(
      children: [
        Icon(
          Icons.cloud_off_outlined,
          size: 20.r,
          color: palette.onHeaderMuted,
        ),
        SizedBox(width: AppSpacing.s3.w),
        Expanded(
          child: Text(
            message,
            style: TextStyles.bodyMedium.copyWith(
              fontSize: 13.sp,
              color: palette.onHeaderMuted,
            ),
          ),
        ),
        TextButton(
          onPressed: onRetry,
          child: Text(
            'إعادة المحاولة',
            style: TextStyles.actionLabel.copyWith(color: palette.onHeader),
          ),
        ),
      ],
    );
  }
}

class _NameShimmer extends StatelessWidget {
  const _NameShimmer();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      margin: EdgeInsets.only(bottom: AppSpacing.s3.h),
      decoration: BoxDecoration(
        color: palette.onHeader.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
      ),
    );
    return Semantics(
      label: 'جارٍ التحميل',
      child: Shimmer.fromColors(
        baseColor: palette.onHeader.withValues(alpha: 0.1),
        highlightColor: palette.onHeader.withValues(alpha: 0.28),
        child: Column(
          children: [bar(140.w, 44.h), bar(110.w, 16.h), bar(160.w, 14.h)],
        ),
      ),
    );
  }
}
