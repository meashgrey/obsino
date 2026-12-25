"""Synthetic linear regression experiment: normal equation and mini-batch SGD.

Run from the leaf root with uv:

    uv run --directory src python linear_regression.py
"""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
FIG_ROOT = ROOT / "report" / "figures"
RESULT_PATH = ROOT / "src" / "linear_regression_results.json"


def main() -> None:
    rng = np.random.default_rng(20261226)
    n = 120
    x = rng.uniform(-2.0, 2.0, size=(n, 1))
    true_w, true_b = 1.7, 0.6
    y = true_w * x[:, 0] + true_b + rng.normal(0, 0.25, size=n)

    # Normal equation: w = (X^T X)^-1 X^T y with an extra bias column.
    X = np.column_stack([np.ones(n), x])
    theta_normal = np.linalg.solve(X.T @ X, X.T @ y)
    loss_normal = float(np.mean((X @ theta_normal - y) ** 2))

    # Mini-batch SGD on the same objective.
    theta = np.array([0.0, 0.0])
    learning_rate = 0.05
    batch_size = 8
    epochs = 60
    losses = []
    for _ in range(epochs):
        order = rng.permutation(n)
        for start in range(0, n, batch_size):
            idx = order[start : start + batch_size]
            xb = X[idx]
            yb = y[idx]
            gradient = (2.0 / len(idx)) * xb.T @ (xb @ theta - yb)
            theta -= learning_rate * gradient
        losses.append(float(np.mean((X @ theta - y) ** 2)))

    result = {
        "true": {"bias": true_b, "slope": true_w},
        "normal_equation": {
            "bias": float(theta_normal[0]),
            "slope": float(theta_normal[1]),
            "mse": loss_normal,
        },
        "mini_batch_sgd": {
            "bias": float(theta[0]),
            "slope": float(theta[1]),
            "mse": float(losses[-1]),
            "epochs": epochs,
            "batch_size": batch_size,
            "learning_rate": learning_rate,
            "loss_history": losses,
        },
    }
    RESULT_PATH.write_text(json.dumps(result, indent=2))

    FIG_ROOT.mkdir(parents=True, exist_ok=True)
    fig, ax = plt.subplots(figsize=(7.0, 4.0))
    ax.scatter(x[:, 0], y, s=18, alpha=0.65, color="#1f6fb2", label="training data")
    xs = np.linspace(-2.0, 2.0, 100)
    ax.plot(xs, theta_normal[0] + theta_normal[1] * xs, color="#c0392b", lw=2,
            label=f"normal equation: y = {theta_normal[0]:.2f} + {theta_normal[1]:.2f}x")
    ax.plot(xs, theta[0] + theta[1] * xs, color="#2e8b57", lw=1.8, ls="--",
            label=f"mini-batch SGD: y = {theta[0]:.2f} + {theta[1]:.2f}x")
    ax.set_xlabel("x")
    ax.set_ylabel("y")
    ax.set_title("Linear regression fitted by the normal equation and mini-batch SGD")
    ax.grid(alpha=0.25)
    ax.legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(FIG_ROOT / "linear-regression-fit.svg", format="svg",
                facecolor="white", metadata={"Date": None, "Creator": "obsino-ml"})
    plt.close(fig)
    print(f"results {RESULT_PATH.relative_to(ROOT)}")
    print(f"figure  {(FIG_ROOT / 'linear-regression-fit.svg').relative_to(ROOT)}")
    print("normal equation:", result["normal_equation"])
    print("mini-batch SGD:", {k: result["mini_batch_sgd"][k] for k in ("bias", "slope", "mse")})


if __name__ == "__main__":
    main()
