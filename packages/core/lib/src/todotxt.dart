/// todo.txt parsing and serialisation with the Sequencer extensions.
library;

import 'travel.dart';

/// A calendar date without a time or zone.
class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  /// Parses a strict `YYYY-MM-DD` that names a real date, or returns null.
  static LocalDate? tryParse(String s) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s);
    if (m == null) return null;
    final y = int.parse(m[1]!);
    final mo = int.parse(m[2]!);
    final d = int.parse(m[3]!);
    final check = DateTime.utc(y, mo, d);
    if (check.year != y || check.month != mo || check.day != d) return null;
    return LocalDate(y, mo, d);
  }

  DateTime get _utc => DateTime.utc(year, month, day);

  /// 1 for Monday to 7 for Sunday.
  int get weekday => _utc.weekday;

  /// Whole days from [other] to this date.
  int daysSince(LocalDate other) => _utc.difference(other._utc).inDays;

  LocalDate addDays(int n) {
    final d = _utc.add(Duration(days: n));
    return LocalDate(d.year, d.month, d.day);
  }

  @override
  int compareTo(LocalDate other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

enum TokenKind { text, project, context, tag }

/// One whitespace-separated piece of a line, kept exactly as written.
class Token {
  const Token(this.text, this.kind, {this.key, this.value});

  final String text;
  final TokenKind kind;

  /// For a tag, its key. For a project or context, the name without the sign.
  final String? key;

  /// For a tag, its value with any surrounding quotes removed.
  final String? value;

  @override
  bool operator ==(Object other) => other is Token && other.text == text;

  @override
  int get hashCode => text.hashCode;

  @override
  String toString() => text;
}

/// Something wrong with a token that the parser kept anyway.
class ParseWarning {
  const ParseWarning(this.token, this.message);

  final String token;
  final String message;

  @override
  String toString() => '$token: $message';
}

final RegExp _tagStart = RegExp(r'[A-Za-z][A-Za-z0-9_-]*:');
final RegExp _tag = RegExp(r'^([A-Za-z][A-Za-z0-9_-]*):(\S+)$');
final RegExp _priority = RegExp(r'^\(([A-Z])\)$');
final RegExp _ws = RegExp(r'\s');

/// Splits a line into raw words. A quoted tag value may contain spaces.
List<String> _split(String line) {
  final words = <String>[];
  var i = 0;
  while (i < line.length) {
    if (_ws.hasMatch(line[i])) {
      i++;
      continue;
    }
    var j = i;
    final quoteAt = _quotedValueStart(line, i);
    if (quoteAt != null) {
      final close = line.indexOf('"', quoteAt + 1);
      if (close != -1) {
        j = close + 1;
        while (j < line.length && !_ws.hasMatch(line[j])) {
          j++;
        }
        words.add(line.substring(i, j));
        i = j;
        continue;
      }
    }
    while (j < line.length && !_ws.hasMatch(line[j])) {
      j++;
    }
    words.add(line.substring(i, j));
    i = j;
  }
  return words;
}

/// Index of the opening quote when a word starting at [i] looks like `key:"`.
int? _quotedValueStart(String line, int i) {
  final m = _tagStart.matchAsPrefix(line, i);
  if (m == null) return null;
  final at = i + m[0]!.length;
  return at < line.length && line[at] == '"' ? at : null;
}

Token _classify(String w) {
  if (w.length > 1 && w.startsWith('+')) {
    return Token(w, TokenKind.project, key: w.substring(1));
  }
  if (w.length > 1 && w.startsWith('@')) {
    return Token(w, TokenKind.context, key: w.substring(1));
  }
  final m = _tag.firstMatch(w);
  if (m != null && !m[2]!.startsWith('//')) {
    var v = m[2]!;
    if (v.length >= 2 && v.startsWith('"') && v.endsWith('"')) {
      v = v.substring(1, v.length - 1);
    }
    return Token(w, TokenKind.tag, key: m[1], value: v);
  }
  final q = _quotedTag(w);
  if (q != null) return q;
  return Token(w, TokenKind.text);
}

Token? _quotedTag(String w) {
  final m = RegExp(
    r'^([A-Za-z][A-Za-z0-9_-]*):"(.*)"$',
    dotAll: true,
  ).firstMatch(w);
  if (m == null) return null;
  return Token(w, TokenKind.tag, key: m[1], value: m[2]);
}

/// Parses `90m`, `2h`, `1h30m` or `1.5h` into minutes, or null.
int? parseDuration(String s) {
  final m = RegExp(r'^(?:(\d+(?:\.\d+)?)h)?(?:(\d+)m)?$').firstMatch(s);
  if (m == null || (m[1] == null && m[2] == null)) return null;
  final hours = m[1] == null ? 0.0 : double.parse(m[1]!);
  final minutes = m[2] == null ? 0 : int.parse(m[2]!);
  final total = (hours * 60).round() + minutes;
  return total > 0 ? total : null;
}

/// Parses `HH:MM-HH:MM` into minutes of the day, or null.
(int, int)? parseWindow(String s) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})-(\d{1,2}):(\d{2})$').firstMatch(s);
  if (m == null) return null;
  final a = int.parse(m[1]!) * 60 + int.parse(m[2]!);
  final b = int.parse(m[3]!) * 60 + int.parse(m[4]!);
  final valid =
      int.parse(m[2]!) < 60 &&
      int.parse(m[4]!) < 60 &&
      a < 24 * 60 &&
      b <= 24 * 60 &&
      a < b;
  return valid ? (a, b) : null;
}

