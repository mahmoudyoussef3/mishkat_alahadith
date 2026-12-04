import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/listen/quran_listen_cubit.dart';
import '../helpers/hub_navigation.dart';
import '../widgets/hub_visuals.dart';
import '../widgets/listen_controls.dart';
import '../widgets/player/player_sheets.dart';
import '../widgets/surah_download_button.dart';

const _playerViolet = Color(0xFF4E38A5);
const _playerBlack = Color(0xFF090810);
const _playerMuted = Color(0xFFB8B4C4);
const _coverGold = Color(0xFFF2CD70);

/// The full player: what plays, its controls, and a way into the mushaf
/// to read along. Listening is to whole surahs; reading lives in the
/// mushaf.
class ListenPlayerScreen extends StatelessWidget {
  const ListenPlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hasTrack = context.select<QuranListenCubit, bool>(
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
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: _playerBlack,
            body: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_playerViolet, Color(0xFF1F183B), _playerBlack],
                  stops: [0, 0.57, 1],
                ),
              ),
              child: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.s5,
                      ),
                      child: Column(
                        children: [
                          const _TopBar(),
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final coverLimit = (constraints.maxHeight - 350)
                                    .clamp(136.0, 380.0);
                                final coverSize = (constraints.maxWidth - 16)
                                    .clamp(136.0, coverLimit);
                                final coverInset = (constraints.maxHeight -
                                        coverSize -
                                        310)
                                    .clamp(0.0, 60.0);
                                return CustomScrollView(
                                  slivers: [
                                    SliverFillRemaining(
                                      hasScrollBody: false,
                                      child: Column(
                                        mainAxisAlignment:
                                            hasTrack
                                                ? MainAxisAlignment.spaceBetween
                                                : MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Padding(
                                            padding: EdgeInsetsDirectional.only(
                                              top: hasTrack ? coverInset : 0,
                                            ),
                                            child: SizedBox(
                                              width: coverSize,
                                              height: coverSize,
                                              child: const _Artwork(),
                                            ),
                                          ),
                                          if (hasTrack) const _PlaybackDock(),
                                          if (!hasTrack)
                                            FilledButton.icon(
                                              onPressed:
                                                  () => Navigator.of(
                                                    context,
                                                  ).pushNamed(
                                                    Routes.quranHubReciters,
                                                  ),
                                              icon: const Icon(
                                                Icons.headphones_rounded,
                                              ),
                                              label: const Text(
                                                'اختر قارئاً للاستماع',
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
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
      padding: EdgeInsetsDirectional.only(top: 16.h, bottom: 12.h),
      child: Column(
        children: [
          const _TrackInfo(),
          SizedBox(height: 8.h),
          const ListenScrubber(onDark: true),
          SizedBox(height: 10.h),
          const ListenTransport(onDark: true),
          SizedBox(height: 18.h),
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
    final hasQueue = context.select<QuranListenCubit, bool>(
      (cubit) => cubit.state is ListenActive,
    );
    final buttonStyle = IconButton.styleFrom(
      backgroundColor: Colors.white.withValues(alpha: 0.12),
      foregroundColor: ColorsManager.white,
      disabledForegroundColor: Colors.white38,
      shape: const CircleBorder(),
    );
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 6.h, bottom: 12.h),
      child: Row(
        children: [
          IconButton(
            tooltip: 'إغلاق',
            style: buttonStyle,
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Text(
              'مشغّل القرآن',
              textAlign: TextAlign.center,
              style: TextStyles.titleMedium.copyWith(color: _playerMuted),
            ),
          ),
          IconButton(
            tooltip: 'قائمة السور',
            style: buttonStyle,
            icon: const Icon(Icons.format_list_bulleted_rounded),
            onPressed: hasQueue ? () => showListenQueueSheet(context) : null,
          ),
        ],
      ),
    );
  }
}

class _Artwork extends StatelessWidget {
  const _Artwork();

  @override
  Widget build(BuildContext context) {
    final (surahNumber, playingName) = context
        .select<QuranListenCubit, (int?, String?)>(
          (cubit) => (
            cubit.state.surahNumber,
            cubit.state.currentTrack?.surahNameArabic,
          ),
        );
    final name =
        context.select<QuranCatalogCubit, String?>(
          (cubit) => cubit.state.dataOrNull?.surah(surahNumber)?.nameArabic,
        ) ??
        playingName;
    final reciter = context.select<QuranListenCubit, HubReciter?>(
      (cubit) => switch (cubit.state) {
        ListenActive(:final reciter) ||
        ListenPreparing(:final reciter) ||
        ListenFailure(:final reciter) => reciter,
        ListenIdle() => null,
      },
    );
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topEnd,
          end: AlignmentDirectional.bottomStart,
          colors: [_playerViolet, Color(0xFF201638)],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: _playerBlack.withValues(alpha: 0.42),
            blurRadius: 32,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _CoverMotif()),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child:
                  name == null || name.isEmpty
                      ? const Icon(
                        Icons.headphones_rounded,
                        color: _coverGold,
                        size: 48,
                      )
                      : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'سورة',
                              style: TextStyles.caption.copyWith(
                                color: _coverGold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              name,
                              style: TextStyles.sectionTitle.copyWith(
                                fontSize: 68,
                                fontWeight: FontWeight.w700,
                                color: ColorsManager.white,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
            ),
          ),
          if (reciter != null)
            PositionedDirectional(
              bottom: 14,
              start: 14,
              child: ReciterAvatar(reciter: reciter, size: 52, ring: true),
            ),
        ],
      ),
    );
  }
}

class _CoverMotif extends CustomPainter {
  const _CoverMotif();

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide;
    final center = size.center(Offset.zero);
    final paint = Paint()..color = ColorsManager.white.withValues(alpha: 0.055);
    canvas.drawCircle(
      center,
      unit * 0.375,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.08,
    );
    paint.style = PaintingStyle.fill;
    for (final (x, y, radius) in const [
      (-0.083, -0.21, 0.021),
      (0.083, -0.21, 0.021),
      (-0.21, -0.083, 0.021),
      (0.21, -0.083, 0.021),
      (-0.083, -0.083, 0.042),
      (0.083, -0.083, 0.042),
      (-0.21, 0.083, 0.021),
      (0.21, 0.083, 0.021),
      (-0.083, 0.083, 0.042),
      (0.083, 0.083, 0.042),
      (-0.083, 0.21, 0.021),
      (0.083, 0.21, 0.021),
    ]) {
      canvas.drawCircle(
        center + Offset(x * unit, y * unit),
        radius * unit,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CoverMotif oldDelegate) => false;
}

class _TrackInfo extends StatelessWidget {
  const _TrackInfo();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuranListenCubit>();
    final state = context.watch<QuranListenCubit>().state;
    final surah = state.surahNumber;
    final (title, reciter, subtitle) = switch (state) {
      ListenActive(:final reciter, :final currentTrack) => (
        currentTrack.surahTitle,
        reciter,
        reciter.displayName,
      ),
      ListenPreparing(:final reciter) => (
        'جارٍ التجهيز…',
        reciter,
        reciter.displayName,
      ),
      ListenFailure(:final reciter, :final message) => (
        'تعذر التشغيل',
        reciter,
        message,
      ),
      ListenIdle() => ('', null, ''),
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
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.sectionTitle.copyWith(
                  color: ColorsManager.white,
                  fontSize: 20,
                ),
              ),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.bodyMedium.copyWith(
                    color: _playerMuted,
                    fontSize: 14,
                  ),
                ),
            ],
          ),
        ),
        if (surah != null && reciter != null && reciter.supportsSurahAudio)
          SurahDownloadButton(
            surah: surah,
            reciter: reciter,
            color: _playerMuted,
            activeColor: _coverGold,
          ),
        IconButton(
          tooltip: favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
          color: favorite ? _coverGold : _playerMuted,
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
    final sleeping = context.select<QuranListenCubit, bool>(
      (cubit) => cubit.sleepEndsAt != null,
    );
    final surah = context.select<QuranListenCubit, int?>(
      (cubit) => cubit.state.surahNumber,
    );
    // A page the catalogue does not know is 0, which the mushaf would turn
    // into its first page: no way in rather than the wrong surah.
    final startPage = context.select<QuranCatalogCubit, int?>(
      (cubit) => switch (cubit.state.dataOrNull?.surah(surah)?.startPage) {
        final page? when page > 0 => page,
        _ => null,
      },
    );
    final speed = context.select<QuranListenCubit, double>(
      (cubit) => cubit.state.preferences.speed.factor,
    );
    final speedLabel = speed == 1 ? '1' : speed.toString();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          tooltip: sleeping ? 'مؤقت النوم يعمل' : 'مؤقت النوم',
          color: sleeping ? _coverGold : _playerMuted,
          icon: Icon(sleeping ? Icons.bedtime_rounded : Icons.bedtime_outlined),
          onPressed: () => showSleepTimerSheet(context),
        ),
        if (startPage != null)
          IconButton(
            tooltip: 'قراءة السورة في المصحف',
            onPressed:
                () => HubNavigation.openReader(
                  context,
                  page: startPage,
                  surah: surah,
                ),
            icon: Text(
              'ق',
              style: TextStyles.sectionTitle.copyWith(
                color: _playerMuted,
                fontSize: 27,
              ),
            ),
          ),
        IconButton(
          tooltip: 'سرعة التشغيل',
          onPressed: () async {
            final saved = await context.read<QuranListenCubit>().cycleSpeed();
            if (!saved && context.mounted) {
              showErrorSnackbar(context, 'تعذر حفظ اختيارك لمرة قادمة');
            }
          },
          icon: Text(
            '$speedLabel×',
            textDirection: TextDirection.ltr,
            style: TextStyles.caption.copyWith(
              color: _playerMuted,
              fontSize: 14,
            ),
          ),
        ),
        IconButton(
          tooltip: 'اختيار القارئ',
          color: _playerMuted,
          icon: const Icon(Icons.record_voice_over_rounded),
          onPressed: () => showReciterPickerSheet(context),
        ),
      ],
    );
  }
}
