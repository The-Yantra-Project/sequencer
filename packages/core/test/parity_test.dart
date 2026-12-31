import 'dart:convert';
import 'dart:io';

import 'package:sequencer_core/sequencer_core.dart';
import 'package:test/test.dart';

void main() {
  final fixtures = jsonDecode(
    File('test/fixtures/parity.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final cases = (fixtures['cases'] as List).cast<Map<String, dynamic>>();
  final learnCases = (fixtures['learn'] as List).cast<Map<String, dynamic>>();
  final weightsSource = File('test/fixtures/weights.json').readAsStringSync();

  group('against the Python trainer', () {
    test('fixtures cover reschedules, dependencies and shared tasks', () {
      expect(cases.where((c) => c['origin'] != null), isNotEmpty);
      expect(cases.where((c) => c['dep_end'] != null), isNotEmpty);
      expect(
        cases.where((c) => (c['task'] as Map)['shared'] == true),
        isNotEmpty,
      );
    });

    test('candidate starts match', () {
      for (final c in cases) {
        final task = Task.fromJson(c['task'] as Map<String, dynamic>);
        final world = World.fromJson(c['world'] as Map<String, dynamic>);
        final starts = candidateStarts(
          task,
          world,
          minStart: c['min_start'] as int,
        );
        expect(starts, (c['starts'] as List).cast<int>());
      }
    });

    test('features match on sampled candidates', () {
      for (final c in cases) {
        final task = Task.fromJson(c['task'] as Map<String, dynamic>);
        final world = World.fromJson(c['world'] as Map<String, dynamic>);
        final starts = (c['starts'] as List).cast<int>();
        final rows = buildFeatures(
          task,
          starts,
          world,
          origin: c['origin'] as int?,
          depEnd: c['dep_end'] as int?,
        );
        final sample = (c['sample'] as List).cast<int>();
        final expected = c['features'] as List;
        for (var k = 0; k < sample.length; k++) {
          final want = (expected[k] as List).cast<num>();
          for (var j = 0; j < want.length; j++) {
            expect(
              rows[sample[k]][j],
              closeTo(want[j].toDouble(), 1e-6),
              reason:
                  'feature ${featureNames[j]} of candidate ${starts[sample[k]]}',
            );
          }
        }
      }
    });

    test('probabilities match', () {
      final scorer = LinearScorer.fromJson(weightsSource);
      for (final c in cases) {
        final task = Task.fromJson(c['task'] as Map<String, dynamic>);
        final world = World.fromJson(c['world'] as Map<String, dynamic>);
        final starts = (c['starts'] as List).cast<int>();
        final rows = buildFeatures(
          task,
          starts,
          world,
          origin: c['origin'] as int?,
          depEnd: c['dep_end'] as int?,
        );
        final got = scorer.probs(rows);
        final want = (c['probs'] as List).cast<num>();
        expect(got.length, want.length);
        for (var i = 0; i < want.length; i++) {
          expect(got[i], closeTo(want[i].toDouble(), 1e-6));
        }
        expect(got.reduce((a, b) => a + b), closeTo(1.0, 1e-9));
        expect(
          confidence(got),
          closeTo((c['confidence'] as num).toDouble(), 1e-6),
        );
      }
    });

    test('one learning step matches', () {
      for (final c in learnCases) {
        final scorer = LinearScorer.fromJson(weightsSource);
        final prior = List.of(scorer.weights);
        final rows = (c['rows'] as List)
            .map((r) => (r as List).map((e) => (e as num).toDouble()).toList())
            .toList();
        scorer.learn(rows, 0, prior: prior);
        final want = (c['weights_after'] as List).cast<num>();
        for (var j = 0; j < want.length; j++) {
          expect(scorer.weights[j], closeTo(want[j].toDouble(), 1e-6));
        }
      }
    });
  });

  group('scorer', () {
    test('rejects a weights file with a different feature set', () {
      final bad = jsonDecode(weightsSource) as Map<String, dynamic>;
      (bad['features'] as List)[0] = 'renamed';
      expect(
        () => LinearScorer.fromJson(jsonEncode(bad)),
        throwsFormatException,
      );
    });

    test('json round trip keeps the weights', () {
      final a = LinearScorer.fromJson(weightsSource);
      final b = LinearScorer.fromJson(a.toJson());
      expect(b.weights, a.weights);
    });

    test('learning raises the probability of the chosen candidate', () {
      final scorer = LinearScorer.fromJson(weightsSource);
      final c = cases.first;
      final task = Task.fromJson(c['task'] as Map<String, dynamic>);
      final world = World.fromJson(c['world'] as Map<String, dynamic>);
      final starts = (c['starts'] as List).cast<int>();
      final rows = buildFeatures(task, starts, world);
      final target = starts.length - 1;
      final before = scorer.probs(rows)[target];
      for (var i = 0; i < 20; i++) {
        scorer.learn(rows, target);
      }
      expect(scorer.probs(rows)[target], greaterThan(before));
    });
  });
}
