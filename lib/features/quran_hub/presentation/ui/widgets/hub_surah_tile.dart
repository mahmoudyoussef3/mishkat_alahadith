import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../logic/listen/quran_listen_cubit.dart';
import 'hub_visuals.dart';
import 'surah_download_button.dart';

/// What can be done with a surah from its row's menu.
enum SurahAction { play, read, tafsir, reciters, favorite }

/// A surah row as on Quranify: a numbered square (an equaliser while it
/// plays), the Arabic name over where it was revealed and its length, and
/// a menu. Watches only whether this surah plays and is a favourite.
class HubSurahTile extends StatelessWidget {
  const HubSurahTile({
    super.key,
    required this.surah,
    required this.onTap,
    required this.onAction,
    this.quickAction,
    this.reciter,
  });

  final HubSurah surah;
  final VoidCallback onTap;
  final ValueChanged<SurahAction> onAction;
  final SurahAction? quickAction;

  /// Who the row plays the surah by: offered for download when given and
  /// recorded whole.
  final HubReciter? reciter;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final (playing, favorite) = context.select<QuranListenCubit, (bool, bool)>(
      (cubit) => (
        cubit.state.surahNumber == surah.number && cubit.state is! ListenIdle,
        cubit.state.preferences.isFavorite(surah.number),
      ),
    );
    return UmmahListTile(
      onTap: onTap,
      selected: playing,
      leading: UmmahNumberBadge(number: surah.number, active: playing),
      title: 'سورة ${surah.nameArabic}',
      titleStyle: TextStyles.titleSmall.copyWith(
        color: palette.primaryText,
        fontWeight: FontWeight.w800,
      ),
      subtitle: surahSubtitle(surah),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (favorite)
            Padding(
              padding: EdgeInsetsDirectional.only(end: 2.w),
              child: Icon(
                Icons.star_rounded,
                size: 18.r,
                color: palette.primaryGold,
              ),
            ),
          if (quickAction == SurahAction.play)
            IconButton(
              tooltip: 'استماع',
              color: palette.primaryPurple,
              onPressed: () => onAction(SurahAction.play),
              icon: const Icon(Icons.play_circle_outline_rounded),
            ),
          if (reciter case final reciter? when reciter.supportsSurahAudio)
            SurahDownloadButton(surah: surah.number, reciter: reciter),
          PopupMenuButton<SurahAction>(
            tooltip: 'خيارات السورة',
            icon: Icon(Icons.more_horiz_rounded, color: palette.secondaryText),
            onSelected: onAction,
            itemBuilder:
                (_) => [
                  if (quickAction != SurahAction.play)
                    _item(SurahAction.play, Icons.play_arrow_rounded, 'استماع'),
                  _item(
                    SurahAction.read,
                    Icons.chrome_reader_mode_rounded,
                    'قراءة',
                  ),
                  _item(SurahAction.tafsir, Icons.menu_book_rounded, 'التفسير'),
                  _item(
                    SurahAction.reciters,
                    Icons.record_voice_over_rounded,
                    'كل القرّاء',
                  ),
                  _item(
                    SurahAction.favorite,
                    favorite ? Icons.star_outline_rounded : Icons.star_rounded,
                    favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                  ),
                ],
          ),
        ],
      ),
    );
  }

  static PopupMenuItem<SurahAction> _item(
    SurahAction action,
    IconData icon,
    String label,
  ) => PopupMenuItem(
    value: action,
    child: Row(
      children: [Icon(icon, size: 20), const SizedBox(width: 10), Text(label)],
    ),
  );
}
