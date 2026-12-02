import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/dashboard_widget/domain/entities/quran_now_playing.dart';
import 'package:mishkat_almasabih/features/dashboard_widget/domain/repos/dashboard_widget_repo.dart';
import 'package:mishkat_almasabih/features/dashboard_widget/domain/services/dashboard_widget_sync.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_day.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_insights.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/wird_progress_use_cases.dart';

import '../../quran_wird/wird_fakes.dart';

/// Records what reaches the widget.
class FakeDashboardWidgetRepo implements DashboardWidgetRepo {
  final nowPlaying = StreamController<QuranNowPlaying?>.broadcast();
  final List<WirdInsights> wirdShown = [];
  final List<QuranNowPlaying?> nowPlayingShown = [];

  @override
  Stream<QuranNowPlaying?> watchQuranNowPlaying() => nowPlaying.stream;

  @override
  Future<ApiResult<void>> showWird(WirdInsights insights) async {
    wirdShown.add(insights);
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> showNowPlaying(QuranNowPlaying? nowPlaying) async {
    nowPlayingShown.add(nowPlaying);
    return const ApiResult.success(null);
  }
}

/// Holds each read of the days, as read when asked, until [gate] opens, so
/// loads can be made to end in any order.
class GatedWirdProgressRepo extends FakeWirdProgressRepo {
  Completer<void>? gate;

  @override
  Future<ApiResult<List<WirdDay>>> getDays() async {
    final read = await super.getDays();
    await gate?.future;
    return read;
  }
}

void main() {
  final now = DateTime(2026, 12, 1, 10);
  const kahf = QuranNowPlaying(
    source: QuranPlayerSource.hub,
    title: 'سورة الكهف',
    subtitle: 'مشاري العفاسي',
    playing: true,
  );

  late FakeWirdProgressRepo wird;
  late FakeDashboardWidgetRepo widget;
  late DashboardWidgetSync sync;

  setUp(() {
    wird = FakeWirdProgressRepo();
    widget = FakeDashboardWidgetRepo();
    sync = DashboardWidgetSync(
      widget,
      GetWirdInsightsUseCase(wird, now: () => now),
      WatchWirdChangesUseCase(wird),
    );
    addTearDown(sync.stop);
  });

  /// Lets the stream events sent so far reach their listeners.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('shows the wird as it starts', () async {
    await sync.start();

    expect(widget.wirdShown, hasLength(1));
    expect(widget.wirdShown.single.today.pagesRead, 0);
  });

  test('shows the wird again after each change to it', () async {
    await sync.start();

    await wird.updateDay(now, (day) => day.addPage(12, wird.goals));
    await settle();

    expect(widget.wirdShown.last.today.pagesRead, 1);
  });

  test('a wird that cannot be read leaves the widget as it was', () async {
    wird.failWith = const CacheFailure('unreadable');

    await sync.start();

    expect(widget.wirdShown, isEmpty);
  });

  test('shows the recitation as it plays, and the wird once it stops', () async {
    await sync.start();

    widget.nowPlaying.add(kahf);
    await settle();
    widget.nowPlaying.add(null);
    await settle();

    expect(widget.nowPlayingShown, [kahf, null]);
  });

  test('starting again follows each change once', () async {
    await sync.start();
    await sync.start();

    widget.nowPlaying.add(kahf);
    await settle();

    expect(widget.nowPlayingShown, [kahf]);
  });

  test('follows nothing once stopped', () async {
    await sync.start();
    await sync.stop();

    widget.nowPlaying.add(kahf);
    await wird.updateDay(now, (day) => day.addPage(12, wird.goals));
    await settle();

    expect(widget.nowPlayingShown, isEmpty);
    expect(widget.wirdShown, hasLength(1));
  });

  test('a load that ends after a newer one is not shown', () async {
    final gated = GatedWirdProgressRepo();
    final gatedSync = DashboardWidgetSync(
      widget,
      GetWirdInsightsUseCase(gated, now: () => now),
      WatchWirdChangesUseCase(gated),
    );
    addTearDown(gatedSync.stop);
    await gatedSync.start();

    final older = gated.gate = Completer<void>();
    await gated.updateDay(now, (day) => day.addPage(12, gated.goals));
    await settle();
    final newer = gated.gate = Completer<void>();
    await gated.updateDay(now, (day) => day.addPage(13, gated.goals));
    await settle();

    newer.complete();
    await settle();
    older.complete();
    await settle();

    expect(widget.wirdShown.map((shown) => shown.today.pagesRead), [0, 2]);
  });

  test('a day with nothing done yet is shown as such', () async {
    wird.days[WirdDay.keyOf(now)] = WirdDay.empty(now);

    await sync.start();

    expect(widget.wirdShown.single.today.status, WirdDayStatus.none);
  });
}
