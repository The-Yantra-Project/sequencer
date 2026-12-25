"""Synthetic weeks: a calendar of fixed events plus a queue of tasks."""

from __future__ import annotations

from dataclasses import dataclass, replace

import numpy as np

SLOT_MIN = 30
WORK_MIN = 25
BREAK_MIN = 5
SLOTS_PER_DAY = 48
N_DAYS = 7
N_SLOTS = SLOTS_PER_DAY * N_DAYS
WAKE = 7 * 2
SLEEP = 22 * 2
KINDS = ("deep", "admin", "health", "errand")
MEETING = 4
BIG_MEETING_SLOTS = 3
_DURATIONS = {0: (2, 3, 4, 6), 1: (1, 2, 3), 2: (2,), 3: (1, 2, 3)}
TRAVEL = np.array([[0, 1, 1, 2], [1, 0, 1, 2], [1, 1, 0, 2], [2, 2, 2, 0]])


@dataclass(frozen=True)
class Task:
    """A task to place.

    Attributes:
        kind: Index into KINDS.
        slots: Duration in slots of 25 minutes of work plus a 5 minute break.
        priority: 0 is highest (A), 2 is lowest (C).
        due_day: Last day index (0 to 6) the task may start on.
        window: Preferred (start, end) slot-of-day range, or None.
        place: Index of where the task happens: home, office, gym, other.
        shared: True when someone else depends on the task happening on time.
        after: Index of a task that must finish first, or -1.
    """

    kind: int
    slots: int
    priority: int
    due_day: int
    window: tuple[int, int] | None
    place: int = 0
    shared: bool = False
    after: int = -1


class World:
    """What occupies each slot of the week.

    Attributes:
        busy: True where something is placed.
        kind_at: Task kind or MEETING per slot, -1 when free.
        place_at: Place index per slot, -1 when free.
        big: True on slots of meetings of at least 90 minutes.
    """

    def __init__(self) -> None:
        self.busy = np.zeros(N_SLOTS, dtype=bool)
        self.kind_at = np.full(N_SLOTS, -1, dtype=np.int8)
        self.place_at = np.full(N_SLOTS, -1, dtype=np.int8)
        self.big = np.zeros(N_SLOTS, dtype=bool)

    def occupy(self, start: int, slots: int, kind: int, place: int, big: bool = False) -> None:
        """Marks slots as taken.

        Args:
            start: First slot.
            slots: Number of slots.
            kind: Task kind or MEETING.
            place: Place index.
            big: True for a long meeting.
        """
        sl = slice(start, start + slots)
        self.busy[sl], self.kind_at[sl], self.place_at[sl], self.big[sl] = True, kind, place, big

    def clear(self, start: int, slots: int) -> None:
        """Frees slots, as when a task is missed.

        Args:
            start: First slot.
            slots: Number of slots.
        """
        sl = slice(start, start + slots)
        self.busy[sl], self.kind_at[sl], self.place_at[sl], self.big[sl] = False, -1, -1, False

    def neighbours(self) -> tuple[np.ndarray, np.ndarray]:
        """Returns the last busy slot at or before, and first at or after, each slot."""
        idx = np.arange(N_SLOTS)
        prev = np.maximum.accumulate(np.where(self.busy, idx, -1))
        nxt = np.minimum.accumulate(np.where(self.busy, idx, N_SLOTS)[::-1])[::-1]
        return prev, nxt


def random_events(rng: np.random.Generator) -> World:
    """Builds a week with weekday meetings and a few weekend events.

    Args:
        rng: Random generator.

    Returns:
        A World containing only fixed events.
    """
    world = World()
    for day in range(N_DAYS):
        n = rng.integers(1, 4) if day < 5 else rng.integers(0, 2)
        for _ in range(n):
            start = day * SLOTS_PER_DAY + int(rng.integers(18, 32))
            length = int(rng.integers(1, 4))
            place = 1 if rng.random() < 0.7 else 3
            world.occupy(start, length, MEETING, place, length >= BIG_MEETING_SLOTS)
    return world


def random_tasks(rng: np.random.Generator) -> list[Task]:
    """Builds a queue of tasks, sorted by priority as the solver would order them.

    Args:
        rng: Random generator.

    Returns:
        Tasks with the highest priority first.
    """
    tasks = []
    for _ in range(int(rng.integers(18, 30))):
        kind = int(rng.choice(4, p=[0.3, 0.3, 0.15, 0.25]))
        window = None
        if rng.random() < 0.25:
            start = int(rng.integers(8, 15)) * 2
            window = (start, start + 6)
        place = {0: int(rng.integers(0, 2)), 1: 1, 2: 2, 3: 3}[kind]
        tasks.append(
            Task(
                kind=kind,
                slots=int(rng.choice(_DURATIONS[kind])),
                priority=int(rng.choice(3, p=[0.25, 0.4, 0.35])),
                due_day=int(rng.integers(2, N_DAYS)),
                window=window,
                place=place,
                shared=kind in (0, 1) and rng.random() < 0.15,
            )
        )
    tasks.sort(key=lambda t: t.priority)
    return [
        replace(t, after=int(rng.integers(0, j))) if j > 0 and t.kind in (0, 1) and rng.random() < 0.2 else t
        for j, t in enumerate(tasks)
    ]


def candidate_starts(task: Task, world: World, min_start: int = 0) -> np.ndarray:
    """Lists every valid start slot for a task.

    A start is valid when the task fits inside waking hours on a day up to its
    due day, overlaps nothing, and leaves enough travel time to the items just
    before and after it on the same day.

    Args:
        task: The task to place.
        world: Current occupancy.
        min_start: Earliest allowed start slot, for rescheduling and dependencies.

    Returns:
        Ascending array of start slot indices.
    """
    cum = np.concatenate([[0], np.cumsum(world.busy)])
    starts = np.arange(N_SLOTS - task.slots + 1)
    in_day = starts % SLOTS_PER_DAY
    ok = (
        (starts >= min_start)
        & (in_day >= WAKE)
        & (in_day + task.slots <= SLEEP)
        & (starts // SLOTS_PER_DAY <= task.due_day)
        & (cum[starts + task.slots] - cum[starts] == 0)
    )
    starts = starts[ok]
    if len(starts) == 0:
        return starts
    prev, nxt = world.neighbours()
    end = starts + task.slots
    p = prev[starts - 1]
    q = nxt[np.minimum(end, N_SLOTS - 1)]
    day = starts // SLOTS_PER_DAY
    near_p = (p >= 0) & (p // SLOTS_PER_DAY == day)
    near_q = (q < N_SLOTS) & (q // SLOTS_PER_DAY == day)
    need_p = TRAVEL[world.place_at[np.maximum(p, 0)], task.place]
    need_q = TRAVEL[task.place, world.place_at[np.minimum(q, N_SLOTS - 1)]]
    bad = (near_p & (starts - 1 - p < need_p)) | (near_q & (q - end < need_q))
    return starts[~bad]
