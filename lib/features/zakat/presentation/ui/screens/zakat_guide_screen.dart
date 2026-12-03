import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_info.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_guide/zakat_guide_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/helpers/zakat_format.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/guide_section.dart';

/// The zakat guide from `/api/zakat/info`: Arabic headings over the API's
/// English text. Needs a [ZakatGuideCubit] above it.
class ZakatGuideScreen extends StatelessWidget {
  const ZakatGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'دليل الزكاة',
      subtitle: 'الشروط والنصاب والمستحقون',
      onRefresh: () => context.read<ZakatGuideCubit>().load(),
      slivers: [
        BlocBuilder<ZakatGuideCubit, ZakatGuideState>(
          builder: (context, state) {
            return switch (state) {
              ZakatGuideLoading() => UmmahLoadingSliver(
                count: 5,
                itemHeight: 120.h,
              ),
              ZakatGuideFailure(:final message) => UmmahErrorSliver(
                message: message,
                onRetry: () => context.read<ZakatGuideCubit>().load(),
              ),
              ZakatGuideLoaded(:final info) => SliverToBoxAdapter(
                child: _GuideContent(info: info),
              ),
            };
          },
        ),
      ],
    );
  }
}

class _GuideContent extends StatelessWidget {
  const _GuideContent({required this.info});

  final ZakatInfo info;

  @override
  Widget build(BuildContext context) {
    final nisab = info.nisab;
    final rates = info.rates;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GuideSection(title: 'ما الزكاة؟', text: info.definition),
        GuideSection(
          title: 'النصاب',
          items: [
            '${ZakatFormat.grams(nisab.goldGrams)} — ${nisab.goldDescription}',
            '${ZakatFormat.grams(nisab.silverGrams)} — '
                '${nisab.silverDescription}',
            if (nisab.note.isNotEmpty) nisab.note,
          ],
        ),
        GuideSection(
          title: 'مقادير الزكاة',
          items:
              [
                rates.general,
                rates.agricultureRain,
                rates.agricultureIrrigated,
              ].where((rate) => rate.isNotEmpty).toList(),
        ),
        GuideSection(title: 'شروط وجوب الزكاة', items: info.conditions),
        GuideSection(
          title: 'مستحقو الزكاة',
          items: info.eligibleRecipients,
          numbered: true,
        ),
        GuideSection(
          title: 'أموال تجب فيها الزكاة',
          items: info.zakatableAssets,
        ),
        GuideSection(
          title: 'أموال لا زكاة فيها',
          items: info.nonZakatableAssets,
        ),
        GuideSection(title: 'الحول', text: info.hawl),
        _Disclaimer(info: info),
      ],
    );
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer({required this.info});

  final ZakatInfo info;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter.w,
        AppSpacing.s6.h,
        AppSpacing.gutter.w,
        0,
      ),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.s4.r),
        decoration: AppSurfaces.sunken(palette, radius: AppRadius.lg.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.gavel_rounded,
                  color: palette.secondaryText,
                  size: 20.r,
                ),
                SizedBox(width: AppSpacing.s2.w),
                Semantics(
                  header: true,
                  child: Text(
                    'تنبيه',
                    style: TextStyles.titleSmall.copyWith(
                      color: palette.primaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.s2.h),
            Text(
              'هذه الحاسبة تقدير مبني على أقوال أهل العلم المشهورة؛ '
              'وللفتوى في حالتك الخاصة راجع أهل العلم في بلدك.',
              style: TextStyles.bodySmall.copyWith(
                color: palette.primaryText,
                height: 1.6,
              ),
            ),
            if (info.disclaimer.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Text(
                info.disclaimer,
                textDirection: TextDirection.ltr,
                style: TextStyles.bodySmall.copyWith(
                  color: palette.secondaryText,
                  height: 1.5,
                ),
              ),
            ],
            if (info.source.isNotEmpty) ...[
              SizedBox(height: AppSpacing.s2.h),
              Text(
                info.source,
                textDirection: TextDirection.ltr,
                style: TextStyles.caption.copyWith(color: palette.gray),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
