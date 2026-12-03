import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';
import 'package:mishkat_almasabih/core/widgets/loading_progress_indicator.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/qiblah_finder/presentation/logic/qiblah_cubit.dart';
import 'package:mishkat_almasabih/features/qiblah_finder/presentation/ui/widgets/qibla_dial.dart';

/// Within this many degrees the phone counts as facing the Qibla.
const double _kAlignedWithin = 5;

/// Points the reader to the Qibla with a live compass, once location and
/// the compass sensor are available.
class QiblahFinderScreen extends StatefulWidget {
  const QiblahFinderScreen({super.key});

  @override
  State<QiblahFinderScreen> createState() => _QiblahFinderScreenState();
}

class _QiblahFinderScreenState extends State<QiblahFinderScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<QiblahCubit>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final retry = context.read<QiblahCubit>().refresh;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppPaletteOverride.of(context).secondaryBackground,
        body: SafeArea(
          child: Column(
            children: [
              const DetailHeader(
                title: 'اتجاه القبلة',
                subtitle: 'وجّه أعلى الهاتف نحو الكعبة',
                showDivider: false,
              ),
              Expanded(
                child: BlocBuilder<QiblahCubit, QiblahState>(
                  builder:
                      (context, state) => switch (state) {
                        QiblahReady() => const _LiveCompass(),
                        QiblahSensorUnsupported() => StateMessage(
                          icon: Icons.sensors_off_outlined,
                          title: 'البوصلة غير مدعومة',
                          subtitle:
                              'جهازك لا يحتوي على مستشعر البوصلة اللازم لتحديد اتجاه القبلة.',
                          actionLabel: 'إعادة المحاولة',
                          actionIcon: Icons.refresh_rounded,
                          onAction: retry,
                        ),
                        QiblahLocationDisabled() => StateMessage(
                          icon: Icons.location_off_outlined,
                          title: 'خدمة الموقع متوقفة',
                          subtitle:
                              'فعّل خدمة تحديد الموقع ليُحسب اتجاه القبلة بدقة.',
                          actionLabel: 'إعادة المحاولة',
                          actionIcon: Icons.refresh_rounded,
                          onAction: retry,
                        ),
                        QiblahPermissionDenied() ||
                        QiblahPermissionDeniedForever() => StateMessage(
                          icon: Icons.lock_outline_rounded,
                          title: 'إذن الموقع مطلوب',
                          subtitle:
                              'نحتاج موقعك لحساب اتجاه القبلة. فعّل الإذن من إعدادات الهاتف ثم أعد المحاولة.',
                          actionLabel: 'إعادة المحاولة',
                          actionIcon: Icons.refresh_rounded,
                          onAction: retry,
                        ),
                        QiblahError(:final message) => StateMessage.error(
                          message: message,
                          onRetry: retry,
                        ),
                        _ => const _Calibrating(),
                      },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Calibrating extends StatelessWidget {
  const _Calibrating();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          loadingProgressIndicator(),
          SizedBox(height: AppSpacing.s4.h),
          Text(
            'جاري تهيئة البوصلة…',
            style: TextStyles.bodyMedium.copyWith(color: palette.secondaryText),
          ),
        ],
      ),
    );
  }
}

/// Follows the compass and gives a gentle tap when the phone lines up.
class _LiveCompass extends StatefulWidget {
  const _LiveCompass();

  @override
  State<_LiveCompass> createState() => _LiveCompassState();
}

class _LiveCompassState extends State<_LiveCompass> {
  bool _wasAligned = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QiblahDirection>(
      stream: FlutterQiblah.qiblahStream,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null) return const _Calibrating();

        final readout = QiblaReadout(
          heading: data.direction,
          qiblaBearing: data.offset,
        );
        if (readout.aligned && !_wasAligned) HapticFeedback.mediumImpact();
        _wasAligned = readout.aligned;
        return readout;
      },
    );
  }
}

