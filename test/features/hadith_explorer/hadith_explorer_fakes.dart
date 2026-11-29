import 'dart:async';

import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/data/datasources/hadith_explorer_remote_datasource.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_collection.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_collections_overview.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_page.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_search_result.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/repos/hadith_explorer_repo.dart';

T dataOf<T>(ApiResult<T> result) => switch (result) {
  ApiSuccess(:final data) => data,
  ApiFailure(:final failure) => throw StateError('Expected data: $failure'),
};

Failure failureOf<T>(ApiResult<T> result) => switch (result) {
  ApiFailure(:final failure) => failure,
  ApiSuccess(:final data) => throw StateError('Expected a failure: $data'),
};

// ── Trimmed copies of the real UmmahAPI answers (`data` of the envelope) ──

Map<String, dynamic> collectionsJson() => {
  'collections': [
    {
      'key': 'bukhari',
      'name': 'Sahih al-Bukhari',
      'arabic_name': 'صحيح البخاري',
      'author': 'Imam Bukhari',
      'reliability': 'Sahih',
      'total_hadiths': 7580,
    },
    {
      'key': 'nawawi',
      'name': "Nawawi's 40 Hadith",
      'arabic_name': 'الأربعون النووية',
      'author': 'Imam an-Nawawi',
      'reliability': 'Various',
      'total_hadiths': 42,
    },
  ],
  'total_hadiths': 36108,
  'fetched_at': '2026-05-20T16:14:55.268Z',
  'source': 'fawazahmed0/hadith-api (via jsDelivr CDN)',
};

Map<String, dynamic> randomJson() => {
  'id': 'bukhari-4310',
  'collection': 'bukhari',
  'collection_name': 'Sahih al-Bukhari',
  'hadithnumber': 4310,
  'arabic': 'وَقَالَ النَّضْرُ أَخْبَرَنَا شُعْبَةُ',
  'english': '(In another narration) Ibn `Umar said',
  'grade': 'Sahih',
};

Map<String, dynamic> oneJson() => {
  'id': 'bukhari-1',
  'collection': 'bukhari',
  'collection_name': 'Sahih al-Bukhari',
  'hadithnumber': 1,
  'arabic': 'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ',
  'english': 'The reward of deeds depends upon the intentions',
  'grade': 'Sahih',
};

/// `GET /api/hadith/tirmidhi/2787.2`: a decimal number, no Arabic text.
Map<String, dynamic> decimalJson() => {
  'id': 'tirmidhi-2787.2',
  'collection': 'tirmidhi',
  'collection_name': 'Jami at-Tirmidhi',
  'hadithnumber': 2787.2,
  'arabic': null,
  'english': 'Another chain of narration similar in meaning',
  'grade': null,
};

Map<String, dynamic> browseJson({int page = 1, int totalPages = 21}) => {
  'collection': 'nawawi',
  'collection_name': "Nawawi's 40 Hadith",
  'page': page,
  'limit': 2,
  'total': 42,
  'total_pages': totalPages,
  'hadiths': [
    {
      'id': 'nawawi-${page * 2 - 1}',
      'collection': 'nawawi',
      'collection_name': "Nawawi's 40 Hadith",
      'hadithnumber': page * 2 - 1,
      'arabic': 'إنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ',
      'english': 'Actions are (judged) by motives (niyyah)',
      'grade': null,
    },
    {
      'id': 'nawawi-${page * 2}',
      'collection': 'nawawi',
      'collection_name': "Nawawi's 40 Hadith",
      'hadithnumber': page * 2,
      'arabic': 'بَيْنَمَا نَحْنُ جُلُوسٌ عِنْدَ رَسُولِ اللَّهِ',
      'english': 'While we were one day sitting with the Messenger',
      'grade': null,
    },
  ],
};

Map<String, dynamic> searchJson() => {
  'query': 'intention',
  'collection': null,
  'limit': 2,
  'total_found': 2,
  'hadiths': [
    oneJson(),
    {
      'id': 'bukhari-26',
      'collection': 'bukhari',
      'collection_name': 'Sahih al-Bukhari',
      'hadithnumber': 26,
      'arabic': 'سُئِلَ أَىُّ الْعَمَلِ أَفْضَلُ',
      'english': 'Allah\'s Messenger (ﷺ) was asked, "What is the best deed?"',
      'grade': 'Sahih',
    },
  ],
};

// ── Entities ──

const bukhari = HadithCollection(
  key: 'bukhari',
  name: 'Sahih al-Bukhari',
  arabicName: 'صحيح البخاري',
  author: 'Imam Bukhari',
  reliability: 'Sahih',
  totalHadiths: 7580,
);

const overview = HadithCollectionsOverview(
  collections: [bukhari],
  totalHadiths: 36108,
  source: 'fawazahmed0/hadith-api',
);

UmmahHadith hadith(String collection, String number, {String? grade}) =>
    UmmahHadith(
      id: '$collection-$number',
      collection: collection,
      collectionName: collection,
      number: number,
      arabic: 'نص $number',
      english: 'Text $number',
      grade: grade,
    );

