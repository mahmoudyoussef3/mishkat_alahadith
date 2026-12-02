import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';

import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/listen/quran_listen_cubit.dart';
import '../../logic/reader/surah_reader_cubit.dart';
import '../widgets/hub_visuals.dart';
import '../widgets/listen_controls.dart';
import '../widgets/player/player_sheets.dart';
import '../widgets/player/player_text_view.dart';

/// The full player, as Quranify's: the surah's artwork — or its text,
/// following the ayah when played ayah by ayah — the reciter, the scrubber,
/// the transport, and the tools: speed, sleep timer, text, queue and
/// reciter.
///
/// Expects [QuranCatalogCubit] and [SurahReaderCubit] from its route.
class ListenPlayerScreen extends StatefulWidget {
  const ListenPlayerScreen({super.key});

  @override
  State<ListenPlayerScreen> createState() => _ListenPlayerScreenState();
}

class _ListenPlayerScreenState extends State<ListenPlayerScreen> {
  bool _showText = false;
  int? _textSurah;

  /// Loads the text of the surah playing, once the text is shown.
  void _syncText(QuranListenState state) {
    final surah = state.surahNumber;
    if (!_showText || surah == null || surah == _textSurah) return;
    _textSurah = surah;
    context.read<SurahReaderCubit>().open(surah);
  }

  void _toggleText() {
    setState(() => _showText = !_showText);
    _syncText(context.read<QuranListenCubit>().state);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final idle = context.select<QuranListenCubit, bool>(
      (cubit) => cubit.state is ListenIdle,
    );
    return BlocListener<QuranListenCubit, QuranListenState>(
      listenWhen:
          (a, b) =>
              a.surahNumber != b.surahNumber ||
              (b is ListenFailure && a is! ListenFailure),
      listener: (context, state) {
        _syncText(state);
        if (state is ListenFailure) showErrorSnackbar(context, state.message);
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: palette.heroBackground,
          body: _Backdrop(
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    const _TopBar(),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child:
                            _showText && !idle
                                ? const PlayerTextView(key: ValueKey('text'))
                                : const _Artwork(key: ValueKey('art')),
                      ),
                    ),
                    if (!idle) ...[
                      SizedBox(height: 12.h),
                      const _TrackInfo(),
                      SizedBox(height: 14.h),
                      const ListenScrubber(),
                      SizedBox(height: 10.h),
                      const ListenTransport(),
                      SizedBox(height: 14.h),
                      _ToolRow(showText: _showText, onToggleText: _toggleText),
                    ],
                    SizedBox(height: 8.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The night gradient behind the player, tinted by the reciter.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final reciterId = context.select<QuranListenCubit, int?>(
      (cubit) => switch (cubit.state) {
        ListenActive(:final reciter) ||
        ListenPreparing(:final reciter) ||
        ListenFailure(:final reciter) => reciter.id,
        ListenIdle() => null,
      },
    );
    final (start, _) =
        reciterId == null
            ? (palette.headerStart, palette.heroBackground)
            : tintOfReciter(reciterId).colors(palette);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [start, palette.heroBackground, const Color(0xFF07060D)],
          stops: const [0, 0.55, 1],
        ),
      ),
      child: child,
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final hasQueue = context.select<QuranListenCubit, bool>(
      (cubit) => cubit.state is ListenActive,
    );
    return Padding(
      padding: EdgeInsets.only(top: 4.h, bottom: 8.h),
      child: Row(
        children: [
          IconButton.filled(
            tooltip: 'إغلاق',
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
          ),
          Expanded(
            child: Text(
              'مشغّل القرآن',
              textAlign: TextAlign.center,
              style: TextStyles.labelLarge.copyWith(
                color: Colors.white70,
                letterSpacing: 0.4,
              ),
            ),
          ),
          IconButton.filled(
            tooltip: 'قائمة السور',
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              foregroundColor: Colors.white,
            ),
            onPressed: hasQueue ? () => showListenQueueSheet(context) : null,
            icon: const Icon(Icons.format_list_bulleted_rounded),
          ),
        ],
      ),
    );
  }
}

