import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../domain/entities/hub_catalog.dart';
import '../../../../domain/entities/hub_listening.dart';
import '../../../../domain/entities/hub_reading.dart';
import '../../../../domain/services/tajweed_markup.dart';
import '../../../logic/catalog/quran_hub_cubits.dart';
import '../../../logic/common/hub_load.dart';
import '../../../logic/listen/quran_listen_cubit.dart';
import '../../helpers/hub_navigation.dart';
import '../hub_visuals.dart';

/// The same daily ayah featured in the app's widgets and reminders.
class HubFeaturedAyahCard extends StatefulWidget {
  const HubFeaturedAyahCard({super.key});

  @override
  State<HubFeaturedAyahCard> createState() => _HubFeaturedAyahCardState();
}

class _HubFeaturedAyahCardState extends State<HubFeaturedAyahCard>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<FeaturedAyahCubit>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: BlocBuilder<FeaturedAyahCubit, HubLoad<FeaturedAyah>>(
        builder:
            (context, state) => AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: switch (state) {
                HubLoaded(:final data) => _Card(
                  key: ValueKey(data.verse.verseKey),
                  ayah: data,
                ),
                HubLoading(previous: final previous?) => _Card(
                  key: ValueKey(previous.verse.verseKey),
                  ayah: previous,
                ),
                HubLoading() => const _Placeholder(),
                HubLoadFailed() => _Unavailable(
                  onRetry: context.read<FeaturedAyahCubit>().load,
                ),
              },
            ),
      ),
    );
  }
}

class _Card extends StatefulWidget {
  const _Card({super.key, required this.ayah});

  final FeaturedAyah ayah;

  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  bool _loadingAudio = false;

  FeaturedAyah get ayah => widget.ayah;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final reference =
        'سورة ${ayah.surahNameArabic} · ${ayahLabel(ayah.verse.ayah)}';
    return HeroSurface(
      padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: palette.goldBright,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  'آية اليوم',
                  style: TextStyles.labelSmall.copyWith(
                    color: palette.onGoldBright,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          QuranVerseText(
            text: ayah.verse.arabic,
            color: Colors.white,
            size: 22.sp,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10.h),
          Text(
            reference,
            style: TextStyles.caption.copyWith(color: palette.goldBright),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: _loadingAudio ? null : _listen,
                  icon:
                      _loadingAudio
                          ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.play_arrow_rounded),
                  label: const Text('استمع إليها'),
                ),
              ),
              SizedBox(width: 8.w),
              _RoundAction(
                icon: Icons.auto_stories_rounded,
                tooltip: 'تدبّر الآية',
                onTap:
                    () => HubNavigation.openAyah(
                      context,
                      ayah.surahNumber,
                      ayah.verse.ayah,
                    ),
              ),
              SizedBox(width: 8.w),
              _RoundAction(
                icon: Icons.share_rounded,
                tooltip: 'مشاركة',
                onTap:
                    () => UmmahShare.share(
                      '${TajweedMarkup.strip(ayah.verse.arabic)}\n\n'
                      '﴿$reference﴾',
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The ayah alone, in the listener's reciter's voice.
  Future<void> _listen() async {
    setState(() => _loadingAudio = true);
    final result = await context.read<FeaturedAyahCubit>().audio(ayah);
    if (!mounted) return;
    setState(() => _loadingAudio = false);
    final recordings = switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const <ReciterAyahAudio>[],
    };
    final listen = context.read<QuranListenCubit>();
    final id = listen.state.preferences.reciterId;
    final audio =
        recordings.where((a) => a.reciterId == id).firstOrNull ??
        recordings.firstOrNull;
    if (audio == null) {
      showErrorSnackbar(context, 'تعذر تشغيل آية اليوم، حاول مرة أخرى');
      return;
    }
    HubNavigation.openPlayer(context);
    await listen.preview(
      ListenTrack(
        surahNumber: ayah.surahNumber,
        surahNameArabic: ayah.surahNameArabic,
        surahNameEnglish: ayah.surahNameEnglish,
        reciter: HubReciter(
          id: audio.reciterId,
          name: audio.reciterName,
          nameArabic: audio.reciterNameArabic,
          style: audio.style,
        ),
        url: audio.url,
        ayah: ayah.verse.ayah,
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: tooltip,
    style: IconButton.styleFrom(
      backgroundColor: Colors.white.withValues(alpha: 0.14),
      foregroundColor: Colors.white,
    ),
    onPressed: onTap,
    icon: Icon(icon),
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Shimmer.fromColors(
      baseColor: palette.shimmerBase,
      highlightColor: palette.shimmerHighlight,
      child: Container(
        height: 240.h,
        decoration: BoxDecoration(
          color: palette.cardBackground,
          borderRadius: BorderRadius.circular(24.r),
        ),
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return HeroSurface(
      onTap: onRetry,
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, color: Colors.white70),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'تعذر عرض آية اليوم. اضغط لإعادة المحاولة',
              style: TextStyles.bodyMedium.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
