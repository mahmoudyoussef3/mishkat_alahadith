import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/downloads/surah_downloads_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/widgets/surah_download_button.dart';

import '../quran_hub_fakes.dart';

Widget _host(SurahDownloadsCubit cubit) => ScreenUtilInit(
  designSize: const Size(375, 812),
  builder:
      (_, _) => MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: const Center(
                child: SurahDownloadButton(surah: 18, reciter: alafasy),
              ),
            ),
          ),
        ),
      ),
);

void main() {
  late FakeSurahDownloadsRepo downloads;
  late SurahDownloadsCubit cubit;

  setUp(() {
    downloads = FakeSurahDownloadsRepo();
    cubit = downloadsCubit(downloads: downloads);
  });

  tearDown(() => cubit.close());

  testWidgets('downloads the surah, showing it under way, then saved', (
    tester,
  ) async {
    downloads.gate = Completer<void>();
    await tester.pumpWidget(_host(cubit));

    await tester.tap(find.byTooltip('تنزيل للاستماع دون اتصال'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    downloads.gate!.complete();
    await tester.pumpAndSettle();

    expect(find.byTooltip('محفوظة على جهازك'), findsOneWidget);
    expect(find.textContaining('للاستماع دون اتصال'), findsOneWidget);
  });

  testWidgets('a tap while downloading cancels it', (tester) async {
    downloads.gate = Completer<void>();
    await tester.pumpWidget(_host(cubit));

    await tester.tap(find.byTooltip('تنزيل للاستماع دون اتصال'));
    await tester.pump();
    await tester.tap(find.byType(IconButton));
    await tester.pump();
    downloads.gate!.complete();
    await tester.pumpAndSettle();

    expect(downloads.cancelled, [(surah: 18, reciterId: 1)]);
    expect(find.byTooltip('تنزيل للاستماع دون اتصال'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('says why a download failed', (tester) async {
    downloads.failure = const NetworkFailure();
    await tester.pumpWidget(_host(cubit));

    await tester.tap(find.byTooltip('تنزيل للاستماع دون اتصال'));
    await tester.pumpAndSettle();

    expect(find.text(FailureMessages.noConnection), findsOneWidget);
    expect(find.byTooltip('تنزيل للاستماع دون اتصال'), findsOneWidget);
  });

  testWidgets('removes a saved surah once confirmed', (tester) async {
    downloads.saved[(surah: 18, reciterId: 1)] = downloadedSurah(18);
    await cubit.load();
    await tester.pumpWidget(_host(cubit));

    await tester.tap(find.byTooltip('محفوظة على جهازك'));
    await tester.pumpAndSettle();
    expect(find.textContaining('٣.٠ ميجابايت'), findsOneWidget);
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();

    expect(downloads.saved, isEmpty);
    expect(find.byTooltip('تنزيل للاستماع دون اتصال'), findsOneWidget);
  });

  testWidgets('keeps a saved surah when removing is called off', (
    tester,
  ) async {
    downloads.saved[(surah: 18, reciterId: 1)] = downloadedSurah(18);
    await cubit.load();
    await tester.pumpWidget(_host(cubit));

    await tester.tap(find.byTooltip('محفوظة على جهازك'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(downloads.saved, hasLength(1));
    expect(find.byTooltip('محفوظة على جهازك'), findsOneWidget);
  });
}
