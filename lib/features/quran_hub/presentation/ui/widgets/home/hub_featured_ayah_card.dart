import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../domain/entities/hub_reading.dart';
import '../../../logic/catalog/quran_hub_cubits.dart';
import '../../../logic/common/hub_load.dart';
import '../../helpers/hub_navigation.dart';
import '../hub_visuals.dart';
import 'featured_ayah_share_sheet.dart';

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
              duration: AppMotion.base,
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

class _Card extends StatelessWidget {
  const _Card({super.key, required this.ayah});

  final FeaturedAyah ayah;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final reference =
        'سورة ${ayah.surahNameArabic} · ${ayahLabel(ayah.verse.ayah)}';
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: palette.featuredWash,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        border: Border.all(color: palette.featuredBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppBadge(
                label: 'آية اليوم',
                background: palette.lightGray,
                foreground: palette.primaryText,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          QuranVerseText(
            text: ayah.verse.arabic,
            color: palette.primaryText,
            size: 22.sp,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            reference,
            style: TextStyles.caption.copyWith(color: palette.secondaryText),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      () => HubNavigation.openAyah(
                        context,
                        ayah.surahNumber,
                        ayah.verse.ayah,
                      ),
                  icon: const Icon(Icons.auto_stories_rounded),
                  label: const Text('تدبّر الآية'),
                ),
              ),
              SizedBox(width: 8.w),
              AppIconButton(
                icon: Icons.share_rounded,
                tooltip: 'مشاركة',
                variant: AppIconButtonVariant.outlined,
                size: 48.r,
                onPressed:
                    () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (_) => FeaturedAyahShareSheet(ayah: ayah),
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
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
          color: palette.shimmerBase,
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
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
    final palette = AppPaletteOverride.of(context);
    return UmmahCard(
      onTap: onRetry,
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, color: palette.secondaryText),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'تعذر عرض آية اليوم. اضغط لإعادة المحاولة',
              style: TextStyles.bodyMedium.copyWith(color: palette.primaryText),
            ),
          ),
        ],
      ),
    );
  }
}
