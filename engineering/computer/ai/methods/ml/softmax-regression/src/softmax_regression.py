"""Softmax regression on a small synthetic three-class dataset."""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
FIG_ROOT = ROOT / "report" / "figures"
RESULT_PATH = ROOT / "src" / "softmax_regression_results.json"


def softmax(logits: np.ndarray) -> np.ndarray:
    shifted = logits - logits.max(axis=1, keepdims=True)
    exp = np.exp(shifted)
    return exp / exp.sum(axis=1, keepdims=True)


def main() -> None:
    rng = np.random.default_rng(20261226)
    centers = np.array([[-2.0, -1.5], [2.0, -1.0], [0.0, 2.2]])
    n_per_class = 60
    X_parts = []
    y_parts = []
    for label, center in enumerate(centers):
        points = center + rng.normal(0, 0.75, size=(n_per_class, 2))
        X_parts.append(points)
        y_parts.append(np.full(n_per_class, label))
    X = np.vstack(X_parts)
    y = np.concatenate(y_parts)
    n = len(y)

    X_aug = np.column_stack([np.ones(n), X])
    K = len(centers)
    W = rng.normal(0, 0.01, size=(3, K))
    Y = np.eye(K)[y]
    lr = 0.2
    epochs = 120
    loss_history = []
    for _ in range(epochs):
        probs = softmax(X_aug @ W)
        loss_history.append(float(-np.mean(np.log(np.clip(probs[np.arange(n), y], 1e-9, 1.0)))))
        grad = (1.0 / n) * X_aug.T @ (probs - Y)
        W -= lr * grad

    probs = softmax(X_aug @ W)
    accuracy = float(np.mean(np.argmax(probs, axis=1) == y))
    result = {
        "n_examples": n,
        "n_classes": K,
        "learning_rate": lr,
        "epochs": epochs,
        "final_cross_entropy": loss_history[-1],
        "accuracy": accuracy,
        "weights": W.tolist(),
        "loss_history": loss_history,
    }
    RESULT_PATH.write_text(json.dumps(result, indent=2))

    FIG_ROOT.mkdir(parents=True, exist_ok=True)
    xx, yy = np.meshgrid(np.linspace(-4, 4, 200), np.linspace(-3.5, 4, 200))
    grid = np.column_stack([np.ones(xx.size), xx.ravel(), yy.ravel()])
    labels_grid = np.argmax(softmax(grid @ W), axis=1).reshape(xx.shape)
    colors = ["#1f6fb2", "#2e8b57", "#c0392b"]
    fig, ax = plt.subplots(figsize=(6.2, 4.8))
    ax.contourf(xx, yy, labels_grid, levels=[-0.5, 0.5, 1.5, 2.5],
                colors=["#dbeafe", "#d1fae5", "#fee2e2"], alpha=0.75)
    for k in range(K):
        mask = y == k
        ax.scatter(X[mask, 0], X[mask, 1], s=16, color=colors[k], edgecolor="white",
                   linewidth=0.4, label=f"class {k}")
    ax.set_xlabel("feature 1")
    ax.set_ylabel("feature 2")
    ax.set_title(f"Softmax regression decision regions (accuracy = {accuracy:.3f})")
    ax.grid(alpha=0.2)
    ax.legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(FIG_ROOT / "softmax-classification.svg", format="svg", facecolor="white",
                metadata={"Date": None, "Creator": "obsino-ml"})
    plt.close(fig)
    print(f"results {RESULT_PATH.relative_to(ROOT)}")
    print(f"figure  {(FIG_ROOT / 'softmax-classification.svg').relative_to(ROOT)}")
    print(f"accuracy={accuracy:.3f} final_cross_entropy={loss_history[-1]:.3f}")


if __name__ == "__main__":
    main()
