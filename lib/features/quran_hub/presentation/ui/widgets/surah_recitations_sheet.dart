import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

import '../../../domain/entities/hub_audio.dart';
import '../../../domain/entities/hub_catalog.dart';
import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/common/hub_load.dart';
import '../../logic/listen/quran_listen_cubit.dart';
import 'hub_visuals.dart';

/// Every reciter's recording of [surah] (`GET /api/quran/audio/{surah}`),
/// to play it with one of them.
Future<void> showSurahRecitationsSheet(
  BuildContext context,
  HubSurah surah,
  QuranCatalog catalog,
) {
  final listen = context.read<QuranListenCubit>();
  final navigator = Navigator.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppPaletteOverride.of(context).secondaryBackground,
    builder:
        (sheetContext) => BlocProvider(
          create: (_) => getIt<SurahRecitationsCubit>()..open(surah.number),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: _RecitationsBody(
              surah: surah,
              onPlay: (reciter) {
                Navigator.of(sheetContext).pop();
                navigator.pushNamed(Routes.quranHubPlayer);
                listen.playSurah(surah.number, reciter: reciter);
              },
            ),
          ),
        ),
  );
}

class _RecitationsBody extends StatelessWidget {
  const _RecitationsBody({required this.surah, required this.onPlay});

  final HubSurah surah;
  final ValueChanged<HubReciter> onPlay;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder:
          (context, controller) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سورة ${surah.nameArabic} بأصوات القرّاء',
                      style: TextStyles.titleLarge.copyWith(
                        color: palette.primaryText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'اختر قارئاً لتستمع إلى السورة كاملة',
                      style: TextStyles.caption.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<
                  SurahRecitationsCubit,
                  HubLoad<SurahRecitations>
                >(
                  builder:
                      (context, state) => switch (state) {
                        HubLoading() => const UmmahLoadingList(count: 5),
                        HubLoadFailed(:final message) => StateMessage.error(
                          message: message,
                          onRetry: context.read<SurahRecitationsCubit>().load,
                        ),
                        HubLoaded(:final data) => ListView.builder(
                          controller: controller,
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          itemCount: data.recordings.length,
                          itemBuilder: (context, index) {
                            final (reciter, _) = data.recordings[index];
                            return UmmahListTile(
                              onTap: () => onPlay(reciter),
                              leading: ReciterAvatar(
                                reciter: reciter,
                                size: 44.r,
                              ),
                              title: reciter.displayName,
                              subtitle: reciter.name,
                              trailing: Icon(
                                Icons.play_circle_fill_rounded,
                                size: 32.r,
                                color: palette.primaryPurple,
                              ),
                            );
                          },
                        ),
                      },
                ),
              ),
            ],
          ),
    );
  }
}
