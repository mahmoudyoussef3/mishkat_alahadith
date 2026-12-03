import '../../domain/entities/hub_catalog.dart';
import '../../domain/entities/reciter_portrait.dart';
import '../../domain/repos/reciter_photos_repo.dart';
import '../reciter_photo_sources.dart';

class ReciterPhotosRepoImpl implements ReciterPhotosRepo {
  @override
  Map<int, ReciterPortrait> getPortraits(List<HubReciter> reciters) => {
    for (final reciter in reciters)
      if (ReciterPhotoSources.forName(reciter.name) case final portrait?)
        reciter.id: portrait,
  };
}
