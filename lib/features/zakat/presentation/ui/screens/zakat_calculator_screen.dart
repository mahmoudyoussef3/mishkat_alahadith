import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/segmented_tabs.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_form.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_calculator/zakat_calculator_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/helpers/zakat_format.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/helpers/zakat_labels.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/amount_field.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/zakat_result_card.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/zakat_section_error.dart';

/// The calculator of zakat on wealth. Needs a [ZakatCalculatorCubit] above
/// it.
class ZakatCalculatorScreen extends StatefulWidget {
  const ZakatCalculatorScreen({super.key});

  @override
  State<ZakatCalculatorScreen> createState() => _ZakatCalculatorScreenState();
}

class _ZakatCalculatorScreenState extends State<ZakatCalculatorScreen> {
  final Map<ZakatField, TextEditingController> _controllers = {
    for (final field in ZakatField.values) field: TextEditingController(),
  };
  final ValueNotifier<NisabStandard> _standard = ValueNotifier(
    NisabStandard.gold,
  );
  final GlobalKey _resultKey = GlobalKey();

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _standard.dispose();
    super.dispose();
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    context.read<ZakatCalculatorCubit>().calculate(
      amounts: {
        for (final MapEntry(:key, :value) in _controllers.entries)
          key: value.text,
      },
      nisabStandard: _standard.value,
    );
  }

  void _showResult() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _resultKey.currentContext;
      if (target == null || !target.mounted) return;
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _field(ZakatField field, {bool last = false}) => _CalculatorField(
    field: field,
    controller: _controllers[field]!,
    textInputAction: last ? TextInputAction.done : TextInputAction.next,
  );

  @override
  Widget build(BuildContext context) {
    return BlocListener<ZakatCalculatorCubit, ZakatCalculatorState>(
      listenWhen:
          (_, current) =>
              current is ZakatCalculatorSuccess ||
              current is ZakatCalculatorFailure,
      listener: (_, _) => _showResult(),
      child: UmmahScreen(
        title: 'حاسبة زكاة المال',
        subtitle: 'تقدير الزكاة الواجبة على أموالك',
        slivers: [
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            sliver: SliverList.list(
              children: [
                SizedBox(height: 16.h),
                const _Intro(),
                const _FormHeading('الأموال والاستثمارات'),
                _field(ZakatField.cash),
                _field(ZakatField.stocks),
                _field(ZakatField.businessGoods),
                _field(ZakatField.otherInvestments),
                const _FormHeading('الذهب والفضة'),
                _field(ZakatField.goldGrams),
                _field(ZakatField.silverGrams),
                const _FormHeading('الديون'),
                _field(ZakatField.liabilities, last: true),
                const _FormHeading('معيار النصاب'),
                _StandardToggle(standard: _standard),
                SizedBox(height: 8.h),
                _PriceOverrides(
                  gold: _field(ZakatField.goldPrice),
                  silver: _field(ZakatField.silverPrice, last: true),
                ),
                SizedBox(height: 8.h),
                const _NoAssetsMessage(),
                _CalculateButton(onPressed: _calculate),
                SizedBox(height: 16.h),
                KeyedSubtree(
                  key: _resultKey,
                  child: _CalculatorResult(onRetry: _calculate),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return UmmahCard(
      child: Text(
        'أدخل ما تملكه من أموال مضى عليها حول قمري كامل، واترك الحقل فارغاً '
        'إن لم يكن لديك منه شيء. تُملأ أسعار الذهب والفضة تلقائياً بسعر '
        'السوق الحالي.',
        style: TextStyles.bodySmall.copyWith(
          color: palette.secondaryText,
          height: 1.7,
        ),
      ),
    );
  }
}

class _FormHeading extends StatelessWidget {
  const _FormHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.s6.h, bottom: AppSpacing.s3.h),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: TextStyles.sectionTitle.copyWith(color: palette.primaryText),
        ),
      ),
    );
  }
}

/// An amount box showing the cubit's verdict on it and the right unit.
class _CalculatorField extends StatelessWidget {
  const _CalculatorField({
    required this.field,
    required this.controller,
    required this.textInputAction,
  });

