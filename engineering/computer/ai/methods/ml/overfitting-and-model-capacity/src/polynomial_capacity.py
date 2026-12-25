"""Underfitting, good fit, and overfitting with polynomial regression."""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
FIG_ROOT = ROOT / "report" / "figures"
RESULT_PATH = ROOT / "src" / "polynomial_capacity_results.json"


def true_function(x: np.ndarray) -> np.ndarray:
    return 1.5 * np.sin(1.6 * x) + 0.3 * x


def main() -> None:
    rng = np.random.default_rng(20261226)
    x_train = np.linspace(-1.6, 1.6, 14)
    y_train = true_function(x_train) + rng.normal(0, 0.35, size=len(x_train))
    x_test = np.linspace(-1.6, 1.6, 200)
    y_test = true_function(x_test)

    degrees = [1, 3, 15]
    fits = {}
    for degree in degrees:
        coeffs = np.polyfit(x_train, y_train, degree)
        train_pred = np.polyval(coeffs, x_train)
        test_pred = np.polyval(coeffs, x_test)
        fits[str(degree)] = {
            "train_mse": float(np.mean((train_pred - y_train) ** 2)),
            "test_mse": float(np.mean((test_pred - y_test) ** 2)),
            "coeffs": coeffs.tolist(),
        }
    RESULT_PATH.write_text(json.dumps({"degrees": degrees, "fits": fits}, indent=2))

    FIG_ROOT.mkdir(parents=True, exist_ok=True)
    fig, axes = plt.subplots(1, 3, figsize=(12.0, 3.6), sharey=True)
    labels = ["degree 1: underfit", "degree 3: good fit", "degree 15: overfit"]
    xs = np.linspace(-1.6, 1.6, 200)
    for ax, degree, label in zip(axes, degrees, labels):
        coeffs = np.array(fits[str(degree)]["coeffs"])
        ax.scatter(x_train, y_train, s=26, color="#1f6fb2", label="training data")
        ax.plot(xs, true_function(xs), color="#2e8b57", lw=1.8, ls="--", label="true function")
        ax.plot(xs, np.polyval(coeffs, xs), color="#c0392b", lw=1.9, label=f"polynomial fit")
        ax.set_title(label)
        ax.set_xlabel("x")
        ax.set_ylim(-3.2, 3.2)
        ax.grid(alpha=0.2)
    axes[0].set_ylabel("y")
    axes[0].legend(fontsize=7.5, loc="upper left")
    fig.tight_layout()
    fig.savefig(FIG_ROOT / "polynomial-capacity.svg", format="svg", facecolor="white",
                metadata={"Date": None, "Creator": "obsino-ml"})
    plt.close(fig)
    print(f"results {RESULT_PATH.relative_to(ROOT)}")
    print(f"figure  {(FIG_ROOT / 'polynomial-capacity.svg').relative_to(ROOT)}")
    for degree in degrees:
        print(degree, fits[str(degree)]["train_mse"], fits[str(degree)]["test_mse"])


if __name__ == "__main__":
    main()
