"""Hand-written starting weights that encode common scheduling sense."""

from __future__ import annotations

import numpy as np

from .features import FEATURE_NAMES
from .model import LinearScorer

PRIOR: dict[str, float] = {
    "deep_09_11": 1.2, "deep_11_13": 0.8, "deep_07_09": 0.3, "deep_13_15": 0.2,
    "admin_11_13": 0.2, "admin_13_15": 0.6, "admin_15_17": 0.6,
    "health_07_09": 1.2, "health_17_19": 0.6,
    "errand_15_17": 0.4, "errand_17_19": 0.6,
    "hour_07": -0.2, "hour_08": -0.2, "hour_12": -0.3, "hour_20": -0.6, "hour_21": -0.6,
    "lunch_overlap": -1.5,
    "earliness": -0.5, "earliness_x_priority": -0.8,
    "in_window": 1.0, "outside_window": -0.3,
    "last_day": -0.2,
    "days_late": -1.5, "same_tod": 0.6,
    "deep_over_cap": -1.5, "slack_violation": -1.0,
    "travel_before": -0.6, "travel_after": -0.6,
    "deep_after_big": -0.5, "deep_before_big": -0.3, "overrun_no_gap": -0.3,
    "dep_days": -0.5, "shared_late": -0.8, "shared_same_day": 0.5,
    "day_load": -0.8, "long_morning": 0.4, "long_evening": -0.6,
}


def neutral(reference: LinearScorer) -> LinearScorer:
    """Builds a scorer from the written rules.

    Weights are given per raw feature and rescaled to the reference
    normalisation, so the prior and trained scorers share one feature scaling.

    Args:
        reference: Scorer whose mean and std define the normalisation.

    Returns:
        A scorer with the prior weights and the reference normalisation.
    """
    unknown = set(PRIOR) - set(FEATURE_NAMES)
    assert not unknown, f"unknown features: {sorted(unknown)}"
    scorer = LinearScorer()
    scorer.mean, scorer.std = reference.mean.copy(), reference.std.copy()
    raw = np.array([PRIOR.get(name, 0.0) for name in FEATURE_NAMES])
    scorer.w = raw * scorer.std
    return scorer
