"""Feature extraction for candidate slots."""

from __future__ import annotations

from dataclasses import dataclass

import numpy as np

from .sim import KINDS, N_SLOTS, SLOTS_PER_DAY, TRAVEL, WAKE, SLEEP, Task, World

_GAP_CAP = 4
_LUNCH = (24, 26)
_BANDS = (7, 9, 11, 13, 15, 17, 19, 22)
_FIRST_HOUR = 7
_N_HOURS = 15
_DEEP_CAP_SLOTS = 8
_FULL_DAY = 0.75
_OVERRUN = {0: 1.0, 1: 0.3, 2: 0.0, 3: 0.5}


@dataclass(frozen=True)
class Context:
    """Per-candidate quantities shared by features and personas.

    Attributes:
        hour: Start hour of day as a float.
        day: Day index of each candidate.
        gap_before: Free slots before the candidate, capped.
        gap_after: Free slots after the candidate, capped.
        load: Fraction of the day already busy.
        in_window: 1.0 when the candidate sits inside the task window.
        lunch: Hours of overlap with 12:00 to 13:00.
        days_late: Days after the original slot, zero for a first placement.
        same_tod: 1.0 when within one slot of the original time of day.
        same_day: 1.0 when on the original day.
        deep_over_cap: Deep work beyond four hours that day, in units of four hours.
        slack_violation: How far past 75 percent full the day becomes, scaled to 0..1.
        travel_before: Travel slots needed from the previous item.
        travel_after: Travel slots needed to the next item.
        same_place_prev: 1.0 when the previous item is close and at the same place.
        same_place_next: Same for the next item.
        same_kind_prev: 1.0 when the previous item is close and the same kind of work.
        same_kind_next: Same for the next item.
        after_big: 1.0 when starting right after a long meeting.
        before_big: 1.0 when ending right before a long meeting.
        overrun: Overrun risk times 1.0 when the next item follows with no gap.
        dep_days: Days since the prerequisite finished, scaled.
    """

    hour: np.ndarray
    day: np.ndarray
    gap_before: np.ndarray
    gap_after: np.ndarray
    load: np.ndarray
    in_window: np.ndarray
    lunch: np.ndarray
    days_late: np.ndarray
    same_tod: np.ndarray
    same_day: np.ndarray
    deep_over_cap: np.ndarray
    slack_violation: np.ndarray
    travel_before: np.ndarray
    travel_after: np.ndarray
    same_place_prev: np.ndarray
    same_place_next: np.ndarray
    same_kind_prev: np.ndarray
    same_kind_next: np.ndarray
    after_big: np.ndarray
    before_big: np.ndarray
    overrun: np.ndarray
    dep_days: np.ndarray


def _names() -> list[str]:
    names = ["hour_sin", "hour_cos"]
    names += [f"hour_{h:02d}" for h in range(_FIRST_HOUR, _FIRST_HOUR + _N_HOURS)]
    for kind in KINDS:
        names += [f"{kind}_{lo:02d}_{hi:02d}" for lo, hi in zip(_BANDS, _BANDS[1:])]
    names += ["earliness", "earliness_x_priority", "in_window", "outside_window"]
    names += ["slack", "last_day", "gap_before", "gap_after", "adjacent", "tight"]
    names += ["day_load", "long_morning", "long_evening", "lunch_overlap"]
    names += ["is_resched", "days_late", "same_tod", "same_day"]
    names += ["deep_day_total", "deep_over_cap", "slack_violation"]
    names += ["travel_before", "travel_after", "same_place_prev", "same_place_next"]
    names += ["same_kind_prev", "same_kind_next", "after_big", "before_big"]
    names += ["deep_after_big", "deep_before_big", "overrun_no_gap"]
    names += ["has_dep", "dep_days", "shared_late", "shared_same_day"]
    return names


FEATURE_NAMES = _names()
N_FEATURES = len(FEATURE_NAMES)


