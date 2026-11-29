import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_methods_catalogue.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/timetable_settings/timetable_settings_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/helpers/prayer_timetable_labels.dart';

/// The calculation method, madhab and high-latitude rule of the timetables.
/// Pops with true once new settings are saved.
///
/// Needs a [TimetableSettingsCubit] above it.
class TimetableSettingsSheet extends StatelessWidget {
  const TimetableSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder:
            (context, controller) => DecoratedBox(
              decoration: BoxDecoration(
                color: palette.secondaryBackground,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
              ),
              child: BlocListener<TimetableSettingsCubit, TimetableSettingsState>(
                listenWhen: (_, current) => current is TimetableSettingsSaved,
                listener: (context, _) => Navigator.of(context).pop(true),
                child: Column(
                  children: [
                    const _SheetHeader(),
                    Expanded(child: _SheetBody(controller: controller)),
                    const _SaveBar(),
                  ],
                ),
              ),
            ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: palette.border,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Semantics(
            header: true,
            child: Text(
              'إعدادات حساب الجداول',
              style: TextStyles.sectionTitle.copyWith(
                color: palette.primaryText,
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'تُطبَّق هذه الإعدادات على جداول المواقيت هنا فقط، أما تنبيهات '
            'الصلاة في التطبيق فتبقى على إعداداتها.',
            style: TextStyles.caption.copyWith(
              color: palette.secondaryText,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.controller});

  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimetableSettingsCubit, TimetableSettingsState>(
      // The choices rebuild themselves; this only swaps whole states.
      buildWhen:
          (previous, current) =>
              previous.runtimeType != current.runtimeType &&
              current is! TimetableSettingsSaved,
      builder:
          (context, state) => switch (state) {
            TimetableSettingsLoading() || TimetableSettingsSaved() => ListView(
              controller: controller,
              padding: EdgeInsets.only(top: 8.h),
              children: const [UmmahLoadingList(count: 5)],
            ),
            TimetableSettingsFailure(:final message) => ListView(
              controller: controller,
              children: [
                SizedBox(height: 40.h),
                StateMessage.error(
                  message: message,
                  onRetry: context.read<TimetableSettingsCubit>().load,
                ),
              ],
            ),
            TimetableSettingsReady(:final catalogue) => _SettingsList(
              controller: controller,
              catalogue: catalogue,
            ),
          },
    );
  }
}

class _SettingsList extends StatelessWidget {
  const _SettingsList({required this.controller, required this.catalogue});

  final ScrollController controller;
  final PrayerMethodsCatalogue catalogue;

  @override
  Widget build(BuildContext context) {
    final methods = catalogue.methods;
    return CustomScrollView(
      controller: controller,
      slivers: [
        SliverToBoxAdapter(
          child: UmmahSection(
            title: 'المذهب (وقت العصر)',
            padding: EdgeInsets.only(top: 8.h),
            child: _MadhabChoice(madhabs: catalogue.madhabs),
          ),
        ),
        SliverToBoxAdapter(
          child: UmmahSection(
            title: 'خطوط العرض العليا',
            child: _HighLatitudeChoice(rules: catalogue.highLatitudeRules),
          ),
        ),
        SliverToBoxAdapter(
          child: UmmahSection(
            title: 'طريقة الحساب',
            child: const SizedBox.shrink(),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
          sliver: SliverList.builder(
            itemCount: methods.length,
            itemBuilder: (context, index) => _MethodCard(method: methods[index]),
          ),
        ),
      ],
    );
  }
}

class _MadhabChoice extends StatelessWidget {
  const _MadhabChoice({required this.madhabs});

  final List<MadhabOption> madhabs;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return BlocSelector<TimetableSettingsCubit, TimetableSettingsState, String?>(
      selector:
          (state) => switch (state) {
            TimetableSettingsReady(:final selection) => selection.madhab,
            _ => null,
          },
      builder: (context, selected) {
        MadhabOption? chosen;
        for (final madhab in madhabs) {
          if (madhab.key == selected) chosen = madhab;
        }
        final rule = _asrRule(chosen?.asrRule);
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  for (final madhab in madhabs)
                    FilterPill(
                      label: TimetableLabels.madhab(madhab.key),
                      selected: madhab.key == selected,
                      onTap:
                          () => context
                              .read<TimetableSettingsCubit>()
                              .selectMadhab(madhab.key),
                    ),
                ],
              ),
              if (rule != null) ...[
                SizedBox(height: 8.h),
                Text(
                  rule,
                  style: TextStyles.caption.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  /// The API's shadow rule in Arabic when it is one of the two known.
  static String? _asrRule(String? rule) {
    if (rule == null || rule.isEmpty) return null;
    if (rule.contains('2x')) return 'يدخل العصر حين يصير ظل الشيء مثليه.';
    if (rule.contains('1x')) return 'يدخل العصر حين يصير ظل الشيء مثله.';
    return rule;
  }
}

class _HighLatitudeChoice extends StatelessWidget {
  const _HighLatitudeChoice({required this.rules});

  final HighLatitudeRules rules;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final options = <String?>[null, ...rules.options];
    return BlocSelector<
      TimetableSettingsCubit,
      TimetableSettingsState,
      ({String? rule})
    >(
      selector:
          (state) => switch (state) {
            TimetableSettingsReady(:final selection) => (
              rule: selection.highLatitudeRule,
            ),
            _ => (rule: null),
          },
      builder: (context, selected) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  for (final option in options)
                    FilterPill(
                      label: TimetableLabels.highLatitudeRule(option),
                      selected: option == selected.rule,
                      onTap:
                          () => context
                              .read<TimetableSettingsCubit>()
                              .selectHighLatitudeRule(option),
                    ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                'في المواقع البعيدة عن خط الاستواء (فوق ٤٨° تقريباً) قد يتأخر '
                'العشاء أو يبكّر الفجر كثيراً صيفاً؛ اختر «الموصى به» لأوقات '
                'صالحة.',
                style: TextStyles.caption.copyWith(
                  color: palette.secondaryText,
                  height: 1.6,
                ),
              ),
              if (rules.note.isNotEmpty) ...[
                SizedBox(height: 4.h),
                Text(
                  rules.note,
                  textDirection: TextDirection.ltr,
                  style: TextStyles.caption.copyWith(
                    color: palette.secondaryText.withValues(alpha: 0.8),
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({required this.method});

  final CalculationMethod method;

  static String _angle(String value) =>
      toArabicDigits(value).replaceAll('.', '٫');

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final arabicName = TimetableLabels.method(method.key, fallback: method.name);
    final fajr = method.fajrAngle;
    final isha = method.ishaAngle;
    final maghrib = method.maghribAngle;
    final extra = [
      method.ishaDescription,
      method.adjustments,
      method.notes,
    ].whereType<String>().where((text) => text.isNotEmpty).toList();

    return BlocSelector<TimetableSettingsCubit, TimetableSettingsState, bool>(
      selector:
          (state) =>
              state is TimetableSettingsReady &&
              state.selection.method == method.key,
      builder: (context, selected) {
        return Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: Semantics(
            selected: selected,
            button: true,
            child: Material(
              color: selected ? palette.primarySoft : palette.cardBackground,
              borderRadius: BorderRadius.circular(20.r),
              child: InkWell(
                borderRadius: BorderRadius.circular(20.r),
                onTap:
                    () => context.read<TimetableSettingsCubit>().selectMethod(
                      method.key,
                    ),
                child: Container(
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: selected ? palette.primaryPurple : palette.border,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            size: 20.r,
                            color:
                                selected
                                    ? palette.primaryPurple
                                    : palette.secondaryText,
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text(
                              arabicName,
                              style: TextStyles.titleSmall.copyWith(
                                color: palette.primaryText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (arabicName != method.name)
                        _LatinLine(method.name, bold: true),
                      if (method.description.isNotEmpty)
                        _LatinLine(method.description),
                      SizedBox(height: 8.h),
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: [
                          if (fajr != null)
                            UmmahChip(label: 'الفجر ${_angle(fajr)}'),
                          if (isha != null)
                            UmmahChip(label: 'العشاء ${_angle(isha)}'),
                          if (maghrib != null)
                            UmmahChip(label: 'المغرب ${_angle(maghrib)}'),
                          for (final alias in method.aliases)
                            UmmahChip(
                              label: alias,
                              icon: Icons.sell_outlined,
                              foreground: palette.goldInk,
                              background: palette.goldSoft,
                            ),
                        ],
                      ),
                      for (final text in extra) _LatinLine(text),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// API text in English, laid out left to right.
class _LatinLine extends StatelessWidget {
  const _LatinLine(this.text, {this.bold = false});

  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: SizedBox(
        width: double.infinity,
        child: Text(
          text,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.right,
          style: TextStyles.caption.copyWith(
            color: palette.secondaryText,
            fontWeight: bold ? FontWeight.w600 : null,
          ),
        ),
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return BlocSelector<
      TimetableSettingsCubit,
      TimetableSettingsState,
      ({bool visible, bool enabled, bool saving, String? error})
    >(
      selector:
          (state) => switch (state) {
            TimetableSettingsReady(
              :final hasChanges,
              :final saving,
              :final saveError,
            ) => (
              visible: true,
              enabled: hasChanges && !saving,
              saving: saving,
              error: saveError,
            ),
            _ => (visible: false, enabled: false, saving: false, error: null),
          },
      builder: (context, bar) {
        if (!bar.visible) return const SizedBox.shrink();
        final error = bar.error;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: palette.cardBackground,
            border: Border(top: BorderSide(color: palette.border)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (error != null) ...[
                    Text(
                      error,
                      style: TextStyles.caption.copyWith(color: palette.error),
                    ),
                    SizedBox(height: 6.h),
                  ],
                  FilledButton(
                    onPressed:
                        bar.enabled
                            ? context.read<TimetableSettingsCubit>().save
                            : null,
                    child:
                        bar.saving
                            ? SizedBox.square(
                              dimension: 20.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                            : const Text('حفظ وإعادة تحميل الجداول'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
