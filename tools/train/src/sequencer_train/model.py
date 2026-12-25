"""Linear softmax slot scorer with batch training and online updates."""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np

from .dataset import Decision
from .features import FEATURE_NAMES, N_FEATURES

_NEG = -1e9


def _softmax(logits: np.ndarray, mask: np.ndarray) -> np.ndarray:
    z = np.where(mask, logits, _NEG)
    z = z - z.max(axis=-1, keepdims=True)
    e = np.exp(z) * mask
    return e / e.sum(axis=-1, keepdims=True)


class LinearScorer:
    """Scores candidate slots as softmax(w . normalised features).

    Attributes:
        w: Weight vector.
        mean: Feature means used for normalisation.
        std: Feature standard deviations used for normalisation.
    """

    def __init__(self) -> None:
        self.w = np.zeros(N_FEATURES)
        self.mean = np.zeros(N_FEATURES)
        self.std = np.ones(N_FEATURES)

    def copy(self) -> LinearScorer:
        """Returns an independent copy."""
        other = LinearScorer()
        other.w, other.mean, other.std = self.w.copy(), self.mean.copy(), self.std.copy()
        return other

    def fit_norm(self, xb: np.ndarray, mask: np.ndarray) -> None:
        """Sets normalisation from the valid candidates of a packed batch.

        Args:
            xb: Packed features of shape (N, K, F).
            mask: Validity mask of shape (N, K).
        """
        flat = xb[mask]
        self.mean = flat.mean(axis=0)
        self.std = np.maximum(flat.std(axis=0), 1e-3)

    def probs(self, x: np.ndarray) -> np.ndarray:
        """Returns one probability per candidate of a single decision.

        Args:
            x: Candidate features of shape (n, F).

        Returns:
            Probabilities of shape (n,), summing to 1.
        """
        z = ((x - self.mean) / self.std) @ self.w
        return _softmax(z[None, :], np.ones((1, len(z)), dtype=bool))[0]

    def _grad(self, xb: np.ndarray, mask: np.ndarray) -> tuple[float, np.ndarray]:
        xn = (xb - self.mean) / self.std
        p = _softmax(xn @ self.w, mask)
        loss = -np.log(np.maximum(p[:, 0], 1e-12)).mean()
        grad = (np.einsum("nk,nkf->nf", p, xn) - xn[:, 0]).mean(axis=0)
        return float(loss), grad

    def fit(
        self,
        xb: np.ndarray,
        mask: np.ndarray,
        epochs: int = 30,
        lr: float = 0.05,
        l2: float = 1e-4,
        batch: int = 256,
        seed: int = 0,
    ) -> list[float]:
        """Trains with Adam on packed decisions whose chosen slot is index 0.

        Args:
            xb: Packed features of shape (N, K, F).
            mask: Validity mask of shape (N, K).
            epochs: Passes over the data.
            lr: Adam learning rate.
            l2: L2 penalty on the weights.
            batch: Decisions per step.
            seed: Shuffle seed.

        Returns:
            Mean training loss per epoch.
        """
        rng = np.random.default_rng(seed)
        self.fit_norm(xb, mask)
        m, v, t = np.zeros_like(self.w), np.zeros_like(self.w), 0
        history = []
        for _ in range(epochs):
            order = rng.permutation(len(xb))
            losses = []
            for i in range(0, len(order), batch):
                sel = order[i : i + batch]
                loss, g = self._grad(xb[sel], mask[sel])
                g = g + l2 * self.w
                t += 1
                m = 0.9 * m + 0.1 * g
                v = 0.999 * v + 0.001 * g * g
                self.w -= lr * (m / (1 - 0.9**t)) / (np.sqrt(v / (1 - 0.999**t)) + 1e-8)
                losses.append(loss)
            history.append(float(np.mean(losses)))
        return history

    def update(
        self,
        xk: np.ndarray,
        mask: np.ndarray,
        lr: float = 0.05,
        clip: float = 1.0,
        prior: np.ndarray | None = None,
        pull: float = 0.01,
    ) -> None:
        """Applies one clipped gradient step from a single user decision.

        Args:
            xk: One packed decision of shape (K, F), chosen slot at index 0.
            mask: Validity mask of shape (K,).
            lr: Step size.
            clip: Maximum gradient norm.
            prior: Weights to stay near, normally the shipped weights.
            pull: Strength of the pull towards prior.
        """
        _, g = self._grad(xk[None], mask[None])
        norm = np.linalg.norm(g)
        if norm > clip:
            g = g * (clip / norm)
        if prior is not None:
            g = g + pull * (self.w - prior)
        self.w -= lr * g

    def evaluate(self, decisions: list[Decision]) -> dict[str, float]:
        """Scores held-out decisions on their full candidate sets.

        Args:
            decisions: Decisions with all candidates present.

        Returns:
            quality: Mean of (u_top - mean u) / (max u - mean u), where u is the
                persona utility. 1 is the persona's favourite, 0 is a random slot.
            top1: Share where the top slot is the noisy choice.
            top10: Share where the choice is within the top ten slots.
            gain: Mean of ln(n) minus the negative log-likelihood of the choice.
        """
        q = hits = top10 = 0.0
        gain = 0.0
        for d in decisions:
            p = self.probs(d.x)
            top = int(np.argmax(p))
            q += quality(d, top)
            hits += top == d.chosen
            top10 += d.chosen in np.argsort(-p)[:10]
            gain += np.log(len(p)) + np.log(max(p[d.chosen], 1e-12))
        n = len(decisions)
        return {"quality": q / n, "top1": hits / n, "top10": top10 / n, "gain": gain / n}

    def save(self, path: Path) -> None:
        """Writes weights and normalisation as JSON for the Dart scorer.

        Args:
            path: Destination file.
        """
        doc = {
            "version": 1,
            "features": FEATURE_NAMES,
            "mean": self.mean.tolist(),
            "std": self.std.tolist(),
            "weights": self.w.tolist(),
        }
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(doc, indent=1))

    @classmethod
    def load(cls, path: Path) -> LinearScorer:
        """Reads a file written by save.

        Args:
            path: Source file.

        Returns:
            The loaded scorer.
        """
        doc = json.loads(path.read_text())
        assert doc["features"] == FEATURE_NAMES, "feature set changed"
        scorer = cls()
        scorer.w = np.array(doc["weights"])
        scorer.mean = np.array(doc["mean"])
        scorer.std = np.array(doc["std"])
        return scorer


