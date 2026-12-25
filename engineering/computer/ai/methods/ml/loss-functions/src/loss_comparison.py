"""Compare L1 and L2 losses, gradients, and outlier sensitivity."""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
FIG_ROOT = ROOT / "report" / "figures"
RESULT_PATH = ROOT / "src" / "loss_comparison_results.json"


def main() -> None:
    r = np.linspace(-3.0, 3.0, 241)
    l1 = np.abs(r)
    l2 = 0.5 * r**2
    l1_grad = np.sign(r)
    l2_grad = r

    residuals = np.array([-1.0, 1.0, -1.0, 1.0, 10.0])
    result = {
        "sample_residuals": residuals.tolist(),
        "L1_mean_loss": float(np.mean(np.abs(residuals))),
        "L2_mean_loss": float(np.mean(0.5 * residuals**2)),
        "median_residual": float(np.median(residuals)),
        "mean_residual": float(np.mean(residuals)),
        "L1_derivative_at_0": "undefined / subgradient interval [-1, 1]",
        "L2_derivative_at_0": 0.0,
    }
    RESULT_PATH.write_text(json.dumps(result, indent=2))

    FIG_ROOT.mkdir(parents=True, exist_ok=True)
    fig, axes = plt.subplots(1, 2, figsize=(10.0, 4.0))
    axes[0].plot(r, l1, color="#1f6fb2", lw=2, label=r"$L_1(r)=|r|$")
    axes[0].plot(r, l2, color="#c0392b", lw=2, label=r"$L_2(r)=\frac{1}{2}r^2$")
    axes[0].set_xlabel("residual r = y - y_hat")
    axes[0].set_ylabel("loss")
    axes[0].set_title("Loss as a function of residual")
    axes[0].grid(alpha=0.25)
    axes[0].legend()

    axes[1].plot(r, l1_grad, color="#1f6fb2", lw=2, label=r"$dL_1/dr = sign(r)$")
    axes[1].plot(r, l2_grad, color="#c0392b", lw=2, label=r"$dL_2/dr = r$")
    axes[1].set_xlabel("residual r")
    axes[1].set_ylabel("gradient")
    axes[1].set_title("Gradient growth: constant versus linear in residual")
    axes[1].grid(alpha=0.25)
    axes[1].legend()

    fig.tight_layout()
    fig.savefig(FIG_ROOT / "loss-comparison.svg", format="svg", facecolor="white",
                metadata={"Date": None, "Creator": "obsino-ml"})
    plt.close(fig)
    print(f"results {RESULT_PATH.relative_to(ROOT)}")
    print(f"figure  {(FIG_ROOT / 'loss-comparison.svg').relative_to(ROOT)}")
    print(result)


if __name__ == "__main__":
    main()
