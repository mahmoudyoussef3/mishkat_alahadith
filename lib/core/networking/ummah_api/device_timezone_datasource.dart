import 'dart:developer';

import 'package:flutter_timezone/flutter_timezone.dart';

/// The device's IANA time zone ("Africa/Cairo"), which UmmahAPI uses to
/// decide what "today" is.
///
/// Null when the platform cannot tell or answers with something that is not
/// a zone name; the request is then sent without one and the service falls
/// back to UTC.
class DeviceTimezoneDataSource {
  final Future<String> Function() _readZone;

  DeviceTimezoneDataSource({Future<String> Function()? readZone})
    : _readZone = readZone ?? FlutterTimezone.getLocalTimezone;

  Future<String?> currentTimezone() async {
    try {
      final zone = (await _readZone()).trim();
      if (isIanaZone(zone)) return zone;
      log('Device time zone is not an IANA name; sending none');
      return null;
    } catch (error, stackTrace) {
      log('Device time zone unavailable', error: error, stackTrace: stackTrace);
      return null;
    }
  }

  /// Whether [zone] has the shape of an IANA zone name: "UTC",
  /// "Asia/Karachi", "America/Argentina/Buenos_Aires", "Etc/GMT+3".
  static bool isIanaZone(String zone) =>
      zone.isNotEmpty && zone.length <= 64 && _ianaZone.hasMatch(zone);

  static final RegExp _ianaZone = RegExp(
    r'^[A-Za-z][A-Za-z0-9_+\-]*(?:/[A-Za-z0-9_+\-]+){0,3}$',
  );
}
