import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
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
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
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
      showImage: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.trending_up_rounded, color: palette.goldBright),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'أسعار الذهب والفضة اليوم',
                  style: TextStyles.titleSmall.copyWith(
                    color: ColorsManager.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                ZakatCurrencyNames.name(currency),
                style: TextStyles.caption.copyWith(
                  color: ColorsManager.white.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: _Figure(
                  label: 'غرام الذهب',
                  value: ZakatFormat.money(prices.goldPricePerGram, currency),
                  accent: palette.goldBright,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _Figure(
                  label: 'غرام الفضة',
                  value: ZakatFormat.money(prices.silverPricePerGram, currency),
                  accent: ColorsManager.white,
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Divider(
              height: 1,
              color: ColorsManager.white.withValues(alpha: 0.14),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _Figure(
                  label:
                      'نصاب الذهب (${ZakatFormat.grams(prices.nisabGoldGrams)})',
                  value: ZakatFormat.money(prices.nisabGoldValue, currency),
                  accent: palette.goldBright,
                  small: true,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _Figure(
                  label:
                      'نصاب الفضة (${ZakatFormat.grams(prices.nisabSilverGrams)})',
                  value: ZakatFormat.money(prices.nisabSilverValue, currency),
                  accent: ColorsManager.white,
                  small: true,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (asOf != null)
            Text(
              'آخر تحديث: ${ZakatFormat.asOf(asOf)}',
              style: TextStyles.caption.copyWith(
                color: ColorsManager.white.withValues(alpha: 0.72),
              ),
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
  const _Figure({
    required this.label,
    required this.value,
    required this.accent,
    this.small = false,
  });

  final String label;
  final String value;
  final Color accent;
  final bool small;

  @override
  Widget build(BuildContext context) {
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
            style: TextStyles.caption.copyWith(
              color: ColorsManager.white.withValues(alpha: 0.72),
            ),
          ),
          SizedBox(height: 2.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: (small ? TextStyles.titleSmall : TextStyles.titleLarge)
                  .copyWith(color: accent, fontWeight: FontWeight.w800),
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
      margin: EdgeInsets.only(top: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: palette.goldBright.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 18.r,
            color: palette.goldBright,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyles.caption.copyWith(color: ColorsManager.white),
            ),
          ),
        ],
      ),
    );
  }
}
