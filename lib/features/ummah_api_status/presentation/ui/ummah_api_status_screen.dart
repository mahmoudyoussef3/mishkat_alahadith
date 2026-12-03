import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

import '../../domain/entities/ummah_api_status.dart';
import '../logic/ummah_api_status_cubit.dart';

/// Where the Islamic tools' data comes from: UmmahAPI's health
/// (`GET /api/health`), its rate limits (`GET /api/limits`), and — when the
/// build carries an API key — the app's usage (`GET /api/usage`).
///
/// Expects [UmmahApiStatusCubit] from its route.
class UmmahApiStatusScreen extends StatelessWidget {
  const UmmahApiStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<UmmahApiStatusCubit>();
    return UmmahScreen(
      title: 'مصدر البيانات',
      subtitle: 'UmmahAPI · صدقة جارية للأمة',
      onRefresh: cubit.load,
      slivers: [
        BlocBuilder<UmmahApiStatusCubit, UmmahApiStatusState>(
          builder:
              (context, state) => switch (state) {
                UmmahApiStatusLoading() => const UmmahLoadingSliver(count: 3),
                UmmahApiStatusFailure(:final message) => UmmahErrorSliver(
                  message: message,
                  onRetry: cubit.load,
                ),
                UmmahApiStatusLoaded(:final status) => SliverPadding(
                  padding: EdgeInsets.all(AppSpacing.gutter.r),
                  sliver: SliverList.list(
                    children: [
                      _HealthCard(health: status.health),
                      SizedBox(height: AppSpacing.s3.h),
                      _LimitsCard(limits: status.limits),
                      SizedBox(height: AppSpacing.s3.h),
                      _UsageCard(status: status),
                    ],
                  ),
                ),
              },
        ),
      ],
    );
  }
}

const ArabicNoun _service = ArabicNoun(
  singular: 'خدمة',
  dual: 'خدمتان',
  plural: 'خدمات',
  accusative: 'خدمة',
);

const ArabicNoun _request = ArabicNoun(
  singular: 'طلب',
  dual: 'طلبان',
  plural: 'طلبات',
  accusative: 'طلباً',
);

class _HealthCard extends StatelessWidget {
  const _HealthCard({required this.health});

  final UmmahApiHealth health;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final color = health.healthy ? palette.success : palette.error;
    return UmmahCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                health.healthy
                    ? Icons.check_circle_outline_rounded
                    : Icons.error_outline_rounded,
                color: color,
              ),
              SizedBox(width: AppSpacing.s2.w),
              Text(
                health.healthy
                    ? 'الخدمة تعمل بشكل طبيعي'
                    : 'الخدمة متعثرة حالياً',
                style: TextStyles.titleMedium.copyWith(
                  color: palette.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s3.h),
          Wrap(
            spacing: AppSpacing.s2.w,
            runSpacing: AppSpacing.s2.h,
            children: [
              if (health.version.isNotEmpty)
                UmmahChip(label: 'الإصدار ${health.version}'),
              UmmahChip(label: arabicCount(health.services.length, _service)),
              for (final service in health.services)
                UmmahChip(
                  label: service,
                  background: palette.lightGray,
                  foreground: palette.secondaryText,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LimitsCard extends StatelessWidget {
  const _LimitsCard({required this.limits});

  final UmmahApiLimits limits;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    String tier(RateLimitTier t) =>
        '${toArabicDigits('${t.maxRequests}')} طلب / ${toArabicDigits('${t.windowMinutes}')} دقيقة';
    final rows = [
      ('الطلبات العامة (دون مفتاح)', tier(limits.anonymousGeneral)),
      (
        'حسابات المواقيت والقبلة (دون مفتاح)',
        tier(limits.anonymousCalculations),
      ),
      ('الطلبات العامة (بمفتاح)', tier(limits.keyedGeneral)),
      ('حسابات المواقيت والقبلة (بمفتاح)', tier(limits.keyedCalculations)),
    ];
    return UmmahCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'حدود الاستخدام',
            style: TextStyles.titleMedium.copyWith(
              color: palette.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppSpacing.s2.h),
          for (final (label, value) in rows)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s1.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyles.bodySmall.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyles.labelLarge.copyWith(
                      color: palette.primaryText,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _UsageCard extends StatelessWidget {
  const _UsageCard({required this.status});

  final UmmahApiStatus status;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final usage = status.usage;
    return UmmahCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'استخدام التطبيق',
            style: TextStyles.titleMedium.copyWith(
              color: palette.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppSpacing.s2.h),
          if (!status.hasApiKey)
            Text(
              'يعمل التطبيق دون مفتاح API ضمن الحدود المجانية. '
              'تظهر إحصاءات الاستخدام عند إعداد مفتاح في بناء التطبيق.',
              style: TextStyles.bodySmall.copyWith(
                color: palette.secondaryText,
                height: 1.6,
              ),
            )
          else if (usage == null)
            Text(
              'تعذر جلب إحصاءات الاستخدام الآن.',
              style: TextStyles.bodySmall.copyWith(color: palette.error),
            )
          else ...[
            Text(
              arabicCount(usage.totalRequests, _request),
              style: TextStyles.headlineSmall.copyWith(
                color: palette.primaryText,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            for (final MapEntry(:key, :value) in usage.byEndpoint.entries)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      key,
                      textDirection: TextDirection.ltr,
                      style: TextStyles.caption.copyWith(color: palette.gray),
                    ),
                  ),
                  Text(
                    toArabicDigits('$value'),
                    style: TextStyles.labelLarge.copyWith(
                      color: palette.primaryText,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
