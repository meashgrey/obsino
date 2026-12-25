# AGENTS.md

Guidance for agents working in the Obsino repository.

## Project overview

Obsino is a digital knowledge tree organized by academic discipline. Each
topic/object is documented as a single standalone **inquiry-based report in
Typst**, not as CUE modules.

Top-level domain branches remain:

- `formal-science/` - mathematics, computer science, cryptography, algorithms
- `natural-science/` - physics, biology, chemistry
- `healthcare/` - pharmacy, pharmaceutics, pharmacokinetics
- `engineering/` - computer engineering, AI, security, software verification
- `language/` - natural languages, grammar, vocabulary, writing systems

The first migrated branch is organic chemistry at
`natural-science/chemistry/organic/`. The reusable leaf skeleton lives in
`.templates/`.

## Leaf-node layout

One topic and one object form one leaf folder containing one report:

```text
<domain>/<field>/<branch>/<object-slug>/
├── keywords.yaml                      # queryable title/topic/object/keywords
├── src/                               # source code, models, scripts, data
└── report/                            # one report and its figures
    ├── <object-slug>-report.typ       # the single report, named after the object
    └── figures/                       # local figures
        └── source.yaml                # provenance record for every figure
```

- Folder and report names use **hyphen-case**.
- Copy `.templates/` as the starting point for a new leaf and rename the report
  template to `<object-slug>-report.typ`.
- Do not add a separate article or duplicate draft; one leaf has one report.
- `report/<object-slug>-report.typ` uses the inquiry structure: essential
  question, background and hypothesis, investigation and evidence, discussion,
  conclusion, and references.
- `keywords.yaml` contains queryable metadata: `title`, `topic`, `object`,
  `report`, and a `keywords` list for searching what each report covers. The
  report template reads this file and renders the keyword block.
- `src/` contains reproducible code or data; `report/figures/` contains local
  figures. Every figure must have an entry in `report/figures/source.yaml` and
  a caption citation with source, DOI, and license.
- Use Typst directly. Do not add CUE files, Makefiles, GitHub workflows, or the
  old `.pipeline`/`.scripts`/`.lib` build system.

## Commands

```bash
nix develop
typst compile --root . natural-science/chemistry/organic/<object-slug>/report/<object-slug>-report.typ
typstyle -i natural-science/chemistry/organic/<object-slug>/report/<object-slug>-report.typ
```

## Writing conventions

- Write the report around evidence and argument: question, hypothesis, evidence,
  discussion, conclusion.
- Use English prose with a Chinese gloss for key terms on first use when useful.
- Keep element symbols upright in chemistry math, e.g. `$"C"^(delta+)-"X"^(delta-)$`.
- Prefer concrete checks, calculations, or runnable code to unsupported claims.
- Keep related code in the same leaf's `src/` and figures in `report/figures/`.
- Do not discuss tool evaluations, personal learning level, or future plans in
  reports.
- Do not invent citations, data, or figures.
