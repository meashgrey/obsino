# Obsino Templates

`.templates/` defines the leaf-node layout for an inquiry-based report. Every
**topic/object** lives in its own leaf folder with one report:

```text
<domain>/<field>/<branch>/<object-slug>/
├── keywords.yaml                      # queryable title/topic/object/keywords
├── src/                               # source code, models, scripts, or data
└── report/                            # one inquiry report and its figures
    ├── <object-slug>-report.typ       # the single report for this leaf
    └── figures/                       # local figures with sources recorded
```

## Layout

- **Topic** is the theoretical subject (for example, organic chemistry
  stereochemistry).
- **Object** is the concrete thing being investigated inside that topic (for
  example, a molecule, reaction, mechanism, or phenomenon). One topic and one
  object per leaf folder.
- `report/<object-slug>-report.typ` is the single standalone Typst report. It
  is named after the leaf object rather than a generic `report.typ`. The report
  template uses the ACM conference type family: Libertinus Serif for body text,
  Libertinus Sans for headings, Cascadia Code for code, and Libertinus Math
  for mathematics.
- `keywords.yaml` holds queryable metadata: `title`, `topic`, `object`,
  `report`, and a `keywords` list. The report template reads it to set the title
  and render the keyword block.
- `src/` holds runnable or reproducible code and data that support the report.
- `report/figures/` holds local figures. Record the source, DOI, and license
  for each image in `report/figures/source.yaml` and cite it in the figure
  caption.
- Use one report per leaf; do not add a separate article or duplicate draft.

## Creating a leaf

1. Copy the template folders into the domain branch:

   ```bash
   mkdir -p natural-science/chemistry/organic/<object-slug>/report/figures
   cp -r .templates/src natural-science/chemistry/organic/<object-slug>/
   cp .templates/keywords.yaml natural-science/chemistry/organic/<object-slug>/
   cp .templates/report/report.typ \
     natural-science/chemistry/organic/<object-slug>/report/<object-slug>-report.typ
   ```

2. Fill `keywords.yaml` with the leaf title, topic, object, report path, and
   queryable keywords.
3. Replace the prompts in `<object-slug>-report.typ` with the completed report.
4. Add code or data under `src/` and figures under `report/figures/`.
5. Compile from the leaf folder:

   ```bash
   typst compile --root . report/<object-slug>-report.typ
   ```

Keep the folder and file names in hyphen-case. Do not create a leaf without an
object to investigate.
