import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';

/// The name the detail screen opens on, and the copy a list already holds,
/// shown while the full one loads.
class NameDetailArgs {
  final int id;
  final IslamicName? preview;

  const NameDetailArgs({required this.id, this.preview});
}
