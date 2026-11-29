import '../../domain/entities/islamic_name.dart';
import '../../domain/entities/names_page.dart';
import '../models/islamic_name_model.dart';
import '../models/names_page_model.dart';

extension IslamicNameModelMapper on IslamicNameModel {
  IslamicName toEntity() => IslamicName(
    id: id,
    name: name,
    arabic: arabic,
    gender: switch (gender.toLowerCase()) {
      'female' => NameGender.female,
      'unisex' => NameGender.unisex,
      _ => NameGender.male,
    },
    meaning: meaning,
    origin: origin,
    root: root,
    note: note,
    variants: [for (final variant in variants) variant.toEntity()],
    variantOf: variantOf?.toEntity(),
  );
}

extension NameRefModelMapper on NameRefModel {
  NameRef toEntity() => NameRef(id: id, name: name);
}

extension NamesPageModelMapper on NamesPageModel {
  NamesPage toEntity() => NamesPage(
    total: total,
    page: page,
    limit: limit,
    totalPages: totalPages,
    names: [for (final name in names) name.toEntity()],
  );
}

extension NamesSearchModelMapper on NamesSearchModel {
  NamesSearchResult toEntity() => NamesSearchResult(
    // Never fewer than shown, should the count be missing.
    totalMatches: resultsCount < names.length ? names.length : resultsCount,
    names: [for (final name in names) name.toEntity()],
  );
}
