# AGENTS.md

Guidance for agents working in the Obsino repository.

## Project overview

Obsino is a digital knowledge tree organized by academic discipline. Knowledge
is authored as standalone **inquiry-based learning articles in Typst**, not as
CUE modules.

Top-level domain branches remain:

- `formal-science/` — mathematics, computer science, cryptography, algorithms
- `natural-science/` — physics, biology, chemistry
- `healthcare/` — pharmacy, pharmaceutics, pharmacokinetics
- `engineering/` — computer engineering, AI, security, software verification

The first migrated branch is organic chemistry at
`natural-science/chemistry/organic/`. It currently has no object leaf nodes;
the reusable leaf skeleton lives in `.templates/`.

## Leaf-node layout

One topic and one object form one leaf folder:

```text
<domain>/<field>/<branch>/<object-slug>/
├── article.typ   # inquiry-based learning article
├── src/          # source code, models, scripts, data used by the inquiry
└── report/       # inquiry reports and generated outputs
```

- Folder names use **hyphen-case**.
- Copy `.templates/` as the starting point for a new leaf.
- `article.typ` follows the inquiry cycle: essential question, prior knowledge,
  observation, hypothesis, investigation, explanation, evaluation, reflection,
  and sources.
- `src/` contains the reproducible code or data; `report/` contains reports.
- Use Typst directly. Do not add CUE files, Makefiles, GitHub workflows, or the
  old `.pipeline`/`.scripts`/`.lib` build system.

## Commands

```bash
nix develop
typst compile natural-science/chemistry/organic/<object-slug>/article.typ
typst compile natural-science/chemistry/organic/<object-slug>/report/report.typ
typstyle -i natural-science/chemistry/organic/<object-slug>/article.typ
```

## Writing conventions

- Write the article as an inquiry: start from a question or phenomenon, make a
  hypothesis, investigate evidence, explain, then evaluate and reflect.
- Use English prose with a Chinese gloss for key terms on first use when useful.
- Keep element symbols upright in chemistry math, e.g. `$"C"^(delta+)-"X"^(delta-)$`.
- Prefer concrete checks, calculations, or runnable code to unsupported claims.
- Keep related code in the same leaf's `src/` and reports in its `report/`.
- Do not invent citations, data, or figures.
