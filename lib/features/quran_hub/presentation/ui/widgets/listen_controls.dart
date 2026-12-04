import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';

import '../../../domain/entities/hub_listening.dart';
import '../../logic/listen/quran_listen_cubit.dart';

/// The transport row of the full player: shuffle, previous, play, next,
/// repeat. The play button is the one filled action; the rest are plain
/// icons in ink, and a toggle that is on is drawn in the action colour.
class ListenTransport extends StatelessWidget {
  const ListenTransport({super.key, this.paper = false, this.onDark = false});

  /// Compact, for the dock under the Mushaf text.
  final bool paper;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final ink = onDark ? ColorsManager.white : palette.primaryText;
    final muted = onDark ? Colors.white70 : palette.secondaryText;
    final accent = onDark ? palette.goldBright : palette.purpleText;
    final cubit = context.read<QuranListenCubit>();
    return BlocBuilder<QuranListenCubit, QuranListenState>(
      buildWhen:
          (a, b) =>
              a.runtimeType != b.runtimeType ||
              a.preferences.shuffle != b.preferences.shuffle ||
              a.preferences.repeat != b.preferences.repeat ||
              (a is ListenActive &&
                  b is ListenActive &&
                  (a.status != b.status ||
                      a.hasNext != b.hasNext ||
                      a.hasPrevious != b.hasPrevious)),
      builder: (context, state) {
        final active = state is ListenActive ? state : null;
        final busy = state is ListenPreparing || (active?.isLoading ?? false);
        final playing = active?.isPlaying ?? false;
        final repeat = state.preferences.repeat;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Toggle(
              icon: Icons.shuffle_rounded,
              tooltip:
                  state.preferences.shuffle
                      ? 'إيقاف الترتيب العشوائي'
                      : 'ترتيب عشوائي',
              on: state.preferences.shuffle,
              onPressed: cubit.toggleShuffle,
              color: state.preferences.shuffle ? accent : muted,
            ),
            IconButton(
              tooltip: 'السابق',
              iconSize: paper ? 30.r : 36.r,
              color: ink,
              disabledColor: onDark ? Colors.white38 : palette.disabledText,
              onPressed: active == null ? null : cubit.previous,
              icon: const Icon(Icons.skip_next_rounded),
            ),
            _PlayButton(
              busy: busy,
              size:
                  onDark
                      ? 72.0
                      : paper
                      ? 56.r
                      : 64.r,
              background: onDark ? ColorsManager.white : palette.primaryPurple,
              foreground: onDark ? ColorsManager.black : ColorsManager.white,
              playing: playing,
              onPressed:
                  state is ListenIdle || state is ListenPreparing
                      ? null
                      : cubit.togglePlayPause,
            ),
            IconButton(
              tooltip: 'التالي',
              iconSize: paper ? 30.r : 36.r,
              color: ink,
              disabledColor: onDark ? Colors.white38 : palette.disabledText,
              onPressed: active != null && active.hasNext ? cubit.next : null,
              icon: const Icon(Icons.skip_previous_rounded),
            ),
            _Toggle(
              icon:
                  repeat == ListenRepeat.one
                      ? Icons.repeat_one_rounded
                      : Icons.repeat_rounded,
              tooltip: switch (repeat) {
                ListenRepeat.off => 'تكرار القائمة',
                ListenRepeat.all => 'تكرار السورة',
                ListenRepeat.one => 'إيقاف التكرار',
              },
              on: repeat != ListenRepeat.off,
              onPressed: cubit.cycleRepeat,
              color: repeat == ListenRepeat.off ? muted : accent,
            ),
          ],
        );
      },
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.busy,
    required this.size,
    required this.background,
    required this.foreground,
    required this.playing,
    required this.onPressed,
  });

  final bool busy;
  final double size;
  final Color background;
  final Color foreground;
  final bool playing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final enabled = onPressed != null || busy;
    return Semantics(
      button: true,
      label: playing ? 'إيقاف مؤقت' : 'تشغيل',
      excludeSemantics: true,
      child: Material(
        color: enabled ? background : palette.lightGray,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: busy ? null : onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child:
                  busy
                      ? SizedBox(
                        width: 24.r,
                        height: 24.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: foreground,
                        ),
                      )
                      : Icon(
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: size * 0.56,
                        color: enabled ? foreground : palette.disabledText,
                      ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.icon,
    required this.tooltip,
    required this.on,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool on;
  final Color color;
  final Future<bool> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      isSelected: on,
      iconSize: 24.r,
      color: color,
      onPressed: () async {
        final saved = await onPressed();
        if (!saved && context.mounted) {
          showErrorSnackbar(context, 'تعذر حفظ اختيارك لمرة قادمة');
        }
      },
      icon: Icon(icon),
    );
  }
}

