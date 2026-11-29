import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';

import '../../../../domain/entities/hub_listening.dart';
import '../../../../domain/entities/hub_reading.dart';
import '../../../logic/reader/surah_reader_cubit.dart';
import '../hub_visuals.dart';

/// How the reader shows the surah: the script, the translation and
/// transliteration, and the size of the Arabic.
Future<void> showReaderSettingsSheet(BuildContext context) {
  final cubit = context.read<SurahReaderCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppPaletteOverride.of(context).secondaryBackground,
    builder:
        (_) => BlocProvider.value(
          value: cubit,
          child: const Directionality(
            textDirection: TextDirection.rtl,
            child: _SettingsBody(),
          ),
        ),
  );
}

class _SettingsBody extends StatelessWidget {
  const _SettingsBody();

  static const _scripts = {
    QuranScript.tajweed: 'عثماني بالتجويد الملوّن',
    QuranScript.uthmani: 'عثماني',
    QuranScript.indopak: 'هندي باكستاني',
  };

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final cubit = context.read<SurahReaderCubit>();
    final preferences = context.select<SurahReaderCubit, ReadingPreferences>(
      (cubit) => cubit.state.preferences,
    );
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.94,
      builder:
          (context, controller) => ListView(
            controller: controller,
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
            children: [
              Text(
                'إعدادات القراءة',
                style: TextStyles.titleLarge.copyWith(
                  color: palette.primaryText,
                  fontWeight: FontWeight.w800,
                ),
              ),
              _Title('الرسم'),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  for (final entry in _scripts.entries)
                    FilterPill(
                      label: entry.value,
                      selected: preferences.script == entry.key,
                      onTap: () => cubit.setScript(entry.key),
                    ),
                ],
              ),
              if (preferences.script == QuranScript.tajweed) ...[
                SizedBox(height: 10.h),
                const TajweedLegend(),
              ],
              _Title('حجم الخط العربي'),
              Row(
                children: [
                  Text('أ', style: TextStyles.bodySmall),
                  Expanded(
                    child: Slider(
                      value: preferences.arabicScale,
                      min: ReadingPreferences.minScale,
                      max: ReadingPreferences.maxScale,
                      divisions: 8,
                      label: '${(preferences.arabicScale * 100).round()}%',
                      onChanged: cubit.setArabicScale,
                    ),
                  ),
                  Text('أ', style: TextStyles.titleLarge),
                ],
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('إظهار الترجمة'),
                value: preferences.showTranslation,
                onChanged: (_) => cubit.toggleTranslation(),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('إظهار النطق بالحروف اللاتينية'),
                value: preferences.showTransliteration,
                onChanged: (_) => cubit.toggleTransliteration(),
              ),
              _Title('الترجمة'),
              RadioGroup<QuranTranslation>(
                groupValue: preferences.translation,
                onChanged: (value) {
                  if (value != null) cubit.setTranslation(value);
                },
                child: Column(
                  children: [
                    for (final translation in QuranTranslation.values)
                      RadioListTile<QuranTranslation>(
                        contentPadding: EdgeInsets.zero,
                        value: translation,
                        title: LatinText(
                          translation.label,
                          style: TextStyles.bodyMedium.copyWith(
                            color: palette.primaryText,
                          ),
                        ),
                        subtitle: Text(
                          translation.language,
                          style: TextStyles.caption.copyWith(
                            color: palette.secondaryText,
                          ),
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

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(top: 18.h, bottom: 8.h),
      child: Text(
        text,
        style: TextStyles.titleSmall.copyWith(
          color: palette.secondaryText,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