def build(
    task: Task,
    starts: np.ndarray,
    world: World,
    origin: int | None = None,
    dep_end: int | None = None,
) -> tuple[np.ndarray, Context]:
    """Computes features for every candidate start of one task.

    Args:
        task: The task being placed.
        starts: Candidate start slots, ascending.
        world: Current occupancy, including already placed tasks.
        origin: Original start slot when this is a reschedule, else None.
        dep_end: End slot of the prerequisite task, else None.

    Returns:
        A (candidates, N_FEATURES) float32 matrix and the shared Context.
    """
    n = len(starts)
    prev, nxt = world.neighbours()
    end = starts + task.slots
    gap_b = np.minimum(starts - 1 - prev[starts - 1], _GAP_CAP)
    gap_a = np.minimum(nxt[np.minimum(end, N_SLOTS - 1)] - end, _GAP_CAP)

    day = starts // SLOTS_PER_DAY
    sod = starts % SLOTS_PER_DAY
    hour = sod / 2.0
    per_day = world.busy.reshape(-1, SLOTS_PER_DAY)
    load = per_day.sum(axis=1)[day] / 24.0

    if task.window is None:
        in_window = outside = np.zeros(n)
    else:
        in_window = ((sod >= task.window[0]) & (sod + task.slots <= task.window[1])).astype(float)
        outside = 1.0 - in_window

    lunch = np.clip(np.minimum(sod + task.slots, _LUNCH[1]) - np.maximum(sod, _LUNCH[0]), 0, None) / 2.0

    if origin is None:
        days_late = same_tod = same_day = np.zeros(n)
    else:
        days_late = (starts - origin) / SLOTS_PER_DAY
        same_tod = (np.abs(sod - origin % SLOTS_PER_DAY) <= 1).astype(float)
        same_day = (day == origin // SLOTS_PER_DAY).astype(float)

    deep_task = float(task.kind == 0)
    deep_day = (world.kind_at.reshape(-1, SLOTS_PER_DAY) == 0).sum(axis=1)[day]
    deep_total = (deep_day + deep_task * task.slots) / _DEEP_CAP_SLOTS
    deep_over = deep_task * np.maximum(0.0, deep_total - 1.0)
    waking = per_day[:, WAKE:SLEEP].sum(axis=1)[day]
    fullness = (waking + task.slots) / (SLEEP - WAKE)
    slack_viol = np.maximum(0.0, fullness - _FULL_DAY) / (1 - _FULL_DAY)

    p, q = prev[starts - 1], nxt[np.minimum(end, N_SLOTS - 1)]
    near_p = (p >= 0) & (p // SLOTS_PER_DAY == day) & (gap_b <= 1)
    near_q = (q < N_SLOTS) & (q // SLOTS_PER_DAY == day) & (gap_a <= 1)
    pp, qq = np.maximum(p, 0), np.minimum(q, N_SLOTS - 1)
    same_place_p = (near_p & (world.place_at[pp] == task.place)).astype(float)
    same_place_q = (near_q & (world.place_at[qq] == task.place)).astype(float)
    same_kind_p = (near_p & (world.kind_at[pp] == task.kind)).astype(float)
    same_kind_q = (near_q & (world.kind_at[qq] == task.kind)).astype(float)
    travel_p = np.where(near_p, TRAVEL[world.place_at[pp], task.place], 0) / 2.0
    travel_q = np.where(near_q, TRAVEL[task.place, world.place_at[qq]], 0) / 2.0
    after_big = (near_p & world.big[pp]).astype(float)
    before_big = (near_q & world.big[qq]).astype(float)
    overrun = _OVERRUN[task.kind] * (near_q & (gap_a == 0)).astype(float)

    if dep_end is None:
        dep_days = np.zeros(n)
        has_dep = 0.0
    else:
        dep_days = np.maximum(0, starts - dep_end) / SLOTS_PER_DAY / 3.0
        has_dep = 1.0

    ctx = Context(
        hour, day, gap_b, gap_a, load, in_window, lunch, days_late, same_tod, same_day,
        deep_over, slack_viol, travel_p * 2, travel_q * 2, same_place_p, same_place_q,
        same_kind_p, same_kind_q, after_big, before_big, overrun, dep_days,
    )

    cols = [np.sin(2 * np.pi * hour / 24), np.cos(2 * np.pi * hour / 24)]
    hour_bin = np.clip(np.floor(hour).astype(int) - _FIRST_HOUR, 0, _N_HOURS - 1)
    cols += list(np.eye(_N_HOURS)[hour_bin].T)
    for kind in range(len(KINDS)):
        cols += [(task.kind == kind) * ((hour >= lo) & (hour < hi)).astype(float) for lo, hi in zip(_BANDS, _BANDS[1:])]
    early = day / 6.0
    cols += [early, early * (2 - task.priority) / 2.0, in_window, outside]
    cols += [(task.due_day - day) / 6.0, (day == task.due_day).astype(float)]
    cols += [gap_b / _GAP_CAP, gap_a / _GAP_CAP]
    cols += [((gap_b == 0) | (gap_a == 0)).astype(float)]
    cols += [((gap_b == 1) | (gap_a == 1)).astype(float)]
    long_ = task.slots / 6.0
    cols += [load, long_ * (hour < 12), long_ * (hour >= 17), lunch]
    flag = np.full(n, float(origin is not None))
    cols += [flag, days_late / 3.0, same_tod, same_day]
    cols += [deep_total * deep_task, deep_over, slack_viol]
    cols += [travel_p, travel_q, same_place_p, same_place_q]
    cols += [same_kind_p, same_kind_q, after_big, before_big]
    cols += [deep_task * after_big, deep_task * before_big, overrun]
    cols += [np.full(n, has_dep), dep_days, float(task.shared) * days_late / 3.0, float(task.shared) * same_day]
    return np.stack(cols, axis=1).astype(np.float32), ctx
