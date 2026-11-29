import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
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
                  padding: EdgeInsets.all(16.r),
                  sliver: SliverList.list(
                    children: [
                      _HealthCard(health: status.health),
                      SizedBox(height: 12.h),
                      _LimitsCard(limits: status.limits),
                      SizedBox(height: 12.h),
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
                    ? Icons.check_circle_rounded
                    : Icons.error_rounded,
                color: color,
              ),
              SizedBox(width: 8.w),
              Text(
                health.healthy ? 'الخدمة تعمل بشكل طبيعي' : 'الخدمة متعثرة حالياً',
                style: TextStyles.titleMedium.copyWith(
                  color: palette.primaryText,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              if (health.version.isNotEmpty)
                UmmahChip(label: 'الإصدار ${health.version}'),
              UmmahChip(
                label: '${toArabicDigits('${health.services.length}')} خدمات',
              ),
              for (final service in health.services)
                UmmahChip(
                  label: service,
                  background: palette.successSoft,
                  foreground: palette.success,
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
      ('حسابات المواقيت والقبلة (دون مفتاح)', tier(limits.anonymousCalculations)),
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
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8.h),
          for (final (label, value) in rows)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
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
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6.h),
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
              '${toArabicDigits('${usage.totalRequests}')} طلب',
              style: TextStyles.headlineSmall.copyWith(
                color: palette.purpleText,
                fontWeight: FontWeight.w800,
              ),
            ),
            for (final MapEntry(:key, :value) in usage.byEndpoint.entries)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      key,
                      textDirection: TextDirection.ltr,
                      style: TextStyles.caption,
                    ),
                  ),
                  Text(toArabicDigits('$value'), style: TextStyles.labelLarge),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
