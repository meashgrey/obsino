"""Logic gates and 1-bit full adder: verification and SchemDraw figures.

Run from the leaf root with uv:

    uv run --directory src python full_adder.py

The script checks the half-adder and full-adder truth tables, writes the
verification data to src/full_adder_results.json, and generates two local SVG
figures in report/figures/ with SchemDraw.
"""

from __future__ import annotations

import json
from pathlib import Path

import schemdraw
import schemdraw.elements as elm
from schemdraw import logic

ROOT = Path(__file__).resolve().parents[1]
FIG_ROOT = ROOT / "report" / "figures"
RESULT_PATH = ROOT / "src" / "full_adder_results.json"

BLUE = "#1f6fb2"
GREEN = "#2e8b57"
GOLD = "#b8860b"
INK = "#1a1a1a"
MUTED = "#555555"
PANEL = "#eef4fb"


def xor(a: int, b: int) -> int:
    return a ^ b


def half_adder(a: int, b: int) -> tuple[int, int]:
    return xor(a, b), a & b


def full_adder(a: int, b: int, cin: int) -> tuple[int, int]:
    p = xor(a, b)
    total = xor(p, cin)
    carry = (a & b) | (p & cin)
    return total, carry


def verify() -> dict:
    half = []
    for a in (0, 1):
        for b in (0, 1):
            s, c = half_adder(a, b)
            assert s == (a + b) % 2
            assert c == (a + b) // 2
            half.append({"A": a, "B": b, "sum": s, "carry": c})

    full = []
    for a in (0, 1):
        for b in (0, 1):
            for cin in (0, 1):
                s, cout = full_adder(a, b, cin)
                assert s == (a + b + cin) % 2
                assert cout == (a + b + cin) // 2
                full.append(
                    {
                        "A": a,
                        "B": b,
                        "Cin": cin,
                        "A_xor_B": xor(a, b),
                        "sum": s,
                        "Cout": cout,
                    }
                )

    return {"half_adder": half, "full_adder": full}


def add_wire(drawing, points, color: str | None = None) -> None:
    for start, end in zip(points, points[1:]):
        line = elm.Line().at(start).to(end)
        if color:
            line = line.color(color)
        drawing += line


def add_arrow(drawing, start, end, color: str | None = None) -> None:
    arrow = elm.Arrow().at(start).to(end)
    if color:
        arrow = arrow.color(color)
    drawing += arrow


def add_dot(drawing, pos, color: str | None = None) -> None:
    dot = elm.Dot().at(pos)
    if color:
        dot = dot.color(color)
    drawing += dot


def add_label(drawing, pos, label: str, loc: str = "center",
              color: str | None = None) -> None:
    text = elm.Label().at(pos).label(label, loc=loc)
    if color:
        text = text.color(color)
    drawing += text


def add_gate(drawing, gate, pos, label: str) -> dict:
    gate = gate.at(pos).fill(PANEL).color(BLUE).label(label, loc="center")
    drawing += gate
    return {key: value for key, value in gate.absanchors.items()}


def save_svg(drawing, name: str) -> Path:
    FIG_ROOT.mkdir(parents=True, exist_ok=True)
    path = FIG_ROOT / name
    drawing.save(str(path))
    print(f"figure  {path.relative_to(ROOT)}")
    return path


