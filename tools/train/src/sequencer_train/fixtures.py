"""Exports test vectors so the Dart port can be checked against this code."""

from __future__ import annotations

import argparse
import json
import shutil
from dataclasses import replace
from pathlib import Path

import numpy as np

from . import features
from .model import LinearScorer, confidence
from .sim import N_DAYS, SLOTS_PER_DAY, Task, World, candidate_starts, random_events, random_tasks


def _task_json(task: Task) -> dict:
    return {
        "kind": task.kind, "slots": task.slots, "priority": task.priority, "due_day": task.due_day,
        "window": list(task.window) if task.window else None,
        "place": task.place, "shared": task.shared, "after": task.after,
    }


def _world_json(world: World) -> dict:
    return {
        "busy": world.busy.astype(int).tolist(), "kind_at": world.kind_at.astype(int).tolist(),
        "place_at": world.place_at.astype(int).tolist(), "big": world.big.astype(int).tolist(),
    }


def build_cases(scorer: LinearScorer, rng: np.random.Generator, cases: int) -> tuple[list[dict], list[dict]]:
    """Builds feature and probability cases, plus one-step learning cases.

    Args:
        scorer: Scorer whose probabilities and updates are recorded.
        rng: Random generator.
        cases: Number of placement cases wanted.

    Returns:
        The placement cases and the learning cases.
    """
    out, learn = [], []
    while len(out) < cases:
        world = random_events(rng)
        ends, placed = {}, []
        steps = [(j, t, None, 0) for j, t in enumerate(random_tasks(rng))]
        for j, task, origin, min_start in steps:
            dep_end = ends.get(task.after)
            lo = max(min_start, dep_end or 0)
            starts = candidate_starts(task, world, lo)
            if len(starts) == 0:
                continue
            x, _ = features.build(task, starts, world, origin, dep_end)
            sample = sorted(rng.choice(len(starts), size=min(8, len(starts)), replace=False).tolist())
            case = {
                "task": _task_json(task), "world": _world_json(world), "origin": origin,
                "dep_end": dep_end, "min_start": lo, "starts": starts.tolist(), "sample": sample,
                "features": x[sample].astype(float).tolist(), "probs": scorer.probs(x).tolist(),
                "confidence": confidence(scorer.probs(x)),
            }
            out.append(case)
            if len(starts) >= 20 and len(learn) < 4:
                rows = [int(rng.integers(len(starts)))] + rng.choice(len(starts), size=19, replace=False).tolist()
                rows = list(dict.fromkeys(rows))[:20]
                after = scorer.copy()
                after.update(x[rows], np.ones(len(rows), dtype=bool), prior=scorer.w.copy())
                learn.append({"rows": x[rows].astype(float).tolist(), "weights_after": after.w.tolist()})
            pick = int(rng.integers(len(starts)))
            world.occupy(int(starts[pick]), task.slots, task.kind, task.place)
            ends[j] = int(starts[pick]) + task.slots
            placed.append((task, int(starts[pick])))
        for task, start in placed:
            day = start // SLOTS_PER_DAY
            if day >= N_DAYS - 1 or rng.random() >= 0.2:
                continue
            world.clear(start, task.slots)
            late = replace(task, due_day=N_DAYS - 1, after=-1)
            lo = (day + 1) * SLOTS_PER_DAY
            starts = candidate_starts(late, world, lo)
            if len(starts) == 0:
                world.occupy(start, task.slots, task.kind, task.place)
                continue
            x, _ = features.build(late, starts, world, start, None)
            sample = sorted(rng.choice(len(starts), size=min(8, len(starts)), replace=False).tolist())
            out.append({
                "task": _task_json(late), "world": _world_json(world), "origin": start, "dep_end": None,
                "min_start": lo, "starts": starts.tolist(), "sample": sample,
                "features": x[sample].astype(float).tolist(), "probs": scorer.probs(x).tolist(),
                "confidence": confidence(scorer.probs(x)),
            })
            world.occupy(int(starts[0]), task.slots, task.kind, task.place)
    return out[:cases], learn


def main() -> None:
    """Writes parity fixtures and the weights they were made with."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--weights", type=Path, default=Path("artifacts/weights.json"))
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--cases", type=int, default=40)
    args = parser.parse_args()

    scorer = LinearScorer.load(args.weights)
    cases, learn = build_cases(scorer, np.random.default_rng(7), args.cases)
    args.out.mkdir(parents=True, exist_ok=True)
    shutil.copy(args.weights, args.out / "weights.json")
    (args.out / "parity.json").write_text(json.dumps({"cases": cases, "learn": learn}))
    print(f"{len(cases)} cases, {len(learn)} learning cases -> {args.out}")
