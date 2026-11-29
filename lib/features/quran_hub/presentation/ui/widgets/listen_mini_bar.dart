import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

import '../../logic/listen/quran_listen_cubit.dart';
import 'hub_visuals.dart';

/// The Quran hub's listening on the mini player: the reciter, the surah,
/// play/pause and next, as on Quranify's floating player. Nothing while
/// nothing plays. Tapping it opens the full player.
class ListenMiniBar extends StatelessWidget {
  const ListenMiniBar({super.key, required this.onTap});

  final VoidCallback onTap;

  /// Whether the bar has something to show for [state].
  static bool shows(QuranListenState state) =>
      state is ListenActive || state is ListenPreparing;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranListenCubit, QuranListenState>(
      buildWhen: (a, b) => _shown(a) != _shown(b),
      builder:
          (context, state) => AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            alignment: Alignment.bottomCenter,
            child:
                shows(state)
                    ? _Bar(state: state, onTap: onTap)
                    : const SizedBox(width: double.infinity),
          ),
    );
  }

  static Object? _shown(QuranListenState state) => switch (state) {
    ListenActive(:final currentTrack, :final status, :final hasNext) => (
      currentTrack,
      status,
      hasNext,
    ),
    ListenPreparing(:final surahNumber, :final reciter) => (
      'preparing',
      surahNumber,
      reciter,
    ),
    _ => null,
  };
}

class _Bar extends StatelessWidget {
  const _Bar({required this.state, required this.onTap});

  final QuranListenState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final cubit = context.read<QuranListenCubit>();
    final state = this.state;
    final (reciter, title, subtitle, busy, playing, hasNext) = switch (state) {
      ListenActive() => (
        state.reciter,
        state.currentTrack.ayah == null
            ? state.currentTrack.surahTitle
            : '${state.currentTrack.surahTitle} · ${ayahLabel(state.currentTrack.ayah!)}',
        state.isLoading ? 'جارٍ التحميل…' : state.reciter.displayName,
        state.isLoading,
        state.isPlaying,
        state.hasNext,
      ),
      ListenPreparing(:final reciter) => (
        reciter,
        'جارٍ تجهيز التلاوة…',
        reciter.displayName,
        true,
        false,
        false,
      ),
      _ => throw StateError('Nothing to show'),
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 4.h),
      child: Material(
        color: palette.heroBackground,
        borderRadius: BorderRadius.circular(22.r),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(8.w, 8.h, 4.w, 8.h),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  label: '$title، $subtitle، فتح المشغّل',
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(16.r),
                    child: Row(
                      children: [
                        ReciterAvatar(reciter: reciter, size: 42.r),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyles.titleSmall.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyles.caption.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (busy)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: SizedBox(
                    width: 22.r,
                    height: 22.r,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  ),
                )
              else
                IconButton(
                  tooltip: playing ? 'إيقاف مؤقت' : 'تشغيل',
                  color: Colors.white,
                  iconSize: 32.r,
                  onPressed: cubit.togglePlayPause,
                  icon: Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                ),
              IconButton(
                tooltip: 'السورة التالية',
                color: Colors.white,
                disabledColor: Colors.white24,
                iconSize: 28.r,
                onPressed: hasNext ? cubit.next : null,
                icon: const Icon(Icons.skip_previous_rounded),
              ),
              IconButton(
                tooltip: 'إيقاف الاستماع',
                color: Colors.white70,
                iconSize: 22.r,
                onPressed: cubit.stop,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
