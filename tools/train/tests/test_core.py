import numpy as np

from sequencer_train import dataset, features
from sequencer_train.model import LinearScorer
from sequencer_train.sim import (
    SLEEP,
    SLOTS_PER_DAY,
    TRAVEL,
    WAKE,
    Task,
    candidate_starts,
    random_events,
)


def test_candidates_respect_busy_and_waking_hours():
    rng = np.random.default_rng(1)
    world = random_events(rng)
    busy = world.busy
    task = Task(kind=0, slots=6, priority=0, due_day=4, window=None)
    starts = candidate_starts(task, world)
    assert len(starts) > 0
    for s in starts:
        assert not busy[s : s + task.slots].any()
        assert WAKE <= s % SLOTS_PER_DAY and s % SLOTS_PER_DAY + task.slots <= SLEEP
        assert s // SLOTS_PER_DAY <= task.due_day


def test_feature_matrix_shape_and_finite():
    rng = np.random.default_rng(2)
    for d in dataset.simulate(rng, None, 3):
        assert d.x.shape[1] == features.N_FEATURES
        assert np.isfinite(d.x).all()


def test_gradient_matches_finite_difference():
    rng = np.random.default_rng(3)
    xb, mask = dataset.pack(dataset.simulate(rng, "morning", 3), 16, rng)
    scorer = LinearScorer()
    scorer.fit_norm(xb, mask)
    scorer.w = rng.normal(size=scorer.w.shape) * 0.1
    _, grad = scorer._grad(xb, mask)
    for j in (0, 5, 17):
        eps = 1e-5
        scorer.w[j] += eps
        hi, _ = scorer._grad(xb, mask)
        scorer.w[j] -= 2 * eps
        lo, _ = scorer._grad(xb, mask)
        scorer.w[j] += eps
        assert abs((hi - lo) / (2 * eps) - grad[j]) < 1e-5


def test_probabilities_sum_to_one_and_roundtrip(tmp_path):
    rng = np.random.default_rng(4)
    decisions = dataset.simulate(rng, "batcher", 2)
    xb, mask = dataset.pack(decisions, 16, rng)
    scorer = LinearScorer()
    scorer.fit(xb, mask, epochs=2)
    scorer.save(tmp_path / "w.json")
    loaded = LinearScorer.load(tmp_path / "w.json")
    p = scorer.probs(decisions[0].x)
    assert abs(p.sum() - 1) < 1e-9
    assert np.allclose(p, loaded.probs(decisions[0].x))


def test_travel_gap_is_respected():
    rng = np.random.default_rng(5)
    for _ in range(20):
        world = random_events(rng)
        task = Task(kind=2, slots=2, priority=0, due_day=6, window=None, place=2)
        prev, nxt = world.neighbours()
        for s in candidate_starts(task, world):
            p, q, e = prev[s - 1], nxt[min(s + 2, 335)], s + 2
            if p >= 0 and p // SLOTS_PER_DAY == s // SLOTS_PER_DAY:
                assert s - 1 - p >= TRAVEL[world.place_at[p], 2]
            if q < 336 and q // SLOTS_PER_DAY == s // SLOTS_PER_DAY:
                assert q - e >= TRAVEL[2, world.place_at[q]]


def test_reschedules_start_after_the_miss():
    rng = np.random.default_rng(6)
    found = [d for d in dataset.simulate(rng, "morning", 20) if d.resched]
    assert found and all(d.x[:, features.FEATURE_NAMES.index("is_resched")].min() == 1.0 for d in found)
