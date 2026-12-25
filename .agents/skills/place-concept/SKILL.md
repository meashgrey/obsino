---
name: place-concept
description: Help place a new topic or object from a paper, book, or research into the Obsino knowledge tree as an inquiry-based report leaf node.
---

# Place a New Object

Use this skill when the user has a topic or object from a paper, book, or
research and is unsure where it belongs in Obsino. By default, classify the
material and identify the correct domain branch and leaf folder. Only create or
edit files when the user explicitly asks to scaffold, create, add, or write the
report.

## Workflow

### 1. Understand the object

Ask for a brief description or source if it has not been provided. Identify the
concrete object of inquiry and the essential question the report should answer.

### 2. Determine the domain branch

Map the object to one of the top-level domain folders:

| Branch            | Covers                                                                             |
| ----------------- | ---------------------------------------------------------------------------------- |
| `formal-science`  | mathematics, logic, CS theory, algorithms, cryptography, formal verification        |
| `natural-science` | physics, biology, chemistry, biochemistry, molecular biology                      |
| `healthcare`      | pharmacy, pharmaceutics, pharmacokinetics, drug delivery                           |
| `engineering`     | applied CS, AI/ML, computer architecture, security, software verification          |

If the object spans domains, ask which angle to focus on.

### 3. Determine the leaf folder

Leaf nodes live as `<domain>/<field>/<branch>/<object-slug>/` with
**hyphen-case** folder names. The existing branch is
`natural-science/chemistry/organic/`. If no appropriate branch exists, ask
whether to create one under the matching domain.

One topic and one object belong in each leaf, with one report only:

```text
<domain>/<field>/<branch>/<object-slug>/
├── keywords.yaml
├── src/
└── report/
    ├── <object-slug>-report.typ
    └── figures/
        └── source.yaml
```

### 4. Report the placement

Unless explicitly asked to create files, stop after reporting:

- the domain branch;
- the proposed leaf folder name and report file
  `<object-slug>-report.typ`;
- the essential question that anchors the inquiry;
- possible links to related reports;
- where supporting code (`src/`) and figures (`report/figures/`) belong.

### 5. Scaffold when requested

Copy the repository-level `.templates/` folder to the new leaf folder:

- rename `report/report.typ` to `report/<object-slug>-report.typ`;
- fill `keywords.yaml` with `title`, `topic`, `object`, `report`, and queryable
  `keywords`;
- fill every section of the report template with substantive content;
- put reproducible code, models, scripts, or data in `src/`;
- store figures in `report/figures/` and record each image's source, DOI,
  license, and local PDF path in `report/figures/source.yaml`.

Use Typst directly. Do not create CUE files, Makefile entries, resource ordering
files, or GitHub workflows.
