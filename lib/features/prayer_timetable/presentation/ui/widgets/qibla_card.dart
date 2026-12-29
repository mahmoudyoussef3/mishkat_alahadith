import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/qibla_direction.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/qibla/qibla_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/helpers/prayer_timetable_labels.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/qibla_dial_painter.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/timetable_error_card.dart';

/// The qibla from the saved location, in whatever state it loaded.
class QiblaSection extends StatelessWidget {
  const QiblaSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QiblaCubit, QiblaState>(
      builder:
          (context, state) => switch (state) {
            QiblaLoading() => UmmahLoadingList(
              count: 1,
              itemHeight: 220.h,
              padding: EdgeInsets.zero,
            ),
            QiblaFailure(:final message) => TimetableErrorCard(
              message: message,
              onRetry: context.read<QiblaCubit>().load,
            ),
            QiblaLoaded(:final direction) => QiblaCard(direction: direction),
          },
    );
  }
}

/// The bearing on a still dial, the distance to the Kaaba, and the way to
/// the app's live compass.
class QiblaCard extends StatelessWidget {
  const QiblaCard({super.key, required this.direction});

  final QiblaDirection direction;

  static const String _trueNorthNote =
      'الاتجاه محسوب من الشمال الجغرافي الحقيقي لا المغناطيسي، وقد تُظهر '
      'البوصلة زاوية مختلفة قليلاً بسبب الانحراف المغناطيسي في منطقتك.';

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final degrees = TimetableLabels.degrees(direction.bearing);
    final point = TimetableLabels.compassPoint(direction.point);
    final distance = TimetableLabels.kilometres(direction.distanceKm);
    final dialSize = 128.r;

    return UmmahCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Semantics(
                image: true,
                label: 'اتجاه القبلة $degrees من الشمال، نحو $point',
                excludeSemantics: true,
                child: SizedBox.square(
                  dimension: dialSize,
                  child: CustomPaint(
                    painter: QiblaDialPainter(
                      bearing: direction.bearing,
                      face: palette.primarySoft,
                      ring: palette.border,
                      ticks: palette.secondaryText,
                      labels: palette.purpleText,
                      needle: palette.purpleText,
                      kaaba: palette.primaryText,
                      labelStyle: TextStyles.labelSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.s4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      degrees,
                      textDirection: TextDirection.ltr,
                      style: TextStyles.headlineSmall.copyWith(
                        color: palette.primaryText,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      'من الشمال الحقيقي',
                      style: TextStyles.caption.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                    SizedBox(height: AppSpacing.s2.h),
                    UmmahChip(
                      label: 'نحو $point',
                      icon: Icons.explore_outlined,
                    ),
                    SizedBox(height: AppSpacing.s3.h),
                    Text(
                      'المسافة إلى الكعبة',
                      style: TextStyles.caption.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                    Text(
                      distance,
                      style: TextStyles.titleSmall.copyWith(
                        color: palette.primaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s3.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16.r,
                color: palette.secondaryText,
              ),
              SizedBox(width: AppSpacing.s2.w),
              Expanded(
                child: Text(
                  _trueNorthNote,
                  style: TextStyles.caption.copyWith(
                    color: palette.secondaryText,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
          if (direction.note.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              direction.note,
              textDirection: TextDirection.ltr,
              style: TextStyles.caption.copyWith(color: palette.gray),
            ),
          ],
          SizedBox(height: AppSpacing.s4.h),
          FilledButton.icon(
            onPressed: () => Navigator.pushNamed(context, Routes.qiblahFinder),
            icon: const Icon(Icons.explore_rounded),
            label: const Text('افتح البوصلة الحية'),
          ),
        ],
      ),
    );
  }
}
