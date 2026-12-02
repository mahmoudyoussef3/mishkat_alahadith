import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/helpers/epoch_day.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_insights.dart';

import '../../domain/entities/quran_now_playing.dart';

/// Today's wird as `DashboardSnapshotReader.kt` reads it. The day it is for
/// lets the widget start the next one over by itself; minutes rather than
/// seconds, as that is all it shows.
Map<String, Object> wirdWidgetJson(WirdInsights insights) {
  final today = insights.today;
  return {
    'day': epochDayOf(today.date),
    'listenedMinutes': today.listenedMinutes,
    'pagesRead': today.pagesRead,
    'goalMinutes': today.goals.listeningMinutes,
    'goalPages': today.goals.readingPages,
    'streak': insights.currentStreak,
    'streakLabel': arabicCount(insights.currentStreak, ArabicNoun.day),
  };
}

/// The recitation playing as `DashboardSnapshotReader.kt` reads it. [pid]
/// is the process it plays in: the widget trusts it only while that process
/// is alive.
Map<String, Object> nowPlayingWidgetJson(
  QuranNowPlaying nowPlaying, {
  required int pid,
}) => {
  'pid': pid,
  'source': nowPlaying.source.name,
  'title': nowPlaying.title,
  if (nowPlaying.subtitle case final subtitle?) 'subtitle': subtitle,
  'playing': nowPlaying.playing,
};
