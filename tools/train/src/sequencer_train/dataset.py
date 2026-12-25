"""Turns simulated weeks into labelled decisions."""

from __future__ import annotations

from dataclasses import dataclass, replace

import numpy as np

from . import features
from .personas import PERSONAS, common_term, reschedule_term
from .sim import N_DAYS, SLOTS_PER_DAY, Task, World, candidate_starts, random_events, random_tasks

TEMPERATURE = 0.7


@dataclass(frozen=True)
class Decision:
    """One placement choice among candidate slots.

    Attributes:
        x: Candidate feature matrix, candidates in time order.
        chosen: Index of the slot the persona picked, with noise.
        best: Index of the persona's noiseless favourite.
        utility: Persona utility of every candidate, used only for scoring.
        persona: Name of the persona that chose.
        resched: True when a missed task is being placed again.
    """

    x: np.ndarray
    chosen: int
    best: int
    utility: np.ndarray
    persona: str
    resched: bool = False


MISS_RATE = 0.2


def _place(
    rng: np.random.Generator,
    persona: str,
    task: Task,
    world: World,
    min_start: int = 0,
    origin: int | None = None,
    dep_end: int | None = None,
) -> tuple[Decision | None, int | None]:
    if dep_end is not None:
        min_start = max(min_start, dep_end)
    starts = candidate_starts(task, world, min_start)
    if len(starts) == 0:
        return None, None
    x, ctx = features.build(task, starts, world, origin, dep_end)
    u = PERSONAS[persona](task, starts, ctx) + common_term(task, ctx)
    if origin is not None:
        u = u + reschedule_term(task, ctx)
    chosen = int(np.argmax(u + TEMPERATURE * rng.gumbel(size=len(u))))
    decision = None
    if len(starts) > 1:
        decision = Decision(x, chosen, int(np.argmax(u)), u.astype(np.float32), persona, origin is not None)
    world.occupy(int(starts[chosen]), task.slots, task.kind, task.place)
    return decision, int(starts[chosen])


def simulate_week(rng: np.random.Generator, persona: str) -> list[Decision]:
    """Places one week of tasks, then re-places the ones that were missed.

    Args:
        rng: Random generator.
        persona: Key of PERSONAS.

    Returns:
        One Decision per placement that had at least two candidate slots.
    """
    world = random_events(rng)
    out, placed, ends = [], [], {}
    for j, task in enumerate(random_tasks(rng)):
        dep_end = ends.get(task.after)
        decision, start = _place(rng, persona, task, world, dep_end=dep_end)
        if decision:
            out.append(decision)
        if start is not None:
            placed.append((task, start))
            ends[j] = start + task.slots
    for task, start in placed:
        day = start // SLOTS_PER_DAY
        if day >= N_DAYS - 1 or rng.random() >= MISS_RATE:
            continue
        world.clear(start, task.slots)
        late = replace(task, due_day=N_DAYS - 1, after=-1)
        decision, _ = _place(rng, persona, late, world, (day + 1) * SLOTS_PER_DAY, start)
        if decision:
            out.append(decision)
    return out


def simulate(rng: np.random.Generator, persona: str | None, weeks: int) -> list[Decision]:
    """Simulates several weeks.

    Args:
        rng: Random generator.
        persona: Persona name, or None to draw a persona per week.
        weeks: Number of weeks.

    Returns:
        All decisions, in order.
    """
    names = list(PERSONAS)
    out: list[Decision] = []
    for _ in range(weeks):
        name = persona or names[int(rng.integers(len(names)))]
        out += simulate_week(rng, name)
    return out


def pack(
    decisions: list[Decision], k: int, rng: np.random.Generator
) -> tuple[np.ndarray, np.ndarray]:
    """Subsamples candidates so decisions stack into one array.

    The chosen candidate is always at index 0.

    Args:
        decisions: Decisions to pack.
        k: Candidates kept per decision.
        rng: Random generator.

    Returns:
        Features of shape (N, k, F) and a boolean validity mask of shape (N, k).
    """
    xb = np.zeros((len(decisions), k, features.N_FEATURES), dtype=np.float32)
    mask = np.zeros((len(decisions), k), dtype=bool)
    for i, d in enumerate(decisions):
        others = np.delete(np.arange(len(d.x)), d.chosen)
        keep = rng.permutation(others)[: k - 1]
        rows = np.concatenate([[d.chosen], keep]).astype(int)
        xb[i, : len(rows)] = d.x[rows]
        mask[i, : len(rows)] = True
    return xb, mask
