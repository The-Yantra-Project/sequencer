"""Hidden preference profiles that stand in for real users.

Each persona scores candidates with rules that are close to, but not exactly,
representable by the features. The model therefore has something to learn and
something it cannot fully capture.
"""

from __future__ import annotations

from collections.abc import Callable

import numpy as np

from .features import Context
from .sim import Task

Utility = Callable[[Task, np.ndarray, Context], np.ndarray]


def _band(hour: np.ndarray, lo: float, hi: float) -> np.ndarray:
    return ((hour >= lo) & (hour < hi)).astype(float)


def morning(task: Task, starts: np.ndarray, ctx: Context) -> np.ndarray:
    """Deep work at peak morning hours, gym first thing, admin after lunch."""
    u = np.zeros(len(starts))
    if task.kind == 0:
        u += 3.0 * _band(ctx.hour, 9, 11.5) + 1.5 * _band(ctx.hour, 8, 9)
    elif task.kind == 2:
        u += 3.0 * _band(ctx.hour, 7, 8.5)
    elif task.kind == 1:
        u += 1.5 * _band(ctx.hour, 14, 17)
    u -= 2.0 * ctx.lunch
    u -= 0.5 * ctx.day * (2 - task.priority)
    u -= 1.0 * (task.kind == 0) * ctx.after_big
    return u + 1.5 * ctx.in_window


def batcher(task: Task, starts: np.ndarray, ctx: Context) -> np.ndarray:
    """Groups work next to other items and does deep work in the afternoon."""
    u = 2.0 * ((ctx.gap_before == 0) | (ctx.gap_after == 0))
    if task.kind == 0:
        u = u + 1.5 * _band(ctx.hour, 13, 16)
    elif task.kind == 3:
        u = u + 1.0 * _band(ctx.hour, 17, 20)
    u = u - 0.3 * ctx.day
    u = u + 1.0 * np.maximum(ctx.same_place_prev, ctx.same_place_next) + 0.8 * np.maximum(ctx.same_kind_prev, ctx.same_kind_next)
    return u + 1.5 * ctx.in_window


def buffered(task: Task, starts: np.ndarray, ctx: Context) -> np.ndarray:
    """Wants breathing room around everything and avoids heavy days."""
    u = np.zeros(len(starts))
    u -= 3.0 * ((ctx.gap_before < 2) | (ctx.gap_after < 2))
    u -= 2.5 * ctx.load
    if task.kind == 0:
        u += 1.0 * _band(ctx.hour, 8, 12)
    elif task.kind == 3:
        u += 1.0 * _band(ctx.hour, 17, 20)
    u -= 0.2 * ctx.day
    u -= 3.0 * ctx.slack_violation + 1.0 * ctx.overrun + 1.5 * (task.kind == 0) * ctx.after_big
    return u + 1.5 * ctx.in_window


PERSONAS: dict[str, Utility] = {"morning": morning, "batcher": batcher, "buffered": buffered}


def reschedule_term(task: Task, ctx: Context) -> np.ndarray:
    """Adds what every persona wants when a missed task is placed again.

    Sooner is better, more so for high priority. Habits such as the gym keep
    their time of day.

    Args:
        task: The task being placed again.
        ctx: Candidate context with reschedule fields filled in.

    Returns:
        Utility to add, zero for first placements.
    """
    urgency = 0.6 + 0.4 * (2 - task.priority)
    habit = 1.5 if task.kind == 2 else 0.5
    return -urgency * ctx.days_late + habit * ctx.same_tod


def common_term(task: Task, ctx: Context) -> np.ndarray:
    """Adds what every persona dislikes: travel, too much deep work, early dependents.

    Args:
        task: The task being placed.
        ctx: Candidate context.

    Returns:
        Utility to add.
    """
    u = -0.3 * (ctx.travel_before + ctx.travel_after) - 1.5 * ctx.deep_over_cap - 0.5 * ctx.dep_days
    if task.shared:
        u = u - 0.8 * ctx.days_late + 1.0 * ctx.same_day
    return u
