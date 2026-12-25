"""Compare full-batch gradient descent, mini-batch SGD, and single-example SGD."""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
FIG_ROOT = ROOT / "report" / "figures"
RESULT_PATH = ROOT / "src" / "gradient_descent_results.json"


def main() -> None:
    rng = np.random.default_rng(20261226)
    n = 256
    x = rng.uniform(-2.0, 2.0, size=n)
    y = 1.5 * x - 0.4 + rng.normal(0, 0.35, size=n)
    X = np.column_stack([np.ones(n), x])

    def loss(theta: np.ndarray) -> float:
        return float(np.mean((X @ theta - y) ** 2))

    def run(batch_size: int, epochs: int = 25, lr: float = 0.08):
        theta = np.array([0.0, 0.0])
        history = []
        for _ in range(epochs):
            order = np.arange(n) if batch_size == n else rng.permutation(n)
            for start in range(0, n, batch_size):
                idx = order[start : start + batch_size]
                xb, yb = X[idx], y[idx]
                grad = (2.0 / len(idx)) * xb.T @ (xb @ theta - yb)
                theta -= lr * grad
            history.append(loss(theta))
        return theta, history

    configs = {
        "full batch (B=256)": (256, 25, 0.08),
        "mini-batch (B=32)": (32, 25, 0.08),
        "SGD (B=1)": (1, 25, 0.02),
    }
    results = {}
    histories = {}
    for name, (batch, epochs, lr) in configs.items():
        theta, hist = run(batch, epochs, lr)
        results[name] = {
            "batch_size": batch,
            "epochs": epochs,
            "learning_rate": lr,
            "final_loss": hist[-1],
            "bias": float(theta[0]),
            "slope": float(theta[1]),
        }
        histories[name] = hist
    RESULT_PATH.write_text(json.dumps(results, indent=2))

    FIG_ROOT.mkdir(parents=True, exist_ok=True)
    fig, ax = plt.subplots(figsize=(7.2, 4.0))
    for name, hist in histories.items():
        ax.plot(range(1, len(hist) + 1), hist, lw=1.8, label=name)
    ax.set_yscale("log")
    ax.set_xlabel("epoch")
    ax.set_ylabel("training MSE (log scale)")
    ax.set_title("Gradient descent convergence at equal epoch budget")
    ax.grid(alpha=0.25)
    ax.legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(FIG_ROOT / "gradient-descent-convergence.svg", format="svg",
                facecolor="white", metadata={"Date": None, "Creator": "obsino-ml"})
    plt.close(fig)
    print(f"results {RESULT_PATH.relative_to(ROOT)}")
    print(f"figure  {(FIG_ROOT / 'gradient-descent-convergence.svg').relative_to(ROOT)}")
    print(results)


if __name__ == "__main__":
    main()
