"""Command line entry: pretrain, evaluate, test on-device adaptation, export."""

from __future__ import annotations

import argparse
from pathlib import Path

import numpy as np

from . import dataset
from .features import FEATURE_NAMES
from .mlp import MLPScorer
from .model import LinearScorer, baseline, confidence, quality
from .personas import PERSONAS
from .prior import neutral

K = 48
CHECKPOINTS = (0, 25, 50, 100, 200, 400)


def _row(cells: list[str], widths: list[int]) -> str:
    return "  ".join(c.ljust(w) for c, w in zip(cells, widths))


def pretrain(weeks: int, seed: int) -> LinearScorer:
    """Trains the shipped weights on a mixture of personas.

    Args:
        weeks: Simulated weeks of training data.
        seed: Random seed.

    Returns:
        The trained scorer.
    """
    rng = np.random.default_rng(seed)
    decisions = dataset.simulate(rng, None, weeks)
    xb, mask = dataset.pack(decisions, K, rng)
    scorer = LinearScorer()
    history = scorer.fit(xb, mask)
    print(f"pretrain: {len(decisions)} decisions, loss {history[0]:.3f} -> {history[-1]:.3f}")
    return scorer


def report(scorers: dict[str, LinearScorer], seed: int, weeks: int = 40) -> None:
    """Prints held-out slot quality per persona for each scorer.

    Args:
        scorers: Scorers to compare, by name.
        seed: Random seed for the held-out weeks.
        weeks: Held-out weeks per persona.
    """
    widths = [10, 10, 10] + [10] * len(scorers)
    print("\nHeld-out slot quality: 0 = random slot, 1 = the persona's favourite")
    print(_row(["persona", "earliest", "chooser"] + list(scorers), widths))
    for name in PERSONAS:
        test = dataset.simulate(np.random.default_rng(seed + 1), name, weeks)
        b = baseline(test)
        cells = [b["earliest"], b["chooser"]] + [s.evaluate(test)["quality"] for s in scorers.values()]
        print(_row([name] + [f"{x:.3f}" for x in cells], widths))


def adapt(starts: dict[str, LinearScorer], seed: int, test_weeks: int = 30) -> None:
    """Measures how fast one user's own choices improve each starting scorer.

    Args:
        starts: Starting scorers by name. Each is also its own pull-back anchor.
        seed: Random seed.
        test_weeks: Held-out weeks used to score each checkpoint.
    """
    print("\nOn-device adaptation (slot quality on the user's held-out weeks)")
    widths = [10, 10] + [7] * len(CHECKPOINTS)
    print(_row(["persona", "start"] + [f"n={c}" for c in CHECKPOINTS], widths))
    for name in PERSONAS:
        rng = np.random.default_rng(seed + 2)
        stream = dataset.simulate(rng, name, 30)[: CHECKPOINTS[-1]]
        xb, mask = dataset.pack(stream, K, rng)
        test = dataset.simulate(np.random.default_rng(seed + 1), name, test_weeks)
        for label, start in starts.items():
            scorer = start.copy()
            prior = start.w.copy()
            scores = []
            for i in range(CHECKPOINTS[-1] + 1):
                if i in CHECKPOINTS:
                    scores.append(scorer.evaluate(test)["quality"])
                if i < len(xb):
                    scorer.update(xb[i], mask[i], prior=prior)
            print(_row([name, label] + [f"{s:.3f}" for s in scores], widths))


def report_resched(scorers: dict[str, LinearScorer], seed: int, weeks: int = 80) -> None:
    """Prints slot quality on rescheduled tasks only.

    The earliest column is the next free slot after the miss.

    Args:
        scorers: Scorers to compare, by name.
        seed: Random seed.
        weeks: Held-out weeks per persona.
    """
    widths = [10, 10, 10] + [10] * len(scorers)
    print("\nRescheduled tasks only (a missed task placed again)")
    print(_row(["persona", "next free", "chooser"] + list(scorers), widths))
    for name in PERSONAS:
        test = [d for d in dataset.simulate(np.random.default_rng(seed + 1), name, weeks) if d.resched]
        b = baseline(test)
        cells = [b["earliest"], b["chooser"]] + [s.evaluate(test)["quality"] for s in scorers.values()]
        print(_row([f"{name} ({len(test)})"] + [f"{x:.3f}" for x in cells], widths))


def depth(seed: int, sizes: tuple[int, ...] = (100, 400, 2000)) -> None:
    """Compares linear and one-hidden-layer scorers trained on one user's data.

    Args:
        seed: Random seed.
        sizes: Number of the user's own decisions to train on.
    """
    print("\nDepth test: trained from scratch on one persona's own decisions")
    widths = [10, 8] + [9] * len(sizes)
    print(_row(["persona", "model"] + [f"n={n}" for n in sizes], widths))
    for name in PERSONAS:
        rng = np.random.default_rng(seed + 3)
        pool = dataset.simulate(rng, name, 160)
        test = dataset.simulate(np.random.default_rng(seed + 1), name, 40)
        for label, make in (("linear", LinearScorer), ("mlp-16", lambda: MLPScorer(16)), ("mlp-64", lambda: MLPScorer(64))):
            cells = []
            for n in sizes:
                xb, mask = dataset.pack(pool[:n], K, np.random.default_rng(seed))
                scorer = make()
                scorer.fit(xb, mask, epochs=40 if label == "linear" else 60)
                cells.append(f"{scorer.evaluate(test)['quality']:.3f}")
            print(_row([name, label] + cells, widths))


