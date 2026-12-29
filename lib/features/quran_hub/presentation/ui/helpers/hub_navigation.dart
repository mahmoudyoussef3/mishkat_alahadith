import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';

import 'package:mishkat_almasabih/features/quran/presentation/ui/models/mushaf_reader_args.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../../domain/entities/hub_listening.dart';
import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/listen/quran_listen_cubit.dart';
import '../models/quran_hub_args.dart';
import '../widgets/hub_surah_tile.dart';
import '../widgets/surah_recitations_sheet.dart';

/// The hub's moves between screens and onto the player, shared by its
/// screens so a surah behaves the same wherever it is listed.
abstract final class HubNavigation {
  /// The listener's reciter in [catalog], else the first one.
  static HubReciter? preferredReciter(
    BuildContext context,
    QuranCatalog catalog, {
    bool ayahAudio = false,
  }) {
    final id = context.read<QuranListenCubit>().state.preferences.reciterId;
    final available =
        ayahAudio
            ? catalog.reciters.where((reciter) => reciter.supportsAyahAudio)
            : catalog.reciters;
    return available.where((reciter) => reciter.id == id).firstOrNull ??
        available.firstOrNull;
  }

  /// Plays the whole of [surah] — by [reciter], else the listener's — then
  /// the rest of [queue], and opens the full player unless not
  /// [openPlayer].
  ///
  /// Listening is always to whole surahs: reading ayah by ayah, and hearing
  /// one ayah, belong to the mushaf. A listener left on ayah by ayah by an
  /// earlier version is moved back to whole surahs here.
  static Future<void> play(
    BuildContext context,
    QuranCatalog catalog,
    int surah, {
    HubReciter? reciter,
    List<int>? queue,
    bool openPlayer = true,
  }) async {
    final chosen = reciter ?? preferredReciter(context, catalog);
    if (chosen == null) {
      showErrorSnackbar(context, 'لا يتوفر قارئ الآن، حاول لاحقاً');
      return;
    }
    final cubit = context.read<QuranListenCubit>();
    if (openPlayer) Navigator.of(context).pushNamed(Routes.quranHubPlayer);
    await cubit.playSurah(
      surah,
      reciter: chosen,
      queue: queue,
      mode: ListenMode.surah,
    );
  }

  static void openPlayer(BuildContext context) =>
      Navigator.of(context).pushNamed(Routes.quranHubPlayer);

  /// Opens the mushaf — the app's reading mode — at [page], in [surah].
  static void openReader(
    BuildContext context, {
    required int page,
    int? surah,
  }) => Navigator.of(context).pushNamed(
    Routes.mushafReader,
    arguments: MushafReaderArgs(initialPage: page, surahNumber: surah),
  );

  static void openAyah(BuildContext context, int surah, int ayah) =>
      Navigator.of(
        context,
      ).pushNamed(Routes.quranHubAyah, arguments: AyahStudyArgs(surah, ayah));

  static void openReciter(BuildContext context, HubReciter reciter) =>
      Navigator.of(
        context,
      ).pushNamed(Routes.quranHubReciter, arguments: ReciterArgs(reciter.id));

  /// Does [action] for [surah] from its row's menu.
  static Future<void> onSurahAction(
    BuildContext context,
    QuranCatalog catalog,
    HubSurah surah,
    SurahAction action, {
    HubReciter? reciter,
    List<int>? queue,
  }) async {
    final navigator = Navigator.of(context);
    switch (action) {
      case SurahAction.play:
        await play(
          context,
          catalog,
          surah.number,
          reciter: reciter,
          queue: queue,
        );
      case SurahAction.read:
        openReader(context, page: surah.startPage, surah: surah.number);
      case SurahAction.tafsir:
        navigator.pushNamed(
          Routes.quranHubTafsir,
          arguments: SurahStudyArgs(surah.number),
        );
      case SurahAction.reciters:
        await showSurahRecitationsSheet(context, surah, catalog);
      case SurahAction.favorite:
        final saved = await context.read<QuranListenCubit>().toggleFavorite(
          surah.number,
        );
        if (!saved && context.mounted) {
          showErrorSnackbar(context, 'تعذر حفظ المفضلة');
        }
    }
  }
}
