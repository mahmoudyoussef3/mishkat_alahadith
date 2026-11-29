import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';

import '../../../../domain/entities/hub_reading.dart';
import '../../../logic/listen/quran_listen_cubit.dart';
import '../../../logic/reader/surah_reader_cubit.dart';
import '../hub_visuals.dart';

/// The text of the surah playing, like lyrics: when it is played ayah by
/// ayah, the ayah being recited is lit and kept in view; tapping an ayah
/// plays from it.
class PlayerTextView extends StatelessWidget {
  const PlayerTextView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurahReaderCubit, SurahReaderState>(
      builder:
          (context, state) => switch (state) {
            SurahReaderReady(:final reading, :final preferences) => _Verses(
              reading: reading,
              translation:
                  preferences.showTranslation ? preferences.translation : null,
            ),
            SurahReaderLoading() => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            SurahReaderFailure(:final message) => Theme(
              data: ThemeData.dark(),
              child: StateMessage.error(
                message: message,
                onRetry: context.read<SurahReaderCubit>().retry,
              ),
            ),
          },
    );
  }
}

class _Verses extends StatefulWidget {
  const _Verses({required this.reading, required this.translation});

  final SurahReading reading;
  final QuranTranslation? translation;

  @override
  State<_Verses> createState() => _VersesState();
}

class _VersesState extends State<_Verses> {
  final _keys = <int, GlobalKey>{};

  GlobalKey _keyOf(int ayah) => _keys.putIfAbsent(ayah, GlobalKey.new);

  void _reveal(int? ayah) {
    if (ayah == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keys[ayah]?.currentContext;
      if (target != null && mounted) {
        Scrollable.ensureVisible(
          target,
          alignment: 0.3,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final verses = widget.reading.verses;
    return BlocConsumer<QuranListenCubit, QuranListenState>(
      listenWhen: (a, b) => _ayahOf(a) != _ayahOf(b),
      listener: (context, state) => _reveal(_ayahOf(state)),
      buildWhen: (a, b) => _ayahOf(a) != _ayahOf(b),
      builder: (context, state) {
        final current = _ayahOf(state);
        final followsAyahs = state is ListenActive && state.followsAyahs;
        return ShaderMask(
          shaderCallback:
              (rect) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.white,
                  Colors.white,
                  Colors.transparent,
                ],
                stops: [0, 0.06, 0.94, 1],
              ).createShader(rect),
          blendMode: BlendMode.dstIn,
          // A Column, not a lazy list: every ayah must be laid out for the
          // one recited to be scrolled into view.
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Column(
              children: [
                for (var i = 0; i < verses.length; i++)
                  _VerseLine(
                    key: _keyOf(verses[i].ayah),
                    verse: verses[i],
                    translation: widget.translation,
                    lit: verses[i].ayah == current,
                    dimmed: followsAyahs && verses[i].ayah != current,
                    onTap:
                        followsAyahs
                            ? () => context.read<QuranListenCubit>().playTrack(
                              state.tracks.indexWhere(
                                (t) => t.ayah == verses[i].ayah,
                              ),
                            )
                            : null,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static int? _ayahOf(QuranListenState state) =>
      state is ListenActive ? state.currentTrack.ayah : null;
}

class _VerseLine extends StatelessWidget {
  const _VerseLine({
    super.key,
    required this.verse,
    required this.translation,
    required this.lit,
    required this.dimmed,
    required this.onTap,
  });

  final HubVerse verse;
  final QuranTranslation? translation;
  final bool lit;
  final bool dimmed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final translation = this.translation;
    final text = translation == null ? null : verse.translationIn(translation);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: dimmed ? 0.45 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: lit ? Colors.white.withValues(alpha: 0.12) : null,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              QuranVerseText(
                text: verse.arabic,
                color: Colors.white,
                size: lit ? 25.sp : 22.sp,
                textAlign: TextAlign.center,
                ayahNumber: verse.ayah,
              ),
              if (text != null) ...[
                SizedBox(height: 6.h),
                LatinText(
                  text,
                  rtl: translation!.rtl,
                  style: TextStyles.bodySmall.copyWith(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
