import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_catalog.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/reciter_portrait.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/reciter_photos_use_case.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/reciter_photos/reciter_photos_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/widgets/hub_visuals.dart';

import '../quran_hub_fakes.dart';

class _Photos implements GetReciterPhotosUseCase {
  _Photos(this.portraits);

  final Map<int, ReciterPortrait> portraits;

  @override
  Future<ApiResult<Map<int, ReciterPortrait>>> call() async =>
      ApiResult.success(portraits);
}

ReciterPortrait _portrait(String name) => ReciterPortrait(
  imageUrl: 'https://photos.test/$name.jpg',
  sourceUrl: 'https://photos.test/$name',
  artist: name,
  license: 'CC BY-SA 4.0',
);

/// Shows [ReciterAvatar] for whichever reciter [reciter] holds, as the
/// "your reciter" card does when the listener picks another.
Widget _host(ReciterPhotosCubit photos, ValueNotifier<HubReciter> reciter) =>
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder:
          (_, _) => MaterialApp(
            home: BlocProvider.value(
              value: photos,
              child: Scaffold(
                body: ValueListenableBuilder<HubReciter>(
                  valueListenable: reciter,
                  builder:
                      (_, value, _) => ReciterAvatar(reciter: value, size: 64),
                ),
              ),
            ),
          ),
    );

Iterable<String> _shownUrls(WidgetTester tester) => tester
    .widgetList<CachedNetworkImage>(find.byType(CachedNetworkImage))
    .map((image) => image.imageUrl);

void main() {
  testWidgets(
    'shows the new reciter\'s portrait once another reciter is chosen',
    (tester) async {
      // Sudais has a portrait; Alafasy has none, so starts as a letter disc.
      final photos = ReciterPhotosCubit(
        _Photos({sudais.id: _portrait('sudais')}),
      );
      addTearDown(photos.close);
      await photos.load();
      final reciter = ValueNotifier<HubReciter>(alafasy);
      addTearDown(reciter.dispose);

      await tester.pumpWidget(_host(photos, reciter));
      expect(_shownUrls(tester), isEmpty);

      reciter.value = sudais;
      await tester.pump();

      expect(_shownUrls(tester), ['https://photos.test/sudais.jpg']);
    },
  );

  testWidgets('drops the last reciter\'s portrait for one without a photo', (
    tester,
  ) async {
    final photos = ReciterPhotosCubit(
      _Photos({sudais.id: _portrait('sudais')}),
    );
    addTearDown(photos.close);
    await photos.load();
    final reciter = ValueNotifier<HubReciter>(sudais);
    addTearDown(reciter.dispose);

    await tester.pumpWidget(_host(photos, reciter));
    expect(_shownUrls(tester), ['https://photos.test/sudais.jpg']);

    reciter.value = alafasy;
    await tester.pump();

    expect(_shownUrls(tester), isEmpty);
  });
}