/// The surah's name in large calligraphy on the reciter's gradient, with
/// their avatar — the "cover" of what plays.
class _Artwork extends StatelessWidget {
  const _Artwork({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final state = context.watch<QuranListenCubit>().state;
    final catalog = context.watch<QuranCatalogCubit>().state.dataOrNull;
    final surah = catalog?.surah(state.surahNumber);
    final reciter = switch (state) {
      ListenActive(:final reciter) ||
      ListenPreparing(:final reciter) ||
      ListenFailure(:final reciter) => reciter,
      ListenIdle() => null,
    };
    if (reciter == null) {
      return Center(
        child: FilledButton.icon(
          onPressed:
              () => Navigator.of(context).pushNamed(Routes.quranHubReciters),
          icon: const Icon(Icons.headphones_rounded),
          label: const Text('اختر قارئاً للاستماع'),
        ),
      );
    }
    final (start, end) = tintOfReciter(reciter.id).colors(palette);
    final name =
        surah?.nameArabic ??
        (state is ListenActive ? state.currentTrack.surahNameArabic : '');
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          margin: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32.r),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [start, end],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Icon(
                  Icons.blur_circular_rounded,
                  size: 320.r,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
              Center(
                child: Padding(
                  padding: EdgeInsets.all(20.r),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'سورة',
                        style: TextStyles.titleMedium.copyWith(
                          color: palette.goldBright,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          name,
                          style: TextStyles.arabicTitle.copyWith(
                            fontSize: 64.sp,
                            color: Colors.white,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                bottom: 14.r,
                start: 14.r,
                child: ReciterAvatar(reciter: reciter, size: 52.r, ring: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackInfo extends StatelessWidget {
  const _TrackInfo();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final cubit = context.read<QuranListenCubit>();
    final state = context.watch<QuranListenCubit>().state;
    final surah = state.surahNumber;
    final (title, subtitle) = switch (state) {
      ListenActive(:final currentTrack, :final reciter) => (
        currentTrack.surahTitle,
        reciter.displayName,
      ),
      ListenPreparing(:final reciter) => ('جارٍ التجهيز…', reciter.displayName),
      ListenFailure(:final message) => ('تعذر التشغيل', message),
      ListenIdle() => ('—', ''),
    };
    final favorite = surah != null && state.preferences.isFavorite(surah);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.headlineSmall.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.bodyMedium.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
          color: favorite ? palette.goldBright : Colors.white70,
          onPressed: surah == null ? null : () => cubit.toggleFavorite(surah),
          icon: Icon(
            favorite ? Icons.star_rounded : Icons.star_outline_rounded,
          ),
        ),
      ],
    );
  }
}

class _ToolRow extends StatelessWidget {
  const _ToolRow({required this.showText, required this.onToggleText});

  final bool showText;
  final VoidCallback onToggleText;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuranListenCubit>();
    final state = context.watch<QuranListenCubit>().state;
    final sleeping = cubit.sleepEndsAt != null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Tool(
          tooltip: sleeping ? 'مؤقت النوم يعمل' : 'مؤقت النوم',
          onTap: () => showSleepTimerSheet(context),
          child: Icon(
            sleeping ? Icons.bedtime_rounded : Icons.bedtime_outlined,
            color: sleeping ? const Color(0xFFE8C77E) : Colors.white70,
          ),
        ),
        _Tool(
          tooltip: showText ? 'إخفاء نص السورة' : 'عرض نص السورة',
          onTap: onToggleText,
          child: Text(
            'ق',
            style: TextStyles.arabicTitle.copyWith(
              fontSize: 22.sp,
              color: showText ? const Color(0xFFE8C77E) : Colors.white70,
            ),
          ),
        ),
        _Tool(
          tooltip: 'سرعة التلاوة',
          onTap: () async {
            final saved = await cubit.cycleSpeed();
            if (!saved && context.mounted) {
              showErrorSnackbar(context, 'تعذر حفظ سرعة التلاوة');
            }
          },
          child: Text(
            '${toArabicDigits(state.preferences.speed.factor.toStringAsFixed(state.preferences.speed.factor == 1 ? 0 : 2))}×',
            style: TextStyles.labelLarge.copyWith(color: Colors.white70),
          ),
        ),
        _Tool(
          tooltip: 'اختيار القارئ',
          onTap: () => showReciterPickerSheet(context),
          child: const Icon(
            Icons.record_voice_over_rounded,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Semantics(
      button: true,
      label: tooltip,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 28.r,
        child: SizedBox(width: 48.r, height: 48.r, child: Center(child: child)),
      ),
    ),
  );
}