  final ZakatField field;
  final TextEditingController controller;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      ZakatCalculatorCubit,
      ZakatCalculatorState,
      (String, String?)
    >(
      selector: (state) {
        final error = state.errorOf(field);
        return (
          state.currency,
          error == null ? null : ZakatLabels.amountError(error),
        );
      },
      builder: (context, selection) {
        final (currency, errorText) = selection;
        return AmountField(
          controller: controller,
          label: ZakatLabels.field(field),
          hint: ZakatLabels.hint(field),
          unit: switch (field) {
            ZakatField.goldGrams || ZakatField.silverGrams => 'غرام',
            _ => ZakatCurrencyNames.unit(currency),
          },
          errorText: errorText,
          textInputAction: textInputAction,
        );
      },
    );
  }
}

class _StandardToggle extends StatelessWidget {
  const _StandardToggle({required this.standard});

  final ValueNotifier<NisabStandard> standard;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder<NisabStandard>(
          valueListenable: standard,
          builder:
              (context, value, _) => SegmentedTabs(
                labels: const ['بالذهب (٨٥ غرام)', 'بالفضة (٥٩٥ غرام)'],
                selectedIndex: value.index,
                onChanged:
                    (index) => standard.value = NisabStandard.values[index],
              ),
        ),
        SizedBox(height: 6.h),
        Text(
          'نصاب الفضة أقل قيمة فتجب به الزكاة على عدد أكبر من الناس، '
          'وللعلماء في المسألة أقوال؛ فاسأل أهل العلم في بلدك.',
          style: TextStyles.caption.copyWith(color: palette.secondaryText),
        ),
      ],
    );
  }
}

class _PriceOverrides extends StatelessWidget {
  const _PriceOverrides({required this.gold, required this.silver});

  final Widget gold;
  final Widget silver;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.only(top: 4.h),
        leading: Icon(Icons.tune_rounded, color: palette.purpleText),
        title: Text(
          'استخدام أسعار مخصصة',
          style: TextStyles.titleSmall.copyWith(
            color: palette.primaryText,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          'إن كان سعر الصاغة عندك مختلفاً عن سعر السوق',
          style: TextStyles.caption.copyWith(color: palette.secondaryText),
        ),
        children: [gold, silver],
      ),
    );
  }
}

class _NoAssetsMessage extends StatelessWidget {
  const _NoAssetsMessage();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return BlocSelector<ZakatCalculatorCubit, ZakatCalculatorState, bool>(
      selector: (state) => state is ZakatCalculatorInvalid && state.noAssets,
      builder: (context, noAssets) {
        if (!noAssets) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.s3.h),
          child: Semantics(
            liveRegion: true,
            child: Text(
              'أدخل مبلغاً واحداً على الأقل من أموالك لحساب الزكاة.',
              style: TextStyles.bodySmall.copyWith(color: palette.error),
            ),
          ),
        );
      },
    );
  }
}

class _CalculateButton extends StatelessWidget {
  const _CalculateButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return BlocSelector<ZakatCalculatorCubit, ZakatCalculatorState, bool>(
      selector: (state) => state is ZakatCalculatorLoading,
      builder: (context, loading) {
        return SizedBox(
          height: AppSizes.button.h,
          child: FilledButton.icon(
            onPressed: loading ? null : onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: palette.primaryPurple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md.r),
              ),
            ),
            icon:
                loading
                    ? SizedBox.square(
                      dimension: 20.r,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: palette.purpleText,
                      ),
                    )
                    : const Icon(Icons.calculate_outlined),
            label: Text(
              loading ? 'جارٍ الحساب…' : 'احسب الزكاة',
              style: TextStyles.buttonText,
            ),
          ),
        );
      },
    );
  }
}

class _CalculatorResult extends StatelessWidget {
  const _CalculatorResult({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ZakatCalculatorCubit, ZakatCalculatorState>(
      buildWhen:
          (_, current) =>
              current is ZakatCalculatorSuccess ||
              current is ZakatCalculatorFailure ||
              current is ZakatCalculatorIdle ||
              current is ZakatCalculatorInvalid,
      builder: (context, state) {
        return switch (state) {
          ZakatCalculatorSuccess(:final result, :final currency) =>
            ZakatResultCard(result: result, currency: currency),
          ZakatCalculatorFailure(:final message) => ZakatSectionError(
            title: 'تعذّر الحساب',
            message: message,
            onRetry: onRetry,
          ),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }
}
