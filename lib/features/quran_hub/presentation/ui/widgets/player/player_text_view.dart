import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';

import '../../../../domain/entities/hub_reading.dart';
import '../../../logic/listen/quran_listen_cubit.dart';
import '../../../logic/reader/surah_reader_cubit.dart';
import '../hub_visuals.dart';
import '../reader/reader_settings_sheet.dart';

class PlayerTextView extends StatelessWidget {
  const PlayerTextView({super.key});

  @override
  Widget build(BuildContext context) {
    final surah = context.select<QuranListenCubit, int?>(
      (cubit) => cubit.state.surahNumber,
    );
    return AppPaletteOverride(
      palette: AppPalette.dark,
      child: BlocBuilder<SurahReaderCubit, SurahReaderState>(
        builder:
            (context, state) => switch (state) {
              SurahReaderReady(:final reading, :final preferences) ||
              SurahReaderLoading(
                previous: final reading?,
                :final preferences,
              ) when reading.surah.number == surah => _Verses(
                key: ValueKey(reading.surah.number),
                reading: reading,
                arabicScale: preferences.arabicScale,
                refreshing: state is SurahReaderLoading,
              ),
              SurahReaderFailure(:final message) => StateMessage.error(
                message: message,
                onRetry: context.read<SurahReaderCubit>().retry,
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
      ),
    );
  }
}

class _Verses extends StatefulWidget {
  const _Verses({
    super.key,
    required this.reading,
    required this.arabicScale,
    required this.refreshing,
  });

  final SurahReading reading;
  final double arabicScale;
  final bool refreshing;

  @override
  State<_Verses> createState() => _VersesState();
}

class _VersesState extends State<_Verses> {
  final _keys = <int, GlobalKey>{};
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _reveal(
      _currentAyah(context.read<QuranListenCubit>().state),
      animate: false,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  int? _currentAyah(QuranListenState state) =>
      state.surahNumber == widget.reading.surah.number
          ? state.currentTrack?.ayah
          : null;

  void _reveal(int? ayah, {bool animate = true}) {
    if (ayah == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          _currentAyah(context.read<QuranListenCubit>().state) != ayah) {
        return;
      }
      final target = _keys[ayah]?.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.2,
        duration: animate ? const Duration(milliseconds: 300) : Duration.zero,
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final surah = widget.reading.surah;
    return Material(
      color: palette.secondaryBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22.r),
        side: BorderSide(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(start: 16.w, end: 6.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    surahSubtitle(surah),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.caption.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'إعدادات القراءة',
                  onPressed: () => showReaderSettingsSheet(context),
                  icon: const Icon(Icons.tune_rounded),
                ),
              ],
            ),
          ),
          if (widget.refreshing)
            const LinearProgressIndicator(minHeight: 1)
          else
            Divider(height: 1, color: palette.border),
          Expanded(
            child: BlocConsumer<QuranListenCubit, QuranListenState>(
              listenWhen: (a, b) => _currentAyah(a) != _currentAyah(b),
              listener: (context, state) => _reveal(_currentAyah(state)),
              buildWhen:
                  (a, b) =>
                      _currentAyah(a) != _currentAyah(b) ||
                      (a is ListenActive &&
                          b is ListenActive &&
                          !identical(a.tracks, b.tracks)),
              builder: (context, state) {
                final current = _currentAyah(state);
                final trackByAyah = <int, int>{};
                if (current != null && state is ListenActive) {
                  for (final (index, track) in state.tracks.indexed) {
                    if (track.surahNumber == surah.number &&
                        track.ayah != null) {
                      trackByAyah[track.ayah!] = index;
                    }
                  }
                }
                return Scrollbar(
                  controller: _scrollController,
                  // Keep every ayah mounted so a queue jump can scroll to it.
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 8.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final verse in widget.reading.verses)
                          _VerseLine(
                            key: _keys.putIfAbsent(verse.ayah, GlobalKey.new),
                            verse: verse,
                            selected: verse.ayah == current,
                            size: 24.sp * widget.arabicScale,
                            onTap: switch (trackByAyah[verse.ayah]) {
                              final index? =>
                                () => context
                                    .read<QuranListenCubit>()
                                    .playTrack(index),
                              null => null,
                            },
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _VerseLine extends StatelessWidget {
  const _VerseLine({
    super.key,
    required this.verse,
    required this.selected,
    required this.size,
    this.onTap,
  });

  final HubVerse verse;
  final bool selected;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Semantics(
        selected: selected,
        button: onTap != null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: selected ? palette.primarySoft : Colors.transparent,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: selected ? palette.primaryPurple : Colors.transparent,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(14.r),
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                child: QuranVerseText(
                  text: verse.arabic,
                  size: size,
                  ayahNumber: verse.ayah,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
