import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// The app's disk cache for remote pictures: a picture is downloaded once
/// and then served from the device, offline included, until it has not been
/// shown for [stalePeriod].
abstract final class AppImageCache {
  static const String _key = 'mishkat_remote_images';
  static const Duration stalePeriod = Duration(days: 90);

  static final CacheManager instance = CacheManager(
    Config(_key, stalePeriod: stalePeriod, maxNrOfCacheObjects: 200),
  );
}
