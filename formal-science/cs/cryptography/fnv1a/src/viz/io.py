"""Small JSON helper for reproducible result files."""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np

from .style import RESULT_ROOT, ROOT


def _clean(value):
    if isinstance(value, dict):
        return {str(k): _clean(v) for k, v in value.items()}
    if isinstance(value, (list, tuple)):
        return [_clean(v) for v in value]
    if isinstance(value, np.ndarray):
        return _clean(value.tolist())
    if isinstance(value, (np.floating, float)):
        return round(float(value), 8)
    if isinstance(value, (np.integer, int)):
        return int(value)
    if isinstance(value, (np.bool_, bool)):
        return bool(value)
    return value


def save_json(name: str, payload: dict, algorithm: str = "fnv1a") -> Path:
    result_dir = RESULT_ROOT / algorithm
    result_dir.mkdir(parents=True, exist_ok=True)
    path = result_dir / (name if name.endswith(".json") else f"{name}.json")
    path.write_text(json.dumps(_clean(payload), indent=1, sort_keys=True))
    print(f"results {path.relative_to(ROOT)}")
    return path
