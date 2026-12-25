"""One-hidden-layer softmax scorer, used to test whether depth helps."""

from __future__ import annotations

import numpy as np

from .features import N_FEATURES
from .model import LinearScorer, _softmax


class MLPScorer(LinearScorer):
    """Scores slots as softmax(w2 . tanh(W1 x + b1)).

    Attributes:
        hidden: Number of hidden units.
    """

    def __init__(self, hidden: int = 32, seed: int = 0) -> None:
        super().__init__()
        rng = np.random.default_rng(seed)
        self.hidden = hidden
        self.w1 = rng.normal(size=(N_FEATURES, hidden)) / np.sqrt(N_FEATURES)
        self.b1 = np.zeros(hidden)
        self.w = rng.normal(size=hidden) * 0.1

    def probs(self, x: np.ndarray) -> np.ndarray:
        """Returns one probability per candidate of a single decision.

        Args:
            x: Candidate features of shape (n, F).

        Returns:
            Probabilities of shape (n,), summing to 1.
        """
        z = np.tanh(((x - self.mean) / self.std) @ self.w1 + self.b1) @ self.w
        return _softmax(z[None, :], np.ones((1, len(z)), dtype=bool))[0]

    def fit(
        self,
        xb: np.ndarray,
        mask: np.ndarray,
        epochs: int = 60,
        lr: float = 0.01,
        l2: float = 1e-3,
        batch: int = 64,
        seed: int = 0,
    ) -> list[float]:
        """Trains with Adam on packed decisions whose chosen slot is index 0.

        Args:
            xb: Packed features of shape (N, K, F).
            mask: Validity mask of shape (N, K).
            epochs: Passes over the data.
            lr: Adam learning rate.
            l2: L2 penalty on all weights.
            batch: Decisions per step.
            seed: Shuffle seed.

        Returns:
            Mean training loss per epoch.
        """
        rng = np.random.default_rng(seed)
        self.fit_norm(xb, mask)
        params = [self.w1, self.b1, self.w]
        m = [np.zeros_like(p) for p in params]
        v = [np.zeros_like(p) for p in params]
        t, history = 0, []
        for _ in range(epochs):
            order = rng.permutation(len(xb))
            losses = []
            for i in range(0, len(order), batch):
                sel = order[i : i + batch]
                xn = (xb[sel] - self.mean) / self.std
                h = np.tanh(xn @ self.w1 + self.b1)
                p = _softmax(h @ self.w, mask[sel])
                losses.append(-np.log(np.maximum(p[:, 0], 1e-12)).mean())
                dz = p.copy()
                dz[:, 0] -= 1.0
                dz /= len(sel)
                dh = dz[..., None] * self.w * (1 - h**2)
                grads = [
                    np.einsum("nkf,nkh->fh", xn, dh) + l2 * self.w1,
                    dh.sum(axis=(0, 1)),
                    np.einsum("nk,nkh->h", dz, h) + l2 * self.w,
                ]
                t += 1
                for j, (p_, g) in enumerate(zip(params, grads)):
                    m[j] = 0.9 * m[j] + 0.1 * g
                    v[j] = 0.999 * v[j] + 0.001 * g * g
                    p_ -= lr * (m[j] / (1 - 0.9**t)) / (np.sqrt(v[j] / (1 - 0.999**t)) + 1e-8)
            history.append(float(np.mean(losses)))
        return history