/// One line of a todo.txt file.
///
/// Parsing never fails: anything unusual becomes a [warnings] entry and the
/// token is kept so the line can be written back unchanged apart from
/// collapsing runs of spaces.
class TodoTask {
  const TodoTask._({
    required this.done,
    required this.completed,
    required this.priority,
    required this.created,
    required this.tokens,
  });

  /// Parses one line.
  factory TodoTask.parse(String line) {
    final words = _split(line.trim());
    var i = 0;
    var done = false;
    String? priority;
    LocalDate? completed;
    LocalDate? created;
    if (words.length > 1 && words[0] == 'x') {
      done = true;
      i = 1;
      final a = i < words.length ? LocalDate.tryParse(words[i]) : null;
      if (a != null) {
        completed = a;
        i++;
        final b = i < words.length ? LocalDate.tryParse(words[i]) : null;
        if (b != null) {
          created = b;
          i++;
        }
      }
    } else {
      final p = words.isNotEmpty ? _priority.firstMatch(words[0]) : null;
      if (p != null) {
        priority = p[1];
        i = 1;
      }
      final c = i < words.length ? LocalDate.tryParse(words[i]) : null;
      if (c != null) {
        created = c;
        i++;
      }
    }
    return TodoTask._(
      done: done,
      completed: completed,
      priority: priority,
      created: created,
      tokens: [for (final w in words.skip(i)) _classify(w)],
    );
  }

  /// Parses a whole file, skipping blank lines.
  static List<TodoTask> parseFile(String source) => [
    for (final line in source.split('\n'))
      if (line.trim().isNotEmpty) TodoTask.parse(line),
  ];

  final bool done;
  final LocalDate? completed;

  /// A letter from A to Z, or null.
  final String? priority;
  final LocalDate? created;
  final List<Token> tokens;

  /// The line as it should be written back.
  String toLine() {
    final head = <String>[
      if (done) 'x',
      if (done && completed != null) completed.toString(),
      if (!done && priority != null) '($priority)',
      if (created != null) created.toString(),
    ];
    return [...head, ...tokens.map((t) => t.text)].join(' ');
  }

  @override
  String toString() => toLine();

  /// The free text: everything that is not a project, context or tag.
  String get text => tokens.where((t) => t.kind == TokenKind.text).join(' ');

  List<String> get projects => [
    for (final t in tokens)
      if (t.kind == TokenKind.project) t.key!,
  ];
  List<String> get contexts => [
    for (final t in tokens)
      if (t.kind == TokenKind.context) t.key!,
  ];

  /// The value of the first tag named [key], or null.
  String? tag(String key) {
    for (final t in tokens) {
      if (t.kind == TokenKind.tag && t.key == key) return t.value;
    }
    return null;
  }

  int? get durationMinutes =>
      tag('dur') == null ? null : parseDuration(tag('dur')!);
  LocalDate? get due =>
      tag('due') == null ? null : LocalDate.tryParse(tag('due')!);
  (int, int)? get window =>
      tag('win') == null ? null : parseWindow(tag('win')!);
  String? get place => tag('loc');
  int? get mode {
    final i = travelModes.indexOf(tag('by') ?? '');
    return i < 0 ? null : i;
  }

