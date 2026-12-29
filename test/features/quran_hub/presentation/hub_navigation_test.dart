import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/catalog/quran_hub_cubits.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/listen/quran_listen_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/helpers/hub_navigation.dart';

import '../quran_hub_fakes.dart';

void main() {
  testWidgets(
    'playing from the hub plays the whole surah for a listener left on '
    'ayah by ayah',
    (tester) async {
      final audio = FakeListenPlayerRepo();
      final preferences = FakeHubPreferencesRepo(
        listen: const ListenPreferences(mode: ListenMode.ayahByAyah),
      );
      final listen = listenCubit(player: audio, preferences: preferences);
      addTearDown(() async {
        await listen.close();
        await audio.dispose();
      });
      const catalog = QuranCatalog(surahs: [], reciters: [alafasy]);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: listen,
            child: Builder(
              builder:
                  (context) => TextButton(
                    onPressed:
                        () => HubNavigation.play(
                          context,
                          catalog,
                          2,
                          openPlayer: false,
                        ),
                    child: const Text('play'),
                  ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('play'));
      await tester.pump();

      final state = listen.state as ListenActive;
      expect(state.followsAyahs, isFalse);
      expect(state.tracks.single.url, 'https://audio.test/1/2.mp3');
      expect(preferences.listen.mode, ListenMode.surah);
    },
  );
}
