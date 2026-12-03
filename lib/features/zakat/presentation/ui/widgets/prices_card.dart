import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/metal_prices.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_home/zakat_home_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/helpers/zakat_format.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/zakat_section_error.dart';

/// Today's gold and silver prices per gram and the nisab values they make.
class PricesCard extends StatelessWidget {
  const PricesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter.w,
        AppSpacing.s4.h,
        AppSpacing.gutter.w,
        0,
      ),
      child: BlocSelector<
        ZakatHomeCubit,
        ZakatHomeState,
        ZakatSection<MetalPrices>
      >(
        selector: (state) => state.prices,
        builder: (context, section) {
          return switch (section) {
            ZakatSectionLoading() => UmmahLoadingList(
              count: 1,
              itemHeight: 230.h,
              padding: EdgeInsets.zero,
            ),
            ZakatSectionFailure(:final message) => ZakatSectionError(
              title: 'تعذّر جلب أسعار الذهب والفضة',
              message: message,
              onRetry: () => context.read<ZakatHomeCubit>().refresh(),
            ),
            ZakatSectionLoaded(:final data) => _PricesContent(prices: data),
          };
        },
      ),
    );
  }
}

class _PricesContent extends StatelessWidget {
  const _PricesContent({required this.prices});

  final MetalPrices prices;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final asOf = prices.asOf;
    final currency = prices.currency;
    return HeroSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.trending_up_rounded,
                size: AppSizes.icon.r,
                color: palette.onHeaderMuted,
              ),
              SizedBox(width: AppSpacing.s2.w),
              Expanded(
                child: Text(
                  'أسعار الذهب والفضة اليوم',
                  style: TextStyles.titleSmall.copyWith(
                    color: palette.onHeader,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                ZakatCurrencyNames.name(currency),
                style: TextStyles.caption.copyWith(
                  color: palette.onHeaderMuted,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s4.h),
          Row(
            children: [
              Expanded(
                child: _Figure(
                  label: 'غرام الذهب',
                  value: ZakatFormat.money(prices.goldPricePerGram, currency),
                ),
              ),
              SizedBox(width: AppSpacing.s3.w),
              Expanded(
                child: _Figure(
                  label: 'غرام الفضة',
                  value: ZakatFormat.money(prices.silverPricePerGram, currency),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.s3.h),
            child: Divider(
              height: 1,
              color: palette.onHeader.withValues(alpha: 0.24),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _Figure(
                  label:
                      'نصاب الذهب (${ZakatFormat.grams(prices.nisabGoldGrams)})',
                  value: ZakatFormat.money(prices.nisabGoldValue, currency),
                  small: true,
                ),
              ),
              SizedBox(width: AppSpacing.s3.w),
              Expanded(
                child: _Figure(
                  label:
                      'نصاب الفضة (${ZakatFormat.grams(prices.nisabSilverGrams)})',
                  value: ZakatFormat.money(prices.nisabSilverValue, currency),
                  small: true,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s3.h),
          if (asOf != null)
            Text(
              'آخر تحديث: ${ZakatFormat.asOf(asOf)}',
              style: TextStyles.caption.copyWith(color: palette.onHeaderMuted),
            ),
          if (prices.isFallback)
            const _Warning(
              'هذه أسعار احتياطية لتعذّر جلب الأسعار المباشرة، وقد لا تكون محدّثة.',
            ),
          if (!prices.currencySupported)
            _Warning(
              'العملة ${prices.requestedCurrency} غير مدعومة، فالأسعار معروضة '
              'بـ${ZakatCurrencyNames.name(currency)}.',
            ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.small = false});

  final String label;
  final String value;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyles.caption.copyWith(color: palette.onHeaderMuted),
          ),
          SizedBox(height: 2.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: (small ? TextStyles.titleSmall : TextStyles.titleLarge)
                  .copyWith(
                    color: palette.onHeader,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      margin: EdgeInsets.only(top: AppSpacing.s3.h),
      padding: EdgeInsets.all(AppSpacing.s3.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        border: Border.all(color: palette.onHeader.withValues(alpha: 0.24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 18.r,
            color: palette.onHeaderMuted,
          ),
          SizedBox(width: AppSpacing.s2.w),
          Expanded(
            child: Text(
              text,
              style: TextStyles.caption.copyWith(color: palette.onHeader),
            ),
          ),
        ],
      ),
    );
  }
}
