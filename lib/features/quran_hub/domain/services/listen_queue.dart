import 'dart:math';

import '../entities/hub_listening.dart';

/// The surahs queued to play and the one playing: which comes next or
/// before, honouring shuffle and repeat. Pure, so the player's choices can
/// be tested without a player.
class ListenQueue {
  /// In play order; already shuffled when [shuffled].
  final List<int> surahs;
  final int position;
  final bool shuffled;

  const ListenQueue._(this.surahs, this.position, this.shuffled);

  /// [surahs] from [start] (a surah number in it, else the first). With
  /// [shuffle], the rest are put in random order after [start].
  factory ListenQueue.of(
    List<int> surahs, {
    required int start,
    bool shuffle = false,
    Random? random,
  }) {
    final unique =
        <int>{
          for (final surah in surahs)
            if (surah >= 1 && surah <= 114) surah,
        }.toList();
    if (unique.isEmpty) unique.add(start.clamp(1, 114));
    final first = unique.contains(start) ? start : unique.first;
    if (!shuffle) {
      return ListenQueue._(
        List.unmodifiable(unique),
        unique.indexOf(first),
        false,
      );
    }
    final rest = [...unique]..remove(first);
    rest.shuffle(random ?? Random());
    return ListenQueue._(List.unmodifiable([first, ...rest]), 0, true);
  }

  int get current => surahs[position];

  bool get isLast => position == surahs.length - 1;

  bool get isFirst => position == 0;

  /// The surah to play after [current] ends by itself, or null to stop.
  ListenQueue? afterCompletion(ListenRepeat repeat) => switch (repeat) {
    ListenRepeat.one => this,
    ListenRepeat.all => _at(isLast ? 0 : position + 1),
    ListenRepeat.off => isLast ? null : _at(position + 1),
  };

  /// The surah the listener skipped to; wraps around with [ListenRepeat.all].
  ListenQueue? next(ListenRepeat repeat) {
    if (!isLast) return _at(position + 1);
    return repeat == ListenRepeat.all ? _at(0) : null;
  }

  /// The surah before, wrapping around with [ListenRepeat.all].
  ListenQueue? previous(ListenRepeat repeat) {
    if (!isFirst) return _at(position - 1);
    return repeat == ListenRepeat.all ? _at(surahs.length - 1) : null;
  }

  /// The same surahs, now in or out of shuffled order, still on [current].
  ListenQueue reshuffled(bool shuffle, List<int> ordered, {Random? random}) =>
      ListenQueue.of(
        ordered,
        start: current,
        shuffle: shuffle,
        random: random,
      );

  /// Jumps to [surah] when queued.
  ListenQueue? jumpTo(int surah) {
    final index = surahs.indexOf(surah);
    return index < 0 ? null : _at(index);
  }

  ListenQueue _at(int index) => ListenQueue._(surahs, index, shuffled);

  @override
  bool operator ==(Object other) =>
      other is ListenQueue &&
      other.position == position &&
      other.shuffled == shuffled &&
      other.surahs.length == surahs.length &&
      _same(other.surahs, surahs);

  @override
  int get hashCode => Object.hash(position, shuffled, Object.hashAll(surahs));

  static bool _same(List<int> a, List<int> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
