import 'package:flutter/foundation.dart';

/// One independently loaded part of a calendar screen — the today card,
/// the moon card, the new-moon list — so each shows its own loading,
/// failure and content.
@immutable
sealed class CalendarSection<T> {
  const CalendarSection();

  /// The content, when loaded.
  T? get dataOrNull => switch (this) {
    SectionLoaded<T>(:final data) => data,
    SectionLoading<T>() || SectionFailure<T>() => null,
  };
}

final class SectionLoading<T> extends CalendarSection<T> {
  const SectionLoading();
}

final class SectionLoaded<T> extends CalendarSection<T> {
  final T data;

  const SectionLoaded(this.data);
}

final class SectionFailure<T> extends CalendarSection<T> {
  /// In Arabic, for the reader.
  final String message;

  const SectionFailure(this.message);
}
