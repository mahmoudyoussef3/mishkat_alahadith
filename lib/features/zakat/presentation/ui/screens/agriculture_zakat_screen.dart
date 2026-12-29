import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/segmented_tabs.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/agriculture_zakat.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/agriculture_zakat/agriculture_zakat_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/helpers/zakat_format.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/helpers/zakat_labels.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/amount_field.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/zakat_due_banner.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/zakat_info_row.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/zakat_section_error.dart';

/// The zakat due on a harvest (Ushr). Needs an [AgricultureZakatCubit]
/// above it.
class AgricultureZakatScreen extends StatefulWidget {
  const AgricultureZakatScreen({super.key});

  @override
  State<AgricultureZakatScreen> createState() => _AgricultureZakatScreenState();
}

class _AgricultureZakatScreenState extends State<AgricultureZakatScreen> {
  final TextEditingController _value = TextEditingController();
  final ValueNotifier<WaterSource> _waterSource = ValueNotifier(
    WaterSource.rain,
  );

  @override
  void dispose() {
    _value.dispose();
    _waterSource.dispose();
    super.dispose();
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    context.read<AgricultureZakatCubit>().calculate(
      value: _value.text,
      waterSource: _waterSource.value,
    );
  }

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'زكاة الزروع والثمار',
      subtitle: 'العُشر ونصف العُشر',
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: SliverList.list(
            children: [
              SizedBox(height: 16.h),
              const _Intro(),
              SizedBox(height: 16.h),
              _ValueField(controller: _value),
              _WaterSourceToggle(waterSource: _waterSource),
              SizedBox(height: AppSpacing.s6.h),
              _CalculateButton(onPressed: _calculate),
              SizedBox(height: 16.h),
              _AgricultureResult(onRetry: _calculate),
            ],
          ),
        ),
      ],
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
        'تجب زكاة الزروع والثمار يوم الحصاد ولا يُشترط لها حول: العُشر (١٠٪) '
        'فيما سُقي بالمطر أو الأنهار والعيون، ونصف العُشر (٥٪) فيما سُقي '
        'بكلفة كالآلات والري.',
        style: TextStyles.bodySmall.copyWith(
          color: palette.secondaryText,
          height: 1.7,
        ),
      ),
    );
  }
}

class _ValueField extends StatelessWidget {
  const _ValueField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      AgricultureZakatCubit,
      AgricultureZakatState,
      (String, String?)
    >(
      selector:
          (state) => (
            state.currency,
            switch (state) {
              AgricultureZakatInvalid(:final error) => ZakatLabels.amountError(
                error,
              ),
              _ => null,
            },
          ),
      builder: (context, selection) {
        final (currency, errorText) = selection;
        return AmountField(
          controller: controller,
          label: 'قيمة المحصول',
          hint: 'القيمة السوقية للمحصول عند الحصاد',
          unit: ZakatCurrencyNames.unit(currency),
          errorText: errorText,
          textInputAction: TextInputAction.done,
        );
      },
    );
  }
}

class _WaterSourceToggle extends StatelessWidget {
  const _WaterSourceToggle({required this.waterSource});

  final ValueNotifier<WaterSource> waterSource;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'طريقة السقي',
          style: TextStyles.titleSmall.copyWith(
            color: palette.primaryText,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 8.h),
        ValueListenableBuilder<WaterSource>(
          valueListenable: waterSource,
          builder:
              (context, value, _) => SegmentedTabs(
                labels: const ['مطر أو أنهار (١٠٪)', 'ري بكلفة (٥٪)'],
                selectedIndex: value.index,
                onChanged:
                    (index) => waterSource.value = WaterSource.values[index],
              ),
        ),
      ],
    );
  }
}

class _CalculateButton extends StatelessWidget {
  const _CalculateButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return BlocSelector<AgricultureZakatCubit, AgricultureZakatState, bool>(
      selector: (state) => state is AgricultureZakatLoading,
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
                    : const Icon(Icons.grass_outlined),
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

class _AgricultureResult extends StatelessWidget {
  const _AgricultureResult({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgricultureZakatCubit, AgricultureZakatState>(
      buildWhen: (_, current) => current is! AgricultureZakatLoading,
      builder: (context, state) {
        return switch (state) {
          AgricultureZakatSuccess(:final result, :final currency) =>
            _ResultContent(result: result, currency: currency),
          AgricultureZakatFailure(:final message) => ZakatSectionError(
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

class _ResultContent extends StatelessWidget {
  const _ResultContent({required this.result, required this.currency});

  final AgricultureZakat result;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ZakatDueBanner(
          caption: 'زكاة المحصول',
          amount: ZakatFormat.money(result.zakatDue, currency),
          tint: UmmahTint.emerald,
        ),
        SizedBox(height: 12.h),
        UmmahCard(
          child: Column(
            children: [
              ZakatInfoRow(
                label: 'قيمة المحصول',
                value: ZakatFormat.money(result.value, currency),
              ),
              ZakatInfoRow(
                label: 'طريقة السقي',
                value: switch (result.waterSource) {
                  WaterSource.rain => 'مطر أو أنهار',
                  WaterSource.irrigation => 'ري بكلفة',
                },
              ),
              ZakatInfoRow(
                label: 'النسبة',
                value: ZakatFormat.rate(result.rate),
                emphasized: true,
              ),
            ],
          ),
        ),
        if (result.note.isNotEmpty) ZakatApiNote(text: result.note),
      ],
    );
  }
}
