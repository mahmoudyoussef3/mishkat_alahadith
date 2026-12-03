import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/theming/mushaf_palette.dart';
import 'package:mishkat_almasabih/core/theming/quran_styles.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/helpers/flowing_text.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/helpers/quran_ui_helpers.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/widgets/reader/flowing_page_item.dart';

import '../../../logic/listen/quran_listen_cubit.dart';
import '../../../logic/player/player_mushaf_cubit.dart';

class PlayerTextView extends StatelessWidget {
  const PlayerTextView({super.key, required this.surah});

  final int surah;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PlayerMushafCubit>()..load(surah),
      child: BlocBuilder<PlayerMushafCubit, PlayerMushafState>(
        builder:
            (context, state) => switch (state) {
              PlayerMushafLoading() => const SingleChildScrollView(
                physics: NeverScrollableScrollPhysics(),
                child: UmmahLoadingList(count: 8, itemHeight: 40),
              ),
              PlayerMushafFailure(:final message) => StateMessage.error(
                message: message,
                onRetry: () => context.read<PlayerMushafCubit>().load(surah),
              ),
              PlayerMushafReady() => _ReadingPane(reading: state),
            },
      ),
    );
  }
}

class _ReadingPane extends StatefulWidget {
  const _ReadingPane({required this.reading});

  final PlayerMushafReady reading;

  @override
  State<_ReadingPane> createState() => _ReadingPaneState();
}

class _ReadingPaneState extends State<_ReadingPane> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _playAyah(int surah, int ayah) {
    final listen = context.read<QuranListenCubit>();
    final state = listen.state;
    if (state is! ListenActive || !state.followsAyahs) return;
    final index = state.tracks.indexWhere(
      (track) => track.surahNumber == surah && track.ayah == ayah,
    );
    if (index >= 0) listen.playTrack(index);
  }

  @override
  Widget build(BuildContext context) {
    final reading = widget.reading;
    final colors = MushafPalette.light;
    final fontSize = MediaQuery.textScalerOf(
      context,
    ).scale(quranFontSize(reading.settings.fontScale));
    final style = QuranTextStyles.mushafText(color: colors.ink, size: fontSize);
    return Scrollbar(
      controller: _scrollController,
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: EdgeInsetsDirectional.fromSTEB(16.w, 4.h, 16.w, 20.h),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final section in reading.sections) ...[
                  if (section.opensHere)
                    FlowingSurahTitle(
                      surah: section.surah,
                      fontSize: fontSize,
                      colors: colors,
                    ),
                  if (section.showsBasmala)
                    Text(
                      flowingBasmala,
                      textAlign: TextAlign.center,
                      textScaler: TextScaler.noScaling,
                      style: style,
                    ),
                  BlocSelector<
                    QuranListenCubit,
                    QuranListenState,
                    ({int? ayahId, bool follows})
                  >(
                    selector: (state) {
                      final track = state.currentTrack;
                      final ayah = track?.ayah;
                      if (track?.surahNumber != section.surah.number ||
                          ayah == null) {
                        return (ayahId: null, follows: false);
                      }
                      return (
                        ayahId:
                            section.ayahs
                                .where((verse) => verse.ayah.number == ayah)
                                .firstOrNull
                                ?.ayah
                                .id,
                        follows: true,
                      );
                    },
                    builder:
                        (context, selection) => FlowingSectionText(
                          ayahs: section.ayahs,
                          style: style,
                          colors: colors,
                          tajweed: reading.settings.tajweedEnabled,
                          selectedAyahId: selection.ayahId,
                          focus: null,
                          onAyahTap:
                              selection.follows
                                  ? (id) => _playAyah(
                                    section.surah.number,
                                    section.ayahs
                                        .firstWhere((v) => v.ayah.id == id)
                                        .ayah
                                        .number,
                                  )
                                  : null,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
