import 'package:mishkat_almasabih/core/audio/app_audio_player.dart';
import 'package:mishkat_almasabih/core/audio/quran_recitation_owner.dart';

/// What the app's one player reports while it recites the Quran.
class QuranListeningActivityDataSource {
  final AppAudioPlayer _player;

  QuranListeningActivityDataSource(this._player);

  Stream<bool> get isListening =>
      _player.playingFor((owner) => owner is QuranRecitationOwner);
}