HadithPage pageOf(int page, {int totalPages = 3, int size = 2}) => HadithPage(
  collection: 'nawawi',
  collectionName: "Nawawi's 40 Hadith",
  page: page,
  limit: size,
  total: totalPages * size,
  totalPages: totalPages,
  hadiths: [
    for (var i = 1; i <= size; i++)
      hadith('nawawi', '${(page - 1) * size + i}'),
  ],
);

// ── Doubles ──

/// [HadithExplorerRemoteDataSource] answering from its `…Answer` fields
/// (an [Exception] there is thrown) and recording what it was asked.
class FakeHadithRemote implements HadithExplorerRemoteDataSource {
  Object collectionsAnswer = collectionsJson();
  Object randomAnswer = randomJson();
  Object searchAnswer = searchJson();
  Object pageAnswer = browseJson();
  Object oneAnswer = oneJson();

  final List<String> calls = [];

  Future<Map<String, dynamic>> _answer(String call, Object answer) async {
    calls.add(call);
    if (answer is Exception) throw answer;
    return answer as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> getCollections() =>
      _answer('collections', collectionsAnswer);

  @override
  Future<Map<String, dynamic>> getRandom({String? collection}) =>
      _answer('random:$collection', randomAnswer);

  @override
  Future<Map<String, dynamic>> search({
    required String query,
    String? collection,
    int limit = 25,
  }) => _answer('search:$query:$collection:$limit', searchAnswer);

  @override
  Future<Map<String, dynamic>> getCollectionPage({
    required String collection,
    required int page,
    required int limit,
  }) => _answer('page:$collection:$page:$limit', pageAnswer);

  @override
  Future<Map<String, dynamic>> getHadith({
    required String collection,
    required String number,
  }) => _answer('hadith:$collection:$number', oneAnswer);
}

/// [HadithExplorerRepo] answering from settable results, recording calls.
class FakeHadithRepo implements HadithExplorerRepo {
  ApiResult<HadithCollectionsOverview> collections = const ApiResult.success(
    overview,
  );
  ApiResult<UmmahHadith> Function(String? collection) random =
      (collection) => ApiResult.success(hadith(collection ?? 'bukhari', '1'));
  ApiResult<HadithSearchResult> Function(String query, String? collection)
  search =
      (query, collection) => ApiResult.success(
        HadithSearchResult(
          query: query,
          collection: collection,
          totalFound: 1,
          hadiths: [hadith(collection ?? 'bukhari', '1')],
        ),
      );
  ApiResult<HadithPage> Function(int page) page =
      (page) => ApiResult.success(pageOf(page));
  ApiResult<UmmahHadith?> Function(String collection, String number) one =
      (collection, number) => ApiResult.success(hadith(collection, number));

  /// Completes the next calls only when completed by the test, when set.
  Completer<void>? gate;

  final List<String> calls = [];

  Future<void> _wait() async {
    final gate = this.gate;
    if (gate != null) await gate.future;
  }

  @override
  Future<ApiResult<HadithCollectionsOverview>> getCollections() async {
    calls.add('collections');
    await _wait();
    return collections;
  }

  @override
  Future<ApiResult<UmmahHadith>> getRandomHadith({String? collection}) async {
    calls.add('random:$collection');
    await _wait();
    return random(collection);
  }

  @override
  Future<ApiResult<HadithSearchResult>> searchHadiths({
    required String query,
    String? collection,
    required int limit,
  }) async {
    calls.add('search:$query:$collection:$limit');
    await _wait();
    return search(query, collection);
  }

  @override
  Future<ApiResult<HadithPage>> getCollectionPage({
    required String collection,
    required int page,
    required int limit,
  }) async {
    calls.add('page:$collection:$page:$limit');
    await _wait();
    return this.page(page);
  }

  @override
  Future<ApiResult<UmmahHadith?>> getHadith({
    required String collection,
    required String number,
  }) async {
    calls.add('hadith:$collection:$number');
    await _wait();
    return one(collection, number);
  }
}

/// Timers the test fires by hand, for the search's debounce.
class ManualTimers {
  final List<ManualTimer> started = [];

  Timer start(Duration duration, void Function() callback) {
    final timer = ManualTimer(duration, callback);
    started.add(timer);
    return timer;
  }

  /// Fires the timers still waiting.
  void fireAll() {
    for (final timer in [...started]) {
      timer.fire();
    }
  }

  int get active => started.where((t) => t.isActive).length;
}

class ManualTimer implements Timer {
  final Duration duration;
  final void Function() _callback;
  bool _active = true;

  ManualTimer(this.duration, this._callback);

  void fire() {
    if (!_active) return;
    _active = false;
    _callback();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => _active ? 0 : 1;
}

/// Lets queued microtasks and the futures they chain run.
Future<void> settle() => Future<void>.delayed(Duration.zero);
