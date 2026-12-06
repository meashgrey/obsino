"""Reflow Typst payloads inside CUE files so every line fits within 80 columns.

Only the `content`, `figure_part_*` and `code_part_*` multiline literals are
touched; the surrounding CUE syntax is left to `format-cue.py`. Literal bodies
are dedented, wrapped by `typstyle --wrap-text` at 76 columns, then re-indented
by four spaces, which keeps each physical line at 80 columns or fewer. A line
that cannot be wrapped because it is a single token, such as an image URL or an
asset path, is left long on purpose.

Every rewrite is guarded. Whitespace and commas are ignored when comparing the
body before and after, because `typstyle` may split a `#figure(...)` argument
list and add trailing commas. If the remaining text differs, the file is left
untouched and reported. Run `format-cue.py` before this script so the closing
delimiter indent matches the project convention:

    python3 .scripts/format-cue.py <files>
    python3 .scripts/reflow-cue.py <files>
    python3 .scripts/format-cue.py --check <files>

`make format` runs that sequence over every Git-tracked CUE file.
"""

import argparse
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent

# Multiline literals open as `content: """`, `figure_part_x: """`, or with
# hashes for raw strings. The closing delimiter is `"""` followed by the same
# number of hashes.
FIELD = re.compile(
    r'^(?P<indent>\s*)(?P<name>content|figure_part_\w+|code_part_\w+):'
    r'\s*(?P<hashes>#*)"""[ \t]*$'
)
BODY_INDENT = "    "
WRAP_WIDTH = "76"


def normalized(text):
    """Collapse whitespace and drop commas so typstyle-only edits compare equal."""
    return re.sub(r"[\s,]+", "", text)


def reflow(body):
    """Dedent, wrap and re-indent one literal body, or return None on failure."""
    dedented = []
    for line in body:
        if line.startswith(BODY_INDENT):
            dedented.append(line[len(BODY_INDENT):])
        elif not line.strip():
            dedented.append("")
        else:
            return None
    source = "\n".join(dedented).strip("\n") + "\n"
    result = subprocess.run(
        ["typstyle", "--wrap-text", "--line-width", WRAP_WIDTH],
        input=source,
        text=True,
        capture_output=True,
    )
    if result.returncode != 0:
        return None
    formatted = result.stdout.rstrip("\n")
    return [
        BODY_INDENT + line if line.strip() else ""
        for line in formatted.split("\n")
    ]


def process(path, check):
    """Return (changed, skipped_names) for one CUE file."""
    lines = path.read_text(encoding="utf-8").split("\n")
    output = []
    changed = False
    skipped = []
    index = 0
    while index < len(lines):
        line = lines[index]
        match = FIELD.match(line)
        output.append(line)
        index += 1
        if not match:
            continue
        closing = '"""' + match.group("hashes")
        body = []
        while index < len(lines):
            candidate = lines[index]
            index += 1
            if candidate.strip().startswith(closing):
                break
            body.append(candidate)
        else:
            raise ValueError(f"{path}: unclosed multiline literal")
        updated = reflow(body)
        if updated is None or normalized("\n".join(updated)) != normalized(
            "\n".join(body)
        ):
            skipped.append(match.group("name"))
            output.extend(body)
        else:
            if updated != body:
                changed = True
            output.extend(updated)
        output.append(candidate)
    if changed and not check:
        path.write_text("\n".join(output), encoding="utf-8")
    return changed, skipped


def default_files():
    """Every Git-tracked CUE file in the repository."""
    tracked = subprocess.check_output(
        ["git", "ls-files", "-z", "--", "*.cue"], cwd=ROOT
    )
    return [ROOT / pathlib.Path(name.decode()) for name in tracked.split(b"\0") if name]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="report files that need reflow")
    parser.add_argument("files", nargs="*", type=pathlib.Path, help="default: Git-tracked .cue files")
    args = parser.parse_args()

    files = args.files or default_files()
    dirty = []
    for path in files:
        try:
            changed, skipped = process(path, args.check)
        except (OSError, ValueError) as error:
            print(f"{path}: {error}", file=sys.stderr)
            return 1
        if skipped:
            print(f"{path}: kept {', '.join(skipped)} (reflow would change text)", file=sys.stderr)
        if changed:
            dirty.append(path)
    for path in dirty:
        print(path.relative_to(ROOT) if path.is_relative_to(ROOT) else path)
    return int(args.check and bool(dirty))


if __name__ == "__main__":
    sys.exit(main())
