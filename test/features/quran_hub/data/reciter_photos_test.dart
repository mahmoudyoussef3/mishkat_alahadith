import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/reciter_photos_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_catalog.dart';

const _catalogNames = [
  'Mishary Rashid Alafasy',
  'Abdul Rahman Al-Sudais',
  'Abdul Basit Abdul Samad',
  'Abdul Basit Abdul Samad (Mujawwad)',
  'Maher Al Muaiqly',
  'Saad Al-Ghamdi',
  'Hani Ar-Rifai',
  'Abu Bakr Al Shatri',
  'Yasser Al-Dosari',
  'Saud Al-Shuraim',
  'Abdullah Al-Juhany',
  'Bandar Baleela',
  'Abdullah Al-Buajan',
];

HubReciter _reciter(int id, String name) => HubReciter(
  id: id,
  name: name,
  nameArabic: '',
  style: ReciterStyle.murattal,
);

void main() {
  final repo = ReciterPhotosRepoImpl();

  test('covers the current catalogue entries with sourced portraits', () {
    final reciters = [
      for (final (index, name) in _catalogNames.indexed)
        _reciter(index + 100, name),
    ];

    final portraits = repo.getPortraits(reciters.reversed.toList());

    expect(
      portraits.keys,
      unorderedEquals([
        for (final reciter in reciters)
          if (reciter.name != 'Hani Ar-Rifai') reciter.id,
      ]),
    );
    for (final portrait in portraits.values) {
      final image = Uri.parse(portrait.imageUrl);
      expect(image.scheme, 'https');
      expect(image.host, 'upload.wikimedia.org');
      expect(image.hasQuery, isFalse);
      expect(Uri.parse(portrait.sourceUrl).scheme, 'https');
      expect(portrait.artist, isNotEmpty);
      expect(portrait.license, isNotEmpty);
    }
  });

  test('shares one portrait and cache URL across Abdul Basit recordings', () {
    final portraits = repo.getPortraits([
      _reciter(1, '  ABDUL BASIT ABDUL SAMAD  '),
      _reciter(2, 'Abdul Basit Abdul Samad (Mujawwad)'),
    ]);

    expect(portraits[1], isNotNull);
    expect(portraits[2], same(portraits[1]));
  });

  test('leaves unknown readers without a portrait even with a known ID', () {
    expect(repo.getPortraits([_reciter(1, 'Unknown reader')]), isEmpty);
  });
}
