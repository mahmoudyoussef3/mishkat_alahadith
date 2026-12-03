import '../entities/hub_catalog.dart';
import '../entities/reciter_portrait.dart';

abstract class ReciterPhotosRepo {
  /// Available portraits keyed by the IDs in [reciters].
  Map<int, ReciterPortrait> getPortraits(List<HubReciter> reciters);
}
