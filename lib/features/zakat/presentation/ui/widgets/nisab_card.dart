import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/nisab_thresholds.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_home/zakat_home_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/helpers/zakat_format.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/zakat_section_error.dart';

/// The gold and silver nisab in the chosen currency, from `/nisab`.
class NisabCard extends StatelessWidget {
  const NisabCard({super.key});

  @override
  Widget build(BuildContext context) {
    return UmmahSection(
      title: 'حدّ النصاب',
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: BlocSelector<
          ZakatHomeCubit,
          ZakatHomeState,
          ZakatSection<NisabThresholds>
        >(
          selector: (state) => state.nisab,
          builder: (context, section) {
            return switch (section) {
              ZakatSectionLoading() => UmmahLoadingList(
                count: 1,
                itemHeight: 170.h,
                padding: EdgeInsets.zero,
              ),
              ZakatSectionFailure(:final message) => ZakatSectionError(
                title: 'تعذّر جلب النصاب',
                message: message,
                onRetry: () => context.read<ZakatHomeCubit>().refresh(),
              ),
              ZakatSectionLoaded(:final data) => _NisabContent(nisab: data),
            };
          },
        ),
      ),
    );
  }
}

class _NisabContent extends StatelessWidget {
  const _NisabContent({required this.nisab});

  final NisabThresholds nisab;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return UmmahCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'إذا بلغ صافي مالك النصاب وحال عليه الحول وجبت فيه الزكاة',
                  style: TextStyles.bodySmall.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              UmmahChip(
                label: 'النسبة ${ZakatFormat.rate(nisab.zakatRate)}',
                icon: Icons.percent_rounded,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Threshold(
                  title: 'بالذهب',
                  threshold: nisab.gold,
                  currency: nisab.currency,
                  fromUser: nisab.pricesUsed.goldFromUser,
                  background: palette.goldSoft,
                  foreground: palette.goldInk,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _Threshold(
                  title: 'بالفضة',
                  threshold: nisab.silver,
                  currency: nisab.currency,
                  fromUser: nisab.pricesUsed.silverFromUser,
                  background: palette.primarySoft,
                  foreground: palette.purpleText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Threshold extends StatelessWidget {
  const _Threshold({
    required this.title,
    required this.threshold,
    required this.currency,
    required this.fromUser,
    required this.background,
    required this.foreground,
  });

  final String title;
  final NisabThreshold threshold;
  final String currency;
  final bool fromUser;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final value = ZakatFormat.money(threshold.monetaryValue, currency);
    return Semantics(
      label:
          'النصاب $title: ${ZakatFormat.grams(threshold.thresholdGrams)}، '
          'قيمته $value',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$title · ${ZakatFormat.grams(threshold.thresholdGrams)}',
              style: TextStyles.labelSmall.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 6.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: TextStyles.titleMedium.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'الغرام: ${ZakatFormat.money(threshold.pricePerGram, currency)}'
              '${fromUser ? ' (سعرك)' : ''}',
              maxLines: 2,
              style: TextStyles.caption.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