/// The compass for a given heading and Qibla bearing: which way to turn,
/// the dial, the angles, and calibration advice.
class QiblaReadout extends StatelessWidget {
  const QiblaReadout({
    super.key,
    required this.heading,
    required this.qiblaBearing,
  });

  final double heading;
  final double qiblaBearing;

  /// Degrees to turn: positive means clockwise (to the right).
  double get turn {
    var value = (qiblaBearing - heading) % 360;
    if (value > 180) value -= 360;
    return value;
  }

  bool get aligned => turn.abs() <= _kAlignedWithin;

  static String _degrees(double value) =>
      toArabicDigits('${value.round() % 360}°');

  @override
  Widget build(BuildContext context) {
    final turn = this.turn;
    final hint =
        aligned
            ? 'أنت على اتجاه القبلة'
            : 'أدِر الهاتف ${toArabicDigits('${turn.abs().round()}°')} '
                '${turn > 0 ? 'لليمين' : 'لليسار'}';
    final palette = AppPaletteOverride.of(context);
    final dialSize = (MediaQuery.sizeOf(context).width - 80).clamp(
      220.0,
      310.0,
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter.w,
        AppSpacing.s2.h,
        AppSpacing.gutter.w,
        AppSpacing.s6.h,
      ),
      children: [
        Center(
          child: Semantics(
            liveRegion: true,
            child: AnimatedContainer(
              duration: AppMotion.base,
              curve: AppMotion.curve,
              constraints: BoxConstraints(minHeight: AppSizes.chip.h),
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.s4.w,
                vertical: AppSpacing.s2.h,
              ),
              decoration: ShapeDecoration(
                color: aligned ? palette.successSoft : palette.primarySoft,
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    aligned
                        ? Icons.check_circle_rounded
                        : turn > 0
                        ? Icons.rotate_right_rounded
                        : Icons.rotate_left_rounded,
                    size: 20.r,
                    color: aligned ? palette.success : palette.purpleText,
                  ),
                  SizedBox(width: AppSpacing.s2.w),
                  Text(
                    hint,
                    style: TextStyles.titleMedium.copyWith(
                      color: aligned ? palette.success : palette.darkPurpleText,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.s6.h),
        Center(
          child: QiblaDial(
            heading: heading,
            qiblaBearing: qiblaBearing,
            aligned: aligned,
            size: dialSize,
          ),
        ),
        SizedBox(height: AppSpacing.s6.h),
        Container(
          padding: EdgeInsets.symmetric(
            vertical: AppSpacing.s3.h,
            horizontal: AppSpacing.s1.w,
          ),
          decoration: AppSurfaces.card(palette),
          child: IntrinsicHeight(
            child: Row(
              children: [
                _Stat(
                  label: 'زاوية القبلة',
                  value: _degrees(qiblaBearing),
                  color: palette.purpleText,
                ),
                VerticalDivider(width: 1, color: palette.border),
                _Stat(label: 'اتجاه الهاتف', value: _degrees(heading)),
                VerticalDivider(width: 1, color: palette.border),
                _Stat(
                  label: 'الانحراف',
                  value: toArabicDigits('${turn.abs().round()}°'),
                  color: aligned ? palette.success : null,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: AppSpacing.s3.h),
        Container(
          padding: EdgeInsets.all(AppSpacing.s4.r),
          decoration: AppSurfaces.sunken(palette, radius: AppRadius.md.r),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.screen_rotation_outlined,
                size: 20.r,
                color: palette.secondaryText,
              ),
              SizedBox(width: AppSpacing.s3.w),
              Expanded(
                child: Text(
                  'ضع الهاتف أفقياً وبعيداً عن المعادن. إن ضعفت الدقة، حرّك الهاتف على شكل ٨.',
                  style: TextStyles.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    color: palette.secondaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: TextStyles.sectionTitle.copyWith(
              height: 1.3,
              color: color ?? palette.primaryText,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(label, style: TextStyles.caption.copyWith(color: palette.gray)),
        ],
      ),
    );
  }
}
