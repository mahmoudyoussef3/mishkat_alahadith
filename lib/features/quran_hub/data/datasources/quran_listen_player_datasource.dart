import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mishkat_almasabih/core/audio/app_audio_player.dart';
import 'package:mishkat_almasabih/core/audio/quran_recitation_owner.dart';
import 'package:mishkat_almasabih/core/domain/entities/media_command.dart';

/// The Quran hub's hold on the app's one player, which the mushaf's
/// recitation and the azkar also play on, so two can never play over each
/// other. Calls made after another took the player do nothing, and only
/// what the player reports while playing for the hub is heard here.
class QuranListenPlayerDataSource implements QuranRecitationOwner {
  final AppAudioPlayer _player;

  QuranListenPlayerDataSource(this._player);

  Stream<PlayerState> get playerStates => _player.playerStatesOf(this);

  Stream<int?> get currentIndexes => _player.currentIndexesOf(this);

  Stream<PlayerException> get errors => _player.errorsOf(this);

  Stream<MediaCommand> get commands => _player.commandsOf(this);

  Stream<void> get takeovers => _player.takeoversOf(this);

  /// Replaces whatever plays with [entries] from [initialIndex]. Previous and
  /// next are always offered outside the app: the hub moves between surahs
  /// itself, even when one surah is queued.
  Future<void> playQueue(
    List<MediaItem> entries, {
    required int initialIndex,
    required bool loopEach,
    required double speed,
  }) => _player.playQueue(
    this,
    entries,
    initialIndex: initialIndex,
    loopEach: loopEach,
    speed: speed,
  );

  Future<void> pause() => _player.pause(this);

  Future<void> resume() => _player.resume(this);

  Future<void> standBy() => _player.standBy(this);

  Future<void> stop() => _player.stop(this);

  Future<void> seekToIndex(int index) => _player.seekToIndex(this, index);

  ({String url, Duration position, Duration duration})? get progress =>
      _player.entryProgressOf(this);

  Future<void> seek(String url, Duration position) =>
      _player.seekInEntry(this, url, position);

  Future<void> setSpeed(double speed) => _player.setSpeed(this, speed);
}
