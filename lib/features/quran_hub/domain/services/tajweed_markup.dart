/// A run of Arabic text and the tajweed rule it carries, if any.
class TajweedRun {
  final String text;

  /// The API's rule class, e.g. `ham_wasl`, `madda_normal`; null for plain
  /// text.
  final String? rule;

  const TajweedRun(this.text, [this.rule]);

  @override
  bool operator ==(Object other) =>
      other is TajweedRun && other.text == text && other.rule == rule;

  @override
  int get hashCode => Object.hash(text, rule);

  @override
  String toString() => 'TajweedRun($text, $rule)';
}

/// Reads UmmahAPI's tajweed markup: `<tajweed class=ham_wasl>ٱ</tajweed>`
/// in verse text and `<rule class=…>…</rule>` in mushaf pages, with or
/// without quotes around the class.
abstract final class TajweedMarkup {
  static final RegExp _tag = RegExp(
    r'''<(tajweed|rule)\s+class=["']?([A-Za-z_]+)["']?\s*>(.*?)</\1>''',
    dotAll: true,
  );

  static final RegExp _anyTag = RegExp(r'<[^>]+>');

  /// [markup] as plain and ruled runs, in order. Text outside any tag is a
  /// plain run; stray tags are dropped.
  static List<TajweedRun> parse(String markup) {
    final runs = <TajweedRun>[];
    var cursor = 0;
    for (final match in _tag.allMatches(markup)) {
      if (match.start > cursor) {
        _addPlain(runs, markup.substring(cursor, match.start));
      }
      final text = strip(match.group(3) ?? '');
      if (text.isNotEmpty) runs.add(TajweedRun(text, match.group(2)));
      cursor = match.end;
    }
    if (cursor < markup.length) _addPlain(runs, markup.substring(cursor));
    return runs;
  }

  /// [markup] without any tags.
  static String strip(String markup) => markup.replaceAll(_anyTag, '');

  /// Whether [text] carries tajweed markup.
  static bool hasMarkup(String text) => _tag.hasMatch(text);

  static void _addPlain(List<TajweedRun> runs, String raw) {
    final text = strip(raw);
    if (text.isEmpty) return;
    if (runs.isNotEmpty && runs.last.rule == null) {
      runs[runs.length - 1] = TajweedRun(runs.last.text + text);
    } else {
      runs.add(TajweedRun(text));
    }
  }

  /// The family a rule class belongs to, for colouring and the legend.
  static TajweedFamily familyOf(String? rule) {
    if (rule == null) return TajweedFamily.none;
    final r = rule.toLowerCase();
    if (r == 'end') return TajweedFamily.ayahEnd;
    if (r.startsWith('ham_wasl') ||
        r.startsWith('laam_shams') ||
        r == 'slnt' ||
        r.startsWith('silent')) {
      return TajweedFamily.silent;
    }
    if (r.startsWith('madd')) return TajweedFamily.madd;
    if (r.startsWith('ghunn')) return TajweedFamily.ghunnah;
    if (r.startsWith('ikh')) return TajweedFamily.ikhfa;
    if (r.startsWith('idgh')) return TajweedFamily.idgham;
    if (r.startsWith('iqlab')) return TajweedFamily.iqlab;
    if (r.startsWith('qalq') || r.startsWith('qalaq')) {
      return TajweedFamily.qalqalah;
    }
    return TajweedFamily.other;
  }

  /// [markup]'s runs without the ayah-number marker the API appends to
  /// each verse in the tajweed script; the reader draws its own.
  static List<TajweedRun> parseVerse(String markup) => [
    for (final run in parse(markup))
      if (familyOf(run.rule) != TajweedFamily.ayahEnd) run,
  ];
}

/// The rule families the reader colours, with their Arabic names.
enum TajweedFamily {
  none(''),

  /// The ayah-number marker at the end of a verse; not a rule.
  ayahEnd(''),
  silent('حروف لا تُنطق'),
  madd('المدود'),
  ghunnah('الغنة'),
  ikhfa('الإخفاء'),
  idgham('الإدغام'),
  iqlab('الإقلاب'),
  qalqalah('القلقلة'),
  other('أحكام أخرى');

  const TajweedFamily(this.label);

  final String label;
}