/// The surah's progress bar with elapsed and remaining time, polled from
/// the player while this widget is on screen.
class ListenScrubber extends StatefulWidget {
  const ListenScrubber({super.key, this.compact = false, this.onDark = false});

  /// A thinner track, for the dock under the Mushaf text.
  final bool compact;
  final bool onDark;

  @override
  State<ListenScrubber> createState() => _ListenScrubberState();
}

class _ListenScrubberState extends State<ListenScrubber> {
  late final QuranListenCubit _cubit;
  late final Stream<ListenProgress?> _progress;
  double? _dragged;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<QuranListenCubit>();
    _progress =
        Stream.periodic(
          const Duration(milliseconds: 250),
          (_) => _cubit.progress,
        ).distinct();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final accent = widget.onDark ? ColorsManager.white : palette.primaryPurple;
    final caption = TextStyles.caption.copyWith(
      color: widget.onDark ? Colors.white70 : palette.secondaryText,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return StreamBuilder<ListenProgress?>(
      stream: _progress,
      initialData: _cubit.progress,
      builder: (context, snapshot) {
        final progress = snapshot.data;
        final total = progress?.duration.inMilliseconds ?? 0;
        final max = total > 0 ? total.toDouble() : 1.0;
        final position = (_dragged ??
                progress?.position.inMilliseconds.toDouble() ??
                0.0)
            .clamp(0.0, max);
        final remaining = Duration(milliseconds: (max - position).round());
        return Column(
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: widget.compact ? 3 : 4,
                  activeTrackColor: accent,
                  inactiveTrackColor:
                      widget.onDark ? Colors.white24 : palette.lightGray,
                  thumbColor: accent,
                  overlayShape: SliderComponentShape.noOverlay,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                ),
                child: Slider(
                  value: position,
                  max: max,
                  semanticFormatterCallback:
                      (value) =>
                          'موضع التلاوة ${clock(Duration(milliseconds: value.round()))}',
                  onChanged:
                      progress == null
                          ? null
                          : (value) => setState(() => _dragged = value),
                  onChangeEnd:
                      progress == null
                          ? null
                          : (value) => _seek(progress.url, value),
                ),
              ),
            ),
            SizedBox(height: 4.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              textDirection: TextDirection.ltr,
              children: [
                Text(
                  clock(Duration(milliseconds: position.round())),
                  textDirection: TextDirection.ltr,
                  style: caption,
                ),
                Text(
                  total > 0 ? '-${clock(remaining)}' : '--:--',
                  textDirection: TextDirection.ltr,
                  style: caption,
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _seek(String url, double milliseconds) async {
    final success = await _cubit.seek(
      url,
      Duration(milliseconds: milliseconds.round()),
    );
    if (!mounted) return;
    setState(() => _dragged = null);
    if (!success) showErrorSnackbar(context, 'تعذر تغيير موضع التلاوة');
  }
}

/// «04:07», or «1:02:13» past the hour.
String clock(Duration duration) {
  final hours = duration.inHours;
  final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
  final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
  return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
}
