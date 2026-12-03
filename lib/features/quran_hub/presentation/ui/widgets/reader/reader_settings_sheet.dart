import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/widgets/common/quran_sheet.dart';

import '../../../../domain/entities/hub_listening.dart';
import '../../../../domain/entities/hub_reading.dart';
import '../../../logic/reader/surah_reader_cubit.dart';
import '../hub_visuals.dart';

/// How the reader shows the surah: the script and the size of the Arabic.
Future<void> showReaderSettingsSheet(BuildContext context) {
  final cubit = context.read<SurahReaderCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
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
              const QuranSheetHeader(title: 'إعدادات القراءة'),
              _Title('الرسم'),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  for (final entry in _scripts.entries)
                    FilterPill(
                      label: entry.value,
                      selected:
                          preferences.script == entry.key ||
                          (entry.key == QuranScript.uthmani &&
                              preferences.script == QuranScript.indopak),
                      onTap: () => cubit.setScript(entry.key),
                    ),
                ],
              ),
              if (preferences.script == QuranScript.tajweed) ...[
                SizedBox(height: 12.h),
                const TajweedLegend(),
              ],
              _Title('حجم الخط العربي'),
              Row(
                children: [
                  Text(
                    'أ',
                    style: TextStyles.bodySmall.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      activeColor: palette.primaryPurple,
                      inactiveColor: palette.lightGray,
                      value: preferences.arabicScale,
                      min: ReadingPreferences.minScale,
                      max: ReadingPreferences.maxScale,
                      divisions: 8,
                      label: '${(preferences.arabicScale * 100).round()}%',
                      onChanged: cubit.setArabicScale,
                    ),
                  ),
                  Text(
                    'أ',
                    style: TextStyles.titleLarge.copyWith(
                      color: palette.primaryText,
                    ),
                  ),
                ],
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
      padding: EdgeInsets.only(top: 20.h, bottom: 8.h),
      child: Text(
        text,
        style: TextStyles.titleSmall.copyWith(color: palette.secondaryText),
      ),
    );
  }
}