def confidence(p: np.ndarray) -> float:
    """Returns one minus the normalised entropy of a probability vector.

    Args:
        p: Probabilities of one decision.

    Returns:
        0 for a uniform vector, 1 for a one-hot vector. Matches the Dart port.
    """
    if len(p) < 2:
        return 1.0
    h = -float(np.sum(p[p > 0] * np.log(p[p > 0])))
    return 1.0 - h / float(np.log(len(p)))


def quality(d: Decision, pick: int) -> float:
    """Scores a pick from 0 (average slot) to 1 (the persona's favourite).

    Args:
        d: The decision.
        pick: Index of the chosen candidate.

    Returns:
        Normalised quality of the pick.
    """
    spread = float(d.utility.max() - d.utility.mean())
    return 1.0 if spread <= 1e-9 else float((d.utility[pick] - d.utility.mean()) / spread)


def baseline(decisions: list[Decision]) -> dict[str, float]:
    """Scores the earliest-fit baseline and the noisy human ceiling.

    Args:
        decisions: Decisions with all candidates present.

    Returns:
        earliest: Quality of always taking the first slot.
        chooser: Quality of the persona's own noisy choices.
    """
    n = len(decisions)
    return {
        "earliest": sum(quality(d, 0) for d in decisions) / n,
        "chooser": sum(quality(d, d.chosen) for d in decisions) / n,
    }