def top_features(scorer: LinearScorer, count: int = 8) -> list[tuple[str, float]]:
    """Lists the features with the largest effect per standard deviation.

    Args:
        scorer: Linear scorer.
        count: Number of features to return.

    Returns:
        Pairs of feature name and normalised weight, largest magnitude first.
    """
    order = np.argsort(-np.abs(scorer.w))[:count]
    return [(FEATURE_NAMES[i], float(scorer.w[i])) for i in order]


def drivers(prior: LinearScorer, seed: int) -> None:
    """Prints the features that matter most for the prior and for adapted users.

    Args:
        prior: The shipped scorer.
        seed: Random seed.
    """
    print("\nStrongest features (weight per standard deviation)")
    for label, scorer in [("prior", prior)] + [(n, _adapted(prior, n, seed)) for n in PERSONAS]:
        items = ", ".join(f"{n} {w:+.2f}" for n, w in top_features(scorer))
        print(f"{label:9s} {items}")


def _adapted(prior: LinearScorer, persona: str, seed: int, n: int = 400) -> LinearScorer:
    rng = np.random.default_rng(seed + 2)
    stream = dataset.simulate(rng, persona, 30)[:n]
    xb, mask = dataset.pack(stream, K, rng)
    scorer = prior.copy()
    for i in range(len(xb)):
        scorer.update(xb[i], mask[i], prior=prior.w)
    return scorer


THRESHOLDS = (0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8)


def confidence_sweep(prior: LinearScorer, seed: int, weeks: int = 40) -> None:
    """Shows how the confidence threshold trades model picks for earliest-slot picks.

    For each threshold the hybrid takes the model's pick when its confidence
    reaches the threshold and the earliest valid slot otherwise.

    Args:
        prior: The shipped scorer.
        seed: Random seed.
        weeks: Held-out weeks per persona.
    """
    for stage in (0, 25, 100):
        print(f"\nConfidence threshold after {stage} of the user's own decisions")
        widths = [9, 8] + [9] * len(PERSONAS) + [8]
        print(_row(["thresh", "model%"] + list(PERSONAS) + ["mean"], widths))
        per = {}
        for name in PERSONAS:
            scorer = prior if stage == 0 else _adapted(prior, name, seed, stage)
            test = dataset.simulate(np.random.default_rng(seed + 1), name, weeks)
            rows = []
            for d in test:
                p = scorer.probs(d.x)
                rows.append((confidence(p), quality(d, int(np.argmax(p))), quality(d, 0)))
            per[name] = np.array(rows)
        for t in THRESHOLDS:
            cells, share = [], []
            for name in PERSONAS:
                r = per[name]
                use = r[:, 0] >= t
                cells.append(float(np.where(use, r[:, 1], r[:, 2]).mean()))
                share.append(float(use.mean()))
            print(_row([f"{t:.1f}", f"{100 * np.mean(share):.0f}"] + [f"{x:.3f}" for x in cells] + [f"{np.mean(cells):.3f}"], widths))
        allr = np.vstack(list(per.values()))
        print(f"median confidence {np.median(allr[:, 0]):.2f}, "
              f"correlation of confidence with model gain over earliest {np.corrcoef(allr[:, 0], allr[:, 1] - allr[:, 2])[0, 1]:.2f}")


def main() -> None:
    """Runs the full pipeline and writes weights.json."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--weeks", type=int, default=600)
    parser.add_argument("--seed", type=int, default=0)
    parser.add_argument("--only", choices=["all", "depth", "drivers", "confidence"], default="all")
    parser.add_argument("--out", type=Path, default=Path("artifacts/weights.json"))
    args = parser.parse_args()

    if args.only == "depth":
        depth(args.seed)
        return
    mixture = pretrain(args.weeks, args.seed)
    prior = neutral(mixture)
    zero = LinearScorer()
    zero.mean, zero.std = mixture.mean.copy(), mixture.std.copy()
    report({"prior": prior, "mixture": mixture}, args.seed)
    report_resched({"prior": prior, "mixture": mixture}, args.seed)
    if args.only == "confidence":
        confidence_sweep(prior, args.seed)
        return
    if args.only == "drivers":
        zero = LinearScorer()
        zero.mean, zero.std = mixture.mean.copy(), mixture.std.copy()
        adapt({"prior": prior, "zero": zero}, args.seed)
        drivers(prior, args.seed)
        prior.save(args.out)
        return
    adapt({"prior": prior, "mixture": mixture, "zero": zero}, args.seed)
    drivers(prior, args.seed)
    depth(args.seed)
    prior.save(args.out)
    print(f"\nwrote {args.out} ({args.out.stat().st_size} bytes)")
