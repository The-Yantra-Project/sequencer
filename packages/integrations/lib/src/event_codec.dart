/// Turning placements into calendar events, and events back into tasks.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

import 'calendar_gateway.dart';

/// Private extended property names. Their presence marks an event as the app's.
const String seqProp = 'seq';
const String taskProp = 'task';
const String kindProp = 'kind';
const String chunkProp = 'chunk';
const String keyProp = 'key';

bool isOwnedByApp(RemoteEvent e) => e.privateProps[seqProp] == '1';

/// A fingerprint of what the app writes for an event.
String signature(EventDraft d) {
  final props = d.privateProps.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  final text = [
    d.title,
    d.description,
    d.start.millisecondsSinceEpoch,
    d.end.millisecondsSinceEpoch,
    d.location ?? '',
    for (final p in props) '${p.key}=${p.value}',
  ].join('\u0001');
  return sha1.convert(utf8.encode(text)).toString();
}

/// The event for one block of a task. The description holds the task's
/// todo.txt line with `own:seq`, so the task can be rebuilt from the event.
EventDraft taskDraft(TodoTask todo, PlacementRow p) {
  final text = todo.text.isEmpty ? (todo.id ?? 'Task') : todo.text;
  return EventDraft(
    title: p.chunkCount > 1
        ? '$text (${p.chunkIdx + 1}/${p.chunkCount})'
        : text,
    description: todo.withTag('own', 'seq').toLine(),
    start: p.startAt.toUtc(),
    end: p.endAt.toUtc(),
    privateProps: {
      seqProp: '1',
      taskProp: p.taskId,
      kindProp: 'task',
      chunkProp: '${p.chunkIdx}/${p.chunkCount}',
    },
  );
}

/// The event for a trip.
EventDraft travelDraft(
  TravelBlockRow b, {
  String? fromName,
  String? toName,
}) => EventDraft(
  title:
      'Travel · ${b.minutes} min by ${travelModes[b.mode.clamp(0, travelModes.length - 1)]}',
  description: fromName != null && toName != null
      ? 'From $fromName to $toName'
      : '',
  start: b.startAt.toUtc(),
  end: b.endAt.toUtc(),
  privateProps: {
    seqProp: '1',
    kindProp: 'travel',
    keyProp: '${b.fromKey}>${b.toKey}',
  },
);

/// The todo.txt line in an event description that makes the event a task.
///
/// The first line that has a valid `dur:` and is not already done counts.
/// Plain prose is also valid todo.txt, so without a duration there is
/// nothing to schedule and the event is left alone.
TodoTask? adoptableLine(String? description) {
  if (description == null) return null;
  for (final raw in description.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final t = TodoTask.parse(line);
    if (!t.done && t.durationMinutes != null) return t;
  }
  return null;
}

/// How many 30 minute slots a stretch of time covers, at least one.
int slotsFor(DateTime start, DateTime end) =>
    (end.difference(start).inMinutes / slotMin).round().clamp(1, nSlots);
