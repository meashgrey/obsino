---
name: organic-notes
description: >-
  Continue the step-by-step organic chemistry study notes in Obsino. Use when
  the user says "继续有机化学", "写下一节笔记", "卤代烃", or asks to add/continue
  organic chemistry concepts in this repository. Reads the progress file at
  ~/Projects/playground/PROGRESS.md, writes CUE entries, updates the handbook
  order, validates, and updates the progress log.
---

# Organic Chemistry Notes

This skill keeps a multi-session study project consistent. The durable state is
`~/Projects/playground/PROGRESS.md`, which is deliberately outside every git
repository; chat history is not state.

## Session start

1. Read `~/Projects/playground/PROGRESS.md` completely.
2. Run `git status --short` and `git log --oneline -5` in the worktree root.
   Do not start from a dirty tree or a behind branch without telling the user.
3. Identify the first unchecked item in the progress file §4. If the user named a
   different topic, follow the user.
4. Read the relevant textbook section. Prefer ferref:
   `ferref show clayden2012organicchemistry`. Extract pages with
   `pdftotext -f <first> -l <last> ~/.ferref/books/2nd-organic-chemistry-clayden.pdf -`.
   For scanned pages, render with `pdftoppm` and read the images.

## Writing one entry

1. Choose the category:
   - `concept/` — definitions, models, classes of compounds, mechanisms
   - `principle/` — named reactions, preparations, methods
   - `specific/` — a concrete case study
   - `phenomenon/` — an observed effect
2. Create `natural-science/chemistry/organic/<category>/<hyphen-case>.cue`:

```cue
package <category>

<underscore_case>: {
  content: """
    First paragraph: what it is and why it matters.

    === Section

    Explanation with inline Typst math where useful, for example
    $"C"^(delta+)–"X"^(delta-)$.

    #table(
      columns: 3,
      align: (center, center, center),
      [Heading], [Heading], [Heading],
      [Cell], [Cell], [Cell],
    )
  """
  related: ["concept/leaving-group", "principle/finkelstein-reaction"]
}
```

3. Conventions:
   - English prose, with a Chinese gloss for the key term on first use, e.g.
     `alkyl halide (卤代烃)`.
   - Element symbols upright in math; no italicized chemistry.
   - Prefer `@preview/michem` structures or figures already registered in
     `pictures.yaml`. Never invent a `figures://` label.
   - Keep `related` paths real and within this module.
   - Keep every physical line within 80 columns. `make format` enforces this;
     only single unbreakable tokens such as image URLs may exceed it.
4. Insert the file name (without `.cue`) into the matching `order` list in
   `natural-science/chemistry/organic/resource.yaml`. The order follows the
   study path, not alphabetical order.

## Format

Run the formatter after writing or editing any CUE file. It applies the
project's `cue fmt` wrapper and then reflows Typst payloads to 80 columns:

```bash
cd natural-science/chemistry/organic
nix develop ../.. -c make format
```

`make format-check` reports files that still need work without writing them.
Run the two steps in this order; running only one lets the other revert it.

## Validate

```bash
cd natural-science/chemistry/organic
nix develop ../.. -c make format
nix develop ../.. -c bash -lc \
  'cue export natural-science.chemistry.organic/concept --out yaml >/dev/null'
nix develop ../.. -c make package-export \
  PACKAGE=natural-science.chemistry.organic DIR=concept TARGET=<underscore_case>
```

Repeat the export for `principle` when needed. Fix errors before committing.

## Session end

1. Update `~/Projects/playground/PROGRESS.md`:
   - tick completed items in §4;
   - add new items if the reading revealed gaps;
   - append a dated bullet to §6 with what changed and the exact next step.
2. Stage only the files you touched. Commit with the project convention:

```bash
git add natural-science/chemistry/organic
git commit -m ":test_tube: concept(organic): add alkyl halide overview"
```

3. Do **not** push, open a PR, or modify other worktrees unless asked.
4. Reply to the user with: files added, validation result, and the next item.

## Guardrails

- One session should finish at most 3–5 entries. Stop and update the log rather
  than producing low-quality bulk content.
- Never delete or overwrite uncommitted user work. If the tree is dirty, ask.
- Do not invent figures, page numbers, or citations.
- If the source is ambiguous, write the uncertainty in the progress file instead
  of presenting a guess as fact.
- Never stage or commit the progress file; it lives outside the repository.