def draw_full_adder() -> None:
    with schemdraw.Drawing(show=False) as d:
        x1 = add_gate(d, logic.Xor(), (1.9, 3.75), "XOR 1")
        and1 = add_gate(d, logic.And(), (1.9, 2.20), "AND 1")
        x2 = add_gate(d, logic.Xor(), (4.75, 3.75), "XOR 2")
        and2 = add_gate(d, logic.And(), (4.75, 1.15), "AND 2")
        or1 = add_gate(d, logic.Or(), (7.55, 2.75), "OR")

        # Input labels and A/B paths into XOR 1 and AND 1
        add_label(d, (0.35, 4.05), "A", color=BLUE)
        add_label(d, (0.35, 3.50), "B", color=GREEN)
        add_label(d, (0.35, 0.80), "Cin", color=GOLD)

        add_wire(d, [(0.65, x1["in1"].y), x1["in1"]], BLUE)
        add_wire(d, [(0.65, x1["in2"].y), x1["in2"]], GREEN)
        add_dot(d, (1.15, x1["in1"].y), BLUE)
        add_wire(d, [(1.15, x1["in1"].y), (1.15, and1["in1"].y), and1["in1"]], BLUE)
        add_dot(d, (1.45, x1["in2"].y), GREEN)
        add_wire(d, [(1.45, x1["in2"].y), (1.45, and1["in2"].y), and1["in2"]], GREEN)

        # p = A XOR B: XOR 1 output feeds XOR 2 and AND 2
        p_node_x = 4.20
        add_wire(d, [x1["out"], (p_node_x, x1["out"].y)])
        add_dot(d, (p_node_x, x1["out"].y))
        add_wire(
            d,
            [(p_node_x, x1["out"].y), (p_node_x, x2["in1"].y), x2["in1"]],
        )
        add_wire(
            d,
            [(p_node_x, x1["out"].y), (p_node_x, and2["in1"].y), and2["in1"]],
        )
        add_label(d, (2.95, 4.48), "p = A XOR B")

        # g = A AND B to OR upper input
        add_wire(
            d,
            [and1["out"], (6.95, and1["out"].y), (6.95, or1["in1"].y), or1["in1"]],
        )
        add_label(d, (2.95, 1.55), "g = A AND B")

        # Cin to XOR 2 lower input and AND 2 lower input
        cin_x = 4.45
        add_wire(d, [(0.85, 0.80), (cin_x, 0.80), (cin_x, x2["in2"].y), x2["in2"]], GOLD)
        add_dot(d, (cin_x, and2["in2"].y), GOLD)
        add_wire(d, [(cin_x, and2["in2"].y), and2["in2"]], GOLD)

        # h = p AND Cin to OR lower input
        add_wire(
            d,
            [and2["out"], (7.15, and2["out"].y), (7.15, or1["in2"].y), or1["in2"]],
        )
        add_label(d, (5.15, 0.30), "h = p AND Cin")

        # Outputs
        add_arrow(d, x2["out"], (11.40, x2["out"].y))
        add_label(d, (11.55, x2["out"].y), "S = A XOR B XOR Cin", loc="right")
        add_arrow(d, or1["out"], (11.40, or1["out"].y))
        add_label(d, (11.55, or1["out"].y), "Cout = g OR h", loc="right")

        d.save(str(FIG_ROOT / "full-adder-wiring.svg"))
        print(f"figure  {(FIG_ROOT / 'full-adder-wiring.svg').relative_to(ROOT)}")


def draw_ripple_carry() -> None:
    xs = [1.7, 3.95, 6.20, 8.45]
    box_w = 1.35
    box_h = 1.00
    box_y = 1.55

    with schemdraw.Drawing(show=False) as d:
        add_label(d, (4.8, 3.45), "4-bit ripple-carry adder: four full adders chained by carry")
        for i, x in enumerate(xs):
            box = (
                elm.Rect(corner1=(0, 0), corner2=(box_w, box_h))
                .at((x, box_y))
                .fill(PANEL)
                .color(BLUE)
            )
            d += box
            cx = x + box_w / 2
            cy = box_y + box_h / 2
            add_label(d, (cx, cy + 0.18), f"FA {i}")
            add_label(d, (cx, cy - 0.20), f"A{i}   B{i}")
            add_arrow(d, (cx, box_y + box_h), (cx, box_y + box_h + 0.42))
            add_label(d, (cx, box_y + box_h + 0.54), f"S{i}", color=MUTED)
            if i < 3:
                add_arrow(
                    d,
                    (x + box_w, box_y + 0.23),
                    (xs[i + 1], box_y + 0.23),
                    GOLD,
                )
                add_label(
                    d,
                    ((x + box_w + xs[i + 1]) / 2, box_y + 0.03),
                    f"C{i + 1}",
                    color=GOLD,
                )

        add_arrow(d, (0.35, box_y + 0.23), (xs[0], box_y + 0.23), GOLD)
        add_label(d, (0.30, box_y - 0.20), "C0 = 0", color=GOLD)
        add_arrow(
            d,
            (xs[-1] + box_w, box_y + 0.23),
            (xs[-1] + box_w + 1.05, box_y + 0.23),
        )
        add_label(d, (xs[-1] + box_w + 1.15, box_y + 0.23), "C4", loc="left")

        d.save(str(FIG_ROOT / "ripple-carry-4bit.svg"))
        print(f"figure  {(FIG_ROOT / 'ripple-carry-4bit.svg').relative_to(ROOT)}")


def main() -> None:
    result = verify()
    RESULT_PATH.write_text(json.dumps(result, indent=2))
    print(f"results {RESULT_PATH.relative_to(ROOT)}")
    draw_full_adder()
    draw_ripple_carry()
    print("OK: half-adder and full-adder truth tables verified")


if __name__ == "__main__":
    main()
