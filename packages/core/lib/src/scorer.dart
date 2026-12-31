/// Linear softmax slot scorer with on-device learning.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'features.dart';

/// Scores candidate slots as softmax(w . normalised features).
class LinearScorer {
  LinearScorer({required this.weights, required this.mean, required this.std});

  /// Reads the JSON written by the Python trainer.
  factory LinearScorer.fromJson(String source) {
    final j = jsonDecode(source) as Map<String, dynamic>;
    final names = (j['features'] as List).cast<String>();
    if (names.length != featureNames.length ||
        !List.generate(
          names.length,
          (i) => names[i] == featureNames[i],
        ).every((e) => e)) {
      throw const FormatException(
        'weights file does not match the feature set',
      );
    }
    List<double> vec(String key) =>
        (j[key] as List).map((e) => (e as num).toDouble()).toList();
    return LinearScorer(
      weights: vec('weights'),
      mean: vec('mean'),
      std: vec('std'),
    );
  }

  final List<double> weights;
  final List<double> mean;
  final List<double> std;

  LinearScorer copy() => LinearScorer(
    weights: List.of(weights),
    mean: List.of(mean),
    std: List.of(std),
  );

  String toJson() => jsonEncode({
    'version': 1,
    'features': featureNames,
    'mean': mean,
    'std': std,
    'weights': weights,
  });

  List<double> _normalised(List<double> row) =>
      List.generate(row.length, (j) => (row[j] - mean[j]) / std[j]);

  /// One probability per candidate row, summing to 1.
  List<double> probs(List<List<double>> candidates) {
    final z = candidates.map((row) {
      final xn = _normalised(row);
      var s = 0.0;
      for (var j = 0; j < xn.length; j++) {
        s += xn[j] * weights[j];
      }
      return s;
    }).toList();
    return _softmax(z);
  }

  /// Index of the highest-probability candidate.
  int best(List<List<double>> candidates) {
    final p = probs(candidates);
    var top = 0;
    for (var i = 1; i < p.length; i++) {
      if (p[i] > p[top]) top = i;
    }
    return top;
  }

  /// Applies one clipped gradient step after the user picked [chosen].
  ///
  /// [prior] is the weight vector to stay near, normally the shipped weights,
  /// pulled with strength [pull].
  void learn(
    List<List<double>> candidates,
    int chosen, {
    double lr = 0.05,
    double clip = 1.0,
    List<double>? prior,
    double pull = 0.01,
  }) {
    final xs = candidates.map(_normalised).toList();
    final p = probs(candidates);
    final grad = List.filled(weights.length, 0.0);
    for (var i = 0; i < xs.length; i++) {
      for (var j = 0; j < grad.length; j++) {
        grad[j] += p[i] * xs[i][j];
      }
    }
    for (var j = 0; j < grad.length; j++) {
      grad[j] -= xs[chosen][j];
    }
    var norm = 0.0;
    for (final g in grad) {
      norm += g * g;
    }
    norm = math.sqrt(norm);
    final scale = norm > clip ? clip / norm : 1.0;
    for (var j = 0; j < grad.length; j++) {
      var g = grad[j] * scale;
      if (prior != null) g += pull * (weights[j] - prior[j]);
      weights[j] -= lr * g;
    }
  }
}

/// Confidence of a probability vector: 1 minus its entropy over the maximum.
///
/// A uniform vector gives 0 and a one-hot vector gives 1.
double confidence(List<double> p) {
  if (p.length < 2) return 1.0;
  var h = 0.0;
  for (final v in p) {
    if (v > 0) h -= v * math.log(v);
  }
  return 1.0 - h / math.log(p.length);
}

List<double> _softmax(List<double> z) {
  final m = z.reduce(math.max);
  final e = z.map((v) => math.exp(v - m)).toList();
  final sum = e.reduce((a, b) => a + b);
  return e.map((v) => v / sum).toList();
}
