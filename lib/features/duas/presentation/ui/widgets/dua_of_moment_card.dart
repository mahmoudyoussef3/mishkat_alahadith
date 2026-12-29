import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_detail.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/random_dua/random_dua_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/helpers/dua_category_style.dart';
import 'package:shimmer/shimmer.dart';

/// The dua of the moment, on the header surface: another at a tap of refresh,
/// the whole dua at a tap of the card.
class DuaOfMomentCard extends StatelessWidget {
  const DuaOfMomentCard({super.key, required this.onOpen});

  final ValueChanged<DuaDetail> onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RandomDuaCubit, RandomDuaState>(
      builder: (context, state) {
        final cubit = context.read<RandomDuaCubit>();
        final shown = switch (state) {
          RandomDuaLoaded(:final detail) => detail,
          RandomDuaLoading(:final previous) => previous,
          RandomDuaFailure() => null,
        };
        final loading = state is RandomDuaLoading;
        return HeroSurface(
          onTap: state is RandomDuaLoaded ? () => onOpen(state.detail) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(detail: shown, onRefresh: loading ? null : cubit.load),
              SizedBox(height: AppSpacing.s4.h),
              switch (state) {
                RandomDuaLoading(previous: null) => const _HeroShimmer(),
                RandomDuaLoading(previous: final detail?) => Opacity(
                  opacity: 0.45,
                  child: _DuaPreview(detail: detail),
                ),
                RandomDuaLoaded(:final detail) => _DuaPreview(detail: detail),
                RandomDuaFailure(:final message) => _HeroFailure(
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
  const _Header({required this.detail, required this.onRefresh});

  final DuaDetail? detail;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final detail = this.detail;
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'دعاء اللحظة',
                  style: TextStyles.titleLarge.copyWith(
                    color: palette.onHeader,
                  ),
                ),
              ),
              if (detail != null)
                Text(
                  DuaCategoryStyle.of(
                    detail.category.id,
                    fallbackName: detail.category.name,
                  ).title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.caption.copyWith(
                    color: palette.onHeaderMuted,
                  ),
                ),
            ],
          ),
        ),
        AppIconButton(
          tooltip: 'دعاء آخر',
          icon: Icons.refresh_rounded,
          variant: AppIconButtonVariant.glass,
          onPressed: onRefresh,
        ),
      ],
    );
  }
}

class _DuaPreview extends StatelessWidget {
  const _DuaPreview({required this.detail});

  final DuaDetail detail;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final dua = detail.dua;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          dua.arabic,
          textAlign: TextAlign.center,
          maxLines: 5,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.readingMedium.copyWith(color: palette.onHeader),
        ),
        SizedBox(height: AppSpacing.s2.h),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'اقرأ الدعاء',
                style: TextStyles.actionLabel.copyWith(color: palette.onHeader),
              ),
              SizedBox(width: AppSpacing.s1.w),
              Icon(
                Icons.arrow_forward_rounded,
                size: 16.r,
                color: palette.onHeader,
              ),
            ],
          ),
        ),
      ],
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

class _HeroShimmer extends StatelessWidget {
  const _HeroShimmer();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    Widget line(double inset) => Container(
      height: 14.h,
      margin: EdgeInsets.fromLTRB(inset, 0, inset, AppSpacing.s3.h),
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
        child: Column(children: [line(0), line(24.w), line(64.w)]),
      ),
    );
  }
}