  bool? get split => switch (tag('split')) {
    'yes' || 'true' => true,
    'no' || 'false' => false,
    _ => null,
  };
  bool get owned => tag('own') == 'seq';
  String? get id => tag('id');

  /// Everything wrong with the extension tags and duplicate keys.
  List<ParseWarning> get warnings {
    final out = <ParseWarning>[];
    final seen = <String>{};
    for (final t in tokens) {
      if (t.kind == TokenKind.text &&
          t.text.startsWith('"') &&
          !t.text.endsWith('"') &&
          t.text.length > 1) {
        out.add(ParseWarning(t.text, 'unterminated quote'));
      }
      if (t.kind != TokenKind.tag) continue;
      final key = t.key!;
      final first = seen.add(key);
      if (!first && _known.contains(key)) {
        out.add(
          ParseWarning(t.text, 'duplicate $key: tag, the first one is used'),
        );
        continue;
      }
      final v = t.value!;
      if (v.startsWith('"')) {
        out.add(ParseWarning(t.text, 'unterminated quote'));
        continue;
      }
      final bad = switch (key) {
        'dur' =>
          parseDuration(v) == null
              ? 'expected a duration such as 90m, 2h or 1h30m'
              : null,
        'due' =>
          LocalDate.tryParse(v) == null
              ? 'expected a real date as YYYY-MM-DD'
              : null,
        'win' =>
          parseWindow(v) == null
              ? 'expected HH:MM-HH:MM with the end after the start'
              : null,
        'by' =>
          travelModes.contains(v)
              ? null
              : 'expected one of ${travelModes.join(', ')}',
        'split' =>
          const {'yes', 'no', 'true', 'false'}.contains(v)
              ? null
              : 'expected yes or no',
        'own' => v == 'seq' ? null : 'expected own:seq',
        'loc' =>
          v.trim().isEmpty ? 'expected a place name or an address' : null,
        _ => null,
      };
      if (bad != null) out.add(ParseWarning(t.text, bad));
    }
    return out;
  }

  /// Sets a tag, replacing the first one with the same key in place or
  /// appending when there is none. A value with spaces is quoted.
  TodoTask withTag(String key, String value) {
    final text = '$key:${_quote(value)}';
    final token = _classify(text);
    final i = tokens.indexWhere((t) => t.kind == TokenKind.tag && t.key == key);
    final next = List.of(tokens);
    if (i >= 0) {
      next[i] = token;
    } else {
      next.add(token);
    }
    return _copy(tokens: next);
  }

  /// Removes every tag named [key].
  TodoTask withoutTag(String key) => _copy(
    tokens: [
      for (final t in tokens)
        if (!(t.kind == TokenKind.tag && t.key == key)) t,
    ],
  );

  /// Sets the priority letter, or clears it with null. A value that is not a
  /// single capital letter is ignored.
  TodoTask withPriority(String? letter) {
    if (letter == null) return _copy(clearPriority: true);
    return RegExp(r'^[A-Z]$').hasMatch(letter) ? _copy(priority: letter) : this;
  }

  /// Marks the task done. Like the todo.txt spec, the priority moves into a
  /// `pri:` tag so it is not lost.
  TodoTask complete(LocalDate on) {
    final base = priority == null ? this : withTag('pri', priority!);
    return base._copy(done: true, completed: on, clearPriority: true);
  }

  /// Reverses [complete], restoring the priority from `pri:` when present.
  TodoTask reopen() {
    final p = tag('pri');
    final base = p != null && RegExp(r'^[A-Z]$').hasMatch(p)
        ? withoutTag('pri')
        : this;
    return base._copy(
      done: false,
      clearCompleted: true,
      priority: p != null && RegExp(r'^[A-Z]$').hasMatch(p) ? p : priority,
    );
  }

  TodoTask _copy({
    bool? done,
    LocalDate? completed,
    String? priority,
    List<Token>? tokens,
    bool clearPriority = false,
    bool clearCompleted = false,
  }) => TodoTask._(
    done: done ?? this.done,
    completed: clearCompleted ? null : (completed ?? this.completed),
    priority: clearPriority ? null : (priority ?? this.priority),
    created: created,
    tokens: tokens ?? this.tokens,
  );
}

const Set<String> _known = {
  'dur',
  'due',
  'win',
  'by',
  'split',
  'own',
  'loc',
  'id',
};

String _quote(String v) {
  final clean = v.replaceAll('"', "'");
  return RegExp(r'\s').hasMatch(clean) ? '"$clean"' : clean;
}
