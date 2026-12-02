import 'dart:convert';
import 'dart:io' as io;

import 'package:mishkat_almasabih/core/networking/api_error_handler.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_insights.dart';

import '../../domain/entities/quran_now_playing.dart';
import '../../domain/repos/dashboard_widget_repo.dart';
import '../datasources/dashboard_widget_datasource.dart';
import '../datasources/quran_now_playing_datasource.dart';
import '../mappers/dashboard_widget_mappers.dart';

class DashboardWidgetRepoImpl implements DashboardWidgetRepo {
  final DashboardWidgetDataSource _widget;
  final QuranNowPlayingDataSource _player;
  final int Function() _pid;

  DashboardWidgetRepoImpl(
    this._widget,
    this._player, {
    int Function()? processId,
  }) : _pid = processId ?? (() => io.pid);

  @override
  Stream<QuranNowPlaying?> watchQuranNowPlaying() => _player.nowPlaying.map(
    (report) =>
        report == null
            ? null
            : QuranNowPlaying(
              source:
                  QuranNowPlayingDataSource.isHub(report.owner)
                      ? QuranPlayerSource.hub
                      : QuranPlayerSource.mushaf,
              title: report.title,
              subtitle: report.artist,
              playing: report.playing,
            ),
  );

  @override
  Future<ApiResult<void>> showWird(WirdInsights insights) => guardApiCall(
    () => _widget.saveWird(jsonEncode(wirdWidgetJson(insights))),
  );

  @override
  Future<ApiResult<void>> showNowPlaying(QuranNowPlaying? nowPlaying) =>
      guardApiCall(
        () => _widget.saveNowPlaying(
          nowPlaying == null
              ? null
              : jsonEncode(nowPlayingWidgetJson(nowPlaying, pid: _pid())),
        ),
      );
}
