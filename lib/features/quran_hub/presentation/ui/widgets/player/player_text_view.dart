import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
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
            SurahReaderReady(:final reading) => _Verses(reading: reading),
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
  const _Verses({required this.reading});

  final SurahReading reading;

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
          alignment: 0.35,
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
            padding: EdgeInsets.only(top: 48.h, bottom: 120.h),
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                for (var i = 0; i < verses.length; i++)
                  _VerseLine(
                    key: _keyOf(verses[i].ayah),
                    verse: verses[i],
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
    required this.lit,
    required this.dimmed,
    required this.onTap,
  });

  final HubVerse verse;
  final bool lit;
  final bool dimmed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: dimmed ? 0.5 : 1,
      child: Semantics(
        selected: lit,
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20.r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              gradient:
                  lit
                      ? LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.16),
                          Colors.white.withValues(alpha: 0.06),
                        ],
                      )
                      : null,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color:
                    lit
                        ? palette.goldBright.withValues(alpha: 0.55)
                        : Colors.transparent,
              ),
              boxShadow:
                  lit
                      ? [
                        BoxShadow(
                          color: palette.goldBright.withValues(alpha: 0.12),
                          blurRadius: 24,
                        ),
                      ]
                      : null,
            ),
            child: QuranVerseText(
              text: verse.arabic,
              color: lit ? Colors.white : const Color(0xFFEDEAF5),
              size: lit ? 27.sp : 24.sp,
              textAlign: TextAlign.center,
              ayahNumber: verse.ayah,
              plain: true,
            ),
          ),
        ),
      ),
    );
  }
}
