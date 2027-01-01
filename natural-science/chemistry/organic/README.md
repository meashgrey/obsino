# Organic Chemistry

Domain branch: `natural-science/chemistry/organic`.

Objects are added as leaf folders here, each with `src/` and one report under
`report/`:

```text
natural-science/chemistry/organic/<object-slug>/
├── src/
└── report/
    ├── <object-slug>-report.typ
    └── figures/
        └── source.yaml
```

Current objects are `sn1-reaction/`, `sn2-reaction/`, `e1-reaction/`,
`e2-reaction/`, `organic-mass-spectrometry/`,
`organic-infrared-spectroscopy/`, and `proton-nmr-spectroscopy/`, with reports
`report/sn1-reaction-report.typ`, `report/sn2-reaction-report.typ`,
`report/e1-reaction-report.typ`, `report/e2-reaction-report.typ`,
`report/organic-mass-spectrometry-report.typ`,
`report/organic-infrared-spectroscopy-report.typ`, and
`report/proton-nmr-spectroscopy-report.typ`.

Report figures must be SVG files; raster images (PNG, JPEG, WebP, GIF, BMP,
TIFF) are not permitted in this branch. Prefer hand-authored or generated SVG
diagrams over screenshots of external figures.

Start from the repository-level `.templates/` folder.
