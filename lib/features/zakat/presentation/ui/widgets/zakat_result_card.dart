import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/prices_used.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/helpers/zakat_format.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/zakat_due_banner.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/zakat_info_row.dart';

/// The outcome of the wealth calculator: the amount due, whether the
/// wealth reached the nisab, the breakdown and the prices used.
class ZakatResultCard extends StatelessWidget {
  const ZakatResultCard({
    super.key,
    required this.result,
    required this.currency,
  });

  final ZakatCalculation result;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final pricesUsed = result.pricesUsed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ZakatDueBanner(
          caption: 'الزكاة الواجبة',
          amount: ZakatFormat.money(result.zakatDue, currency),
          badge: result.aboveNisab ? 'بلغ النصاب' : 'لم يبلغ النصاب',
          badgeIsPositive: result.aboveNisab,
        ),
        SizedBox(height: 12.h),
        _Breakdown(result: result, currency: currency),
        if (pricesUsed != null) ...[
          SizedBox(height: 12.h),
          _PricesUsedCard(prices: pricesUsed, currency: currency),
        ],
        if (result.note.isNotEmpty) ZakatApiNote(text: result.note),
        for (final warning in result.warnings)
          ZakatApiNote(text: warning, warning: true),
      ],
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.result, required this.currency});

  final ZakatCalculation result;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final b = result.breakdown;
    String money(double amount) => ZakatFormat.money(amount, currency);
    return UmmahCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardTitle('تفاصيل الحساب'),
          if (b.cash > 0) ZakatInfoRow(label: 'النقود', value: money(b.cash)),
          if (b.goldValue > 0)
            ZakatInfoRow(label: 'قيمة الذهب', value: money(b.goldValue)),
          if (b.silverValue > 0)
            ZakatInfoRow(label: 'قيمة الفضة', value: money(b.silverValue)),
          if (b.stocks > 0)
            ZakatInfoRow(label: 'الأسهم', value: money(b.stocks)),
          if (b.businessGoods > 0)
            ZakatInfoRow(label: 'عروض التجارة', value: money(b.businessGoods)),
          if (b.otherInvestments > 0)
            ZakatInfoRow(
              label: 'استثمارات أخرى',
              value: money(b.otherInvestments),
            ),
          ZakatInfoRow(label: 'إجمالي الأموال', value: money(b.grossWealth)),
          if (b.liabilities > 0)
            ZakatInfoRow(label: 'الديون', value: '− ${money(b.liabilities)}'),
          const Divider(),
          ZakatInfoRow(
            label: 'صافي المال الزكوي',
            value: money(b.netZakatableWealth),
            emphasized: true,
          ),
          ZakatInfoRow(
            label: switch (result.nisabStandard) {
              NisabStandard.gold => 'النصاب (بالذهب)',
              NisabStandard.silver => 'النصاب (بالفضة)',
            },
            value: money(result.nisabValue),
          ),
          ZakatInfoRow(label: 'النسبة', value: ZakatFormat.rate(result.rate)),
        ],
      ),
    );
  }
}

class _PricesUsedCard extends StatelessWidget {
  const _PricesUsedCard({required this.prices, required this.currency});

  final PricesUsed prices;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final asOf = prices.asOf;
    final unit = prices.currency.isEmpty ? currency : prices.currency;
    String source(bool fromUser) => fromUser ? 'سعرك' : 'سعر السوق';
    return UmmahCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardTitle('الأسعار المستخدمة'),
          ZakatInfoRow(
            label: 'غرام الذهب (${source(prices.goldFromUser)})',
            value: ZakatFormat.money(prices.goldPricePerGram, unit),
          ),
          ZakatInfoRow(
            label: 'غرام الفضة (${source(prices.silverFromUser)})',
            value: ZakatFormat.money(prices.silverPricePerGram, unit),
          ),
          if (asOf != null)
            ZakatInfoRow(label: 'وقت السعر', value: ZakatFormat.asOf(asOf)),
          if (prices.isFallback)
            const ZakatApiNote(
              text: 'استُخدمت أسعار احتياطية لتعذّر جلب الأسعار المباشرة.',
              warning: true,
              fromApi: false,
            ),
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: TextStyles.titleSmall.copyWith(
            color: palette.primaryText,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
