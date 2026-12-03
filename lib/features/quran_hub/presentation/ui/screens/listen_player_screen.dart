import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/listen/quran_listen_cubit.dart';
import '../helpers/hub_navigation.dart';
import '../widgets/hub_visuals.dart';
import '../widgets/listen_controls.dart';
import '../widgets/player/player_sheets.dart';
import '../widgets/surah_download_button.dart';

/// The full player: what plays, its controls, and a way into the mushaf
/// to read along. Listening is to whole surahs; reading lives in the
/// mushaf.
class ListenPlayerScreen extends StatelessWidget {
  const ListenPlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final playing = context.select<QuranListenCubit, bool>(
      (cubit) => cubit.state.surahNumber != null,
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
              palette.isDark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: palette.secondaryBackground,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: const _TopBar(),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: const _Artwork(),
                    ),
                  ),
                  if (playing) const _PlaybackDock(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaybackDock extends StatelessWidget {
  const _PlaybackDock();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(20.w, 12.h, 20.w, 8.h),
      child: Column(
        children: [
          const _TrackInfo(),
          SizedBox(height: 16.h),
          const ListenScrubber(),
          SizedBox(height: 8.h),
          const ListenTransport(),
          SizedBox(height: 16.h),
          const _ToolRow(),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final hasQueue = context.select<QuranListenCubit, bool>(
      (cubit) => cubit.state is ListenActive,
    );
    return Padding(
      padding: EdgeInsets.only(top: 4.h, bottom: 8.h),
      child: Row(
        children: [
          AppIconButton(
            tooltip: 'إغلاق',
            icon: Icons.keyboard_arrow_down_rounded,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Text(
              'مشغّل القرآن',
              textAlign: TextAlign.center,
              style: TextStyles.titleSmall.copyWith(
                color: palette.secondaryText,
              ),
            ),
          ),
          AppIconButton(
            tooltip: 'قائمة السور',
            icon: Icons.format_list_bulleted_rounded,
            onPressed: hasQueue ? () => showListenQueueSheet(context) : null,
          ),
        ],
      ),
    );
  }
}

/// The surah's name in large calligraphy on the Quran's accent ground, with
/// the reciter's avatar: the "cover" of what plays.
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
    final name =
        surah?.nameArabic ??
        (state is ListenActive ? state.currentTrack.surahNameArabic : '');
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          margin: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: palette.goldSoft,
            borderRadius: BorderRadius.circular(AppRadius.lg.r),
            border: Border.all(color: palette.border),
          ),
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: EdgeInsets.all(20.r),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'سورة',
                        style: TextStyles.titleMedium.copyWith(
                          color: palette.goldInk,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          name,
                          style: TextStyles.arabicTitle.copyWith(
                            fontSize: 64.sp,
                            color: palette.goldInk,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                bottom: 16.r,
                start: 16.r,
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
                style: TextStyles.sectionTitle.copyWith(
                  color: palette.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.bodyMedium.copyWith(
                  color: palette.secondaryText,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
          color: favorite ? palette.primaryGold : palette.secondaryText,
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
  const _ToolRow();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final muted = palette.secondaryText;
    final accent = palette.purpleText;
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
    final startPage = context.select<QuranCatalogCubit, int?>(
      (cubit) => cubit.state.dataOrNull?.surah(surah)?.startPage,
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
        // Only once the catalogue knows where the surah begins.
        if (startPage != null)
          _Tool(
            tooltip: 'قراءة السورة في المصحف',
            onTap:
                () => HubNavigation.openReader(
                  context,
                  page: startPage,
                  surah: surah,
                ),
            child: Icon(Icons.menu_book_outlined, color: muted),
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
