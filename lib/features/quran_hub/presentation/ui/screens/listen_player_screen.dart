import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/listen/quran_listen_cubit.dart';
import '../widgets/hub_visuals.dart';
import '../widgets/listen_controls.dart';
import '../widgets/player/player_sheets.dart';
import '../widgets/player/player_text_view.dart';
import '../widgets/surah_download_button.dart';

/// The full player with an optional Mushaf reading view.
class ListenPlayerScreen extends StatefulWidget {
  const ListenPlayerScreen({super.key});

  @override
  State<ListenPlayerScreen> createState() => _ListenPlayerScreenState();
}

class _ListenPlayerScreenState extends State<ListenPlayerScreen> {
  bool _showText = false;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final surah = context.select<QuranListenCubit, int?>(
      (cubit) => cubit.state.surahNumber,
    );
    final paper = _showText && surah != null;
    final content = SafeArea(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _TopBar(paper: paper),
          ),
          Expanded(
            child:
                paper
                    ? PlayerTextView(key: ValueKey(surah), surah: surah)
                    : Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: const _Artwork(),
                    ),
          ),
          if (surah != null)
            _PlaybackDock(
              paper: paper,
              onToggleText: () => setState(() => _showText = !_showText),
            ),
        ],
      ),
    );

    return BlocListener<QuranListenCubit, QuranListenState>(
      listenWhen: (a, b) => b is ListenFailure && a is! ListenFailure,
      listener: (context, state) {
        if (state is ListenFailure) showErrorSnackbar(context, state.message);
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value:
              paper
                  ? SystemUiOverlayStyle.dark.copyWith(
                    systemNavigationBarColor:
                        AppPalette.light.secondaryBackground,
                    systemNavigationBarIconBrightness: Brightness.dark,
                  )
                  : SystemUiOverlayStyle.light,
          child:
              paper
                  ? AppPaletteOverride(
                    palette: AppPalette.light,
                    child: Scaffold(
                      backgroundColor: AppPalette.light.secondaryBackground,
                      body: content,
                    ),
                  )
                  : Scaffold(
                    backgroundColor: palette.heroBackground,
                    body: _Backdrop(child: content),
                  ),
        ),
      ),
    );
  }
}

class _PlaybackDock extends StatelessWidget {
  const _PlaybackDock({required this.paper, required this.onToggleText});

  final bool paper;
  final VoidCallback onToggleText;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      decoration:
          paper
              ? BoxDecoration(
                color: palette.cardBackground,
                border: Border(top: BorderSide(color: palette.border)),
              )
              : null,
      padding: EdgeInsetsDirectional.fromSTEB(
        20.w,
        paper ? 4.h : 12.h,
        20.w,
        paper ? 2.h : 8.h,
      ),
      child: Column(
        children: [
          _TrackInfo(paper: paper),
          if (!paper) SizedBox(height: 14.h),
          ListenScrubber(light: !paper, compact: paper),
          if (!paper) SizedBox(height: 10.h),
          ListenTransport(paper: paper),
          if (!paper) SizedBox(height: 14.h),
          _ToolRow(showText: paper, onToggleText: onToggleText),
        ],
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
  const _TopBar({required this.paper});

  final bool paper;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final foreground = paper ? palette.primaryText : Colors.white;
    final fill =
        paper ? palette.goldSoft : Colors.white.withValues(alpha: 0.12);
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
              backgroundColor: fill,
              foregroundColor: foreground,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
          ),
          Expanded(
            child: Text(
              paper ? 'المصحف' : 'مشغّل القرآن',
              textAlign: TextAlign.center,
              style: TextStyles.labelLarge.copyWith(
                color: paper ? palette.secondaryText : Colors.white70,
              ),
            ),
          ),
          IconButton.filled(
            tooltip: 'قائمة السور',
            style: IconButton.styleFrom(
              backgroundColor: fill,
              foregroundColor: foreground,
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
  const _Artwork();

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
  const _TrackInfo({required this.paper});

  final bool paper;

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
                style: (paper
                        ? TextStyles.titleMedium
                        : TextStyles.headlineSmall)
                    .copyWith(
                      color: paper ? palette.primaryText : Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.bodyMedium.copyWith(
                  color: paper ? palette.secondaryText : Colors.white70,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
          color:
              favorite
                  ? (paper ? palette.goldInk : palette.goldBright)
                  : (paper ? palette.secondaryText : Colors.white70),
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
    final palette = AppPaletteOverride.of(context);
    final muted = showText ? palette.secondaryText : Colors.white70;
    final accent = showText ? palette.goldInk : palette.goldBright;
    final sleeping = context.select<QuranListenCubit, bool>(
      (cubit) => cubit.sleepEndsAt != null,
    );
    final (surah, reciter) = context
        .select<QuranListenCubit, (int?, HubReciter?)>(
          (cubit) => switch (cubit.state) {
            ListenActive(:final surahNumber, :final reciter) ||
            ListenPreparing(:final surahNumber, :final reciter) ||
            ListenFailure(
              :final surahNumber,
              :final reciter,
            ) => (surahNumber, reciter),
            ListenIdle() => (null, null),
          },
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Tool(
          tooltip: sleeping ? 'مؤقت النوم يعمل' : 'مؤقت النوم',
          onTap: () => showSleepTimerSheet(context),
          child: Icon(
            sleeping ? Icons.bedtime_rounded : Icons.bedtime_outlined,
            color: sleeping ? accent : muted,
          ),
        ),
        _Tool(
          tooltip: showText ? 'إخفاء نص السورة' : 'عرض نص السورة',
          onTap: onToggleText,
          child: Icon(
            showText ? Icons.menu_book_rounded : Icons.menu_book_outlined,
            color: showText ? accent : muted,
          ),
        ),
        _Tool(
          tooltip: 'اختيار القارئ',
          onTap: () => showReciterPickerSheet(context),
          child: Icon(Icons.record_voice_over_rounded, color: muted),
        ),
        if (surah != null && reciter != null && reciter.supportsSurahAudio)
          SurahDownloadButton(
            surah: surah,
            reciter: reciter,
            color: muted,
            activeColor: accent,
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
