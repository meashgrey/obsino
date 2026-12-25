---
name: place-concept
description: Help place a new topic or object from a paper, book, or research into the Obsino knowledge tree as an inquiry-based leaf node.
---

# Place a New Object

Use this skill when the user has a topic or object from a paper, book, or
research and is unsure where it belongs in Obsino. By default, classify the
material and identify the correct domain branch and leaf folder. Only create or
edit files when the user explicitly asks to scaffold, create, add, or write the
article.

## Workflow

### 1. Understand the object

Ask for a brief description or source if it has not been provided. Identify the
concrete object of inquiry and the essential question the article should answer.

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
**hyphen-case** folder names. The branch already exists for organic chemistry:
`natural-science/chemistry/organic/`. If no appropriate branch exists, ask
whether to create one under the matching domain.

One topic and one object belong in each leaf:

```text
<domain>/<field>/<branch>/<object-slug>/
├── article.typ
├── src/
└── report/
```

### 4. Report the placement

Unless explicitly asked to create files, stop after reporting:

- the domain branch;
- the proposed leaf folder name;
- the essential question that will anchor the inquiry;
- possible links to related objects/articles;
- where supporting code belongs (`src/`) and reports belong (`report/`).

### 5. Scaffold when requested

Copy the repository-level `.templates/` folder to the new leaf folder:

- `article.typ` starts from the inquiry-based template; fill every section with
  real content rather than leaving prompts;
- put reproducible code, models, scripts, or data in `src/`;
- put written reports or generated outputs in `report/`.

Use Typst directly. Do not create CUE files, Makefile entries, resource ordering
files, or GitHub workflows.
