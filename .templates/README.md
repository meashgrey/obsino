# Obsino Templates

`templates/` defines the leaf-node layout for an inquiry-based learning
article. Every **topic/object** lives in its own leaf folder:

```text
<domain>/<field>/<branch>/<object-slug>/
├── article.typ   # inquiry-based learning article (entry point)
├── src/          # source code, models, scripts, or data used in the inquiry
└── report/       # inquiry reports and generated report outputs
```

## Layout

- **Topic** is the theoretical subject (for example, organic chemistry
  stereochemistry).
- **Object** is the concrete thing being investigated inside that topic (for
  example, a molecule, reaction, mechanism, or phenomenon). One topic and one
  object per leaf folder.
- `article.typ` is a standalone Typst article following the inquiry cycle:
  essential question, prior knowledge, observation, hypothesis, investigation,
  explanation, evaluation, reflection, and sources. Both templates use the ACM
  conference type family: Libertinus Serif for body text, Libertinus Sans for
  headings, Libertinus Mono for code, and Libertinus Math for mathematics.
- The article template includes a rendering test built from the AlphaFold
  frame-aligned point error (FAPE) objective; replace it when authoring.
- `src/` holds runnable or reproducible code and data that support the inquiry.
- `report/` holds written inquiry reports and generated results.

## Creating a leaf

1. Copy this template folder into the domain branch:

   ```bash
   cp -r .templates natural-science/chemistry/organic/<object-slug>
   ```

2. Edit `article.typ` and replace every prompt with real inquiry content.
3. Add code or data under `src/` and reports under `report/`.
4. Compile from the leaf folder with `typst compile article.typ`.

Keep the folder name in hyphen-case. Do not create a leaf without an object to
investigate.
