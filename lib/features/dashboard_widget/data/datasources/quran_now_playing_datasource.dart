import 'package:mishkat_almasabih/core/audio/app_audio_player.dart';
import 'package:mishkat_almasabih/core/audio/quran_recitation_owner.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/quran_listen_player_datasource.dart';

/// What the app's one player shows playing while it recites the Quran; the
/// azkar, which play on it too, are left out.
class QuranNowPlayingDataSource {
  final AppAudioPlayer _player;

  QuranNowPlayingDataSource(this._player);

  Stream<NowPlayingReport?> get nowPlaying =>
      _player.nowPlayingFor((owner) => owner is QuranRecitationOwner);

  /// Whether [owner] is the Quran hub's player, rather than the mushaf's.
  static bool isHub(Object owner) => owner is QuranListenPlayerDataSource;
}
