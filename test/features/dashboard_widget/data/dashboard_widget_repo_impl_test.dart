import 'dart:convert';

import 'package:audio_service/audio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/audio/app_audio_player.dart';
import 'package:mishkat_almasabih/core/audio/audio_lengths_datasource.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/dashboard_widget/data/datasources/dashboard_widget_datasource.dart';
import 'package:mishkat_almasabih/features/dashboard_widget/data/datasources/quran_now_playing_datasource.dart';
import 'package:mishkat_almasabih/features/dashboard_widget/data/repos/dashboard_widget_repo_impl.dart';
import 'package:mishkat_almasabih/features/dashboard_widget/domain/entities/quran_now_playing.dart';
import 'package:mishkat_almasabih/features/quran/data/datasources/quran_recitation_player_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/quran_listen_player_datasource.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_goals.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_insights.dart';

/// Records what would be written for the widget.
class RecordingWidgetDataSource implements DashboardWidgetDataSource {
  final List<String> wird = [];
  final List<String?> nowPlaying = [];
  bool fail = false;

  @override
  Future<void> saveWird(String json) async {
    if (fail) throw StateError('no widget');
    wird.add(json);
  }

  @override
  Future<void> saveNowPlaying(String? json) async {
    if (fail) throw StateError('no widget');
    nowPlaying.add(json);
  }
}

void main() {
  const pid = 4242;

  late AppAudioPlayer player;
  late RecordingWidgetDataSource widget;
  late DashboardWidgetRepoImpl repo;

  setUp(() {
    player = AppAudioPlayer(AudioLengthsDataSource(Dio()));
    widget = RecordingWidgetDataSource();
    repo = DashboardWidgetRepoImpl(
      widget,
      QuranNowPlayingDataSource(player),
      processId: () => pid,
    );
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  WirdInsights insights({required int listenedSeconds, required int streak}) {
    const goals = WirdGoals(listeningMinutes: 15, readingPages: 2);
    return WirdInsights(
      goals: goals,
      today: WirdDayProgress(
        date: DateTime(2026, 12, 1),
        listenedSeconds: listenedSeconds,
        pagesRead: 1,
        goals: goals,
      ),
      week: const [],
      currentStreak: streak,
      bestStreak: 5,
      totalDaysKept: 9,
    );
  }

  group('the wird', () {
    test('is written for the day it is, in whole minutes', () async {
      final result = await repo.showWird(
        insights(listenedSeconds: 7 * 60 + 59, streak: 3),
      );

      expect(result, isA<ApiSuccess<void>>());
      expect(jsonDecode(widget.wird.single), {
        'day': 20788,
        'listenedMinutes': 7,
        'pagesRead': 1,
        'goalMinutes': 15,
        'goalPages': 2,
        'streak': 3,
        'streakLabel': '٣ أيام',
      });
    });

    test('a widget that cannot be written to is a failure', () async {
      widget.fail = true;

      final result = await repo.showWird(
        insights(listenedSeconds: 0, streak: 0),
      );

      expect(result, isA<ApiFailure<void>>());
    });
  });

  group('the recitation playing', () {
    const kahf = QuranNowPlaying(
      source: QuranPlayerSource.mushaf,
      title: 'سورة الكهف',
      subtitle: 'مشاري العفاسي',
      playing: false,
    );

    test('is written with the process it plays in', () async {
      await repo.showNowPlaying(kahf);

      expect(jsonDecode(widget.nowPlaying.single!), {
        'pid': pid,
        'source': 'mushaf',
        'title': 'سورة الكهف',
        'subtitle': 'مشاري العفاسي',
        'playing': false,
      });
    });

    test('nothing playing clears it', () async {
      await repo.showNowPlaying(null);

      expect(widget.nowPlaying, [null]);
    });

    test("from the hub's player is the hub's", () async {
      final hub = QuranListenPlayerDataSource(player);
      final shown = <QuranNowPlaying?>[];
      final subscription = repo.watchQuranNowPlaying().listen(shown.add);
      addTearDown(subscription.cancel);

      await hub.standBy();
      player.mediaSession.showItem(
        const MediaItem(id: 'u', title: 'سورة الملك', artist: 'الحصري'),
      );
      player.mediaSession.showPlayer(
        PlaybackState(
          processingState: AudioProcessingState.ready,
          playing: true,
        ),
      );
      await settle();

      expect(
        shown.last,
        const QuranNowPlaying(
          source: QuranPlayerSource.hub,
          title: 'سورة الملك',
          subtitle: 'الحصري',
          playing: true,
        ),
      );
    });

    test("from the mushaf's recitation is the mushaf's", () async {
      final mushaf = QuranRecitationPlayerDataSource(player);
      final shown = <QuranNowPlaying?>[];
      final subscription = repo.watchQuranNowPlaying().listen(shown.add);
      addTearDown(subscription.cancel);

      await mushaf.standBy();
      player.mediaSession.showItem(
        const MediaItem(id: 'u', title: 'سورة يس', artist: 'المنشاوي'),
      );
      player.mediaSession.showPlayer(
        PlaybackState(processingState: AudioProcessingState.ready),
      );
      await settle();

      expect(shown.last?.source, QuranPlayerSource.mushaf);
      expect(shown.last?.playing, isFalse);
    });

    test('the azkar are not the Quran', () async {
      final shown = <QuranNowPlaying?>[];
      final subscription = repo.watchQuranNowPlaying().listen(shown.add);
      addTearDown(subscription.cancel);

      await player.standBy(Object());
      player.mediaSession.showItem(
        const MediaItem(id: 'u', title: 'أذكار الصباح'),
      );
      player.mediaSession.showPlayer(
        PlaybackState(
          processingState: AudioProcessingState.ready,
          playing: true,
        ),
      );
      await settle();

      expect(shown, everyElement(isNull));
    });
  });
}
