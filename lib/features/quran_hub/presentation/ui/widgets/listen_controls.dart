import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';

import '../../../domain/entities/hub_listening.dart';
import '../../logic/listen/quran_listen_cubit.dart';

/// The transport row of the full player: shuffle, previous, play, next,
/// repeat — drawn light on the player's night backdrop.
class ListenTransport extends StatelessWidget {
  const ListenTransport({super.key});

  @override
  Widget build(BuildContext context) {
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
            ),
            IconButton(
              tooltip: 'السابق',
              iconSize: 38.r,
              color: Colors.white,
              disabledColor: Colors.white24,
              onPressed: active == null ? null : cubit.previous,
              icon: const Icon(Icons.skip_next_rounded),
            ),
            _PlayButton(
              busy: busy,
              playing: playing,
              onPressed:
                  state is ListenIdle || state is ListenPreparing
                      ? null
                      : cubit.togglePlayPause,
            ),
            IconButton(
              tooltip: 'التالي',
              iconSize: 38.r,
              color: Colors.white,
              disabledColor: Colors.white24,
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
    required this.playing,
    required this.onPressed,
  });

  final bool busy;
  final bool playing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: playing ? 'إيقاف مؤقت' : 'تشغيل',
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: busy ? null : onPressed,
          child: SizedBox(
            width: 72.r,
            height: 72.r,
            child: Center(
              child:
                  busy
                      ? SizedBox(
                        width: 28.r,
                        height: 28.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Colors.black87,
                        ),
                      )
                      : Icon(
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 40.r,
                        color: Colors.black87,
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
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool on;
  final Future<bool> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      isSelected: on,
      iconSize: 24.r,
      color: on ? const Color(0xFFE8C77E) : Colors.white70,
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
  const ListenScrubber({super.key, this.light = true});

  /// Drawn light, for the player's night backdrop.
  final bool light;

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
    final fg =
        widget.light ? Colors.white : Theme.of(context).colorScheme.primary;
    final caption = TextStyles.caption.copyWith(
      color: widget.light ? Colors.white70 : null,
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
                  trackHeight: 4,
                  activeTrackColor: fg,
                  inactiveTrackColor: fg.withValues(alpha: 0.24),
                  thumbColor: fg,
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
            SizedBox(height: 6.h),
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
