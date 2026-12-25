<div align="center" name="markdown">

![Obsino](https://socialify.git.ci/AshGreyG/Obsino/image?custom_language=Typst&description=1&font=Source+Code+Pro&language=1&logo=https%3A%2F%2Fraw.githubusercontent.com%2FNixOS%2Fnixos-artwork%2F9d2cdedd73d64a068214482902adea3d02783ba8%2Flogo%2Fnix-snowflake-colours.svg&name=1&owner=1&pattern=Charlie+Brown&theme=Dark)

[![Typst](https://img.shields.io/badge/Typst-239DAD?logo=typst&logoColor=fff)](https://typst.app/)
[![Nix](https://img.shields.io/badge/Nix-5277C3?logo=nixos&logoColor=fff)](https://nixos.org/)
[![MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

</div>

![Rule](https://cdn.jsdelivr.net/gh/andreasbm/readme/assets/lines/rainbow.png)

## ✨ Features

**Obsino** is a digital knowledge tree - a personal knowledge base organized by
academic discipline. Each topic/object is written as one standalone
**inquiry-based report in [Typst](https://typst.app/)**.

Domain branches remain separate:

| Branch            | Fields                                                       |
| ----------------- | ------------------------------------------------------------ |
| `formal-science/` | mathematics, computer science, algorithms, cryptography      |
| `natural-science/` | physics, biology, chemistry                                  |
| `healthcare/`     | pharmacy, pharmaceutics, pharmaceutical analysis             |
| `engineering/`    | computer engineering, AI, security, software verification     |
| `language/`       | natural languages, grammar, vocabulary, writing systems       |

## 🌱 Leaf-node structure

Each **topic** and **object** lives as one leaf folder with one report:

```text
<domain>/<field>/<branch>/<object-slug>/
├── keywords.yaml                      # queryable title/topic/object/keywords
├── src/                               # source code, models, scripts, data
└── report/                            # one report and its figures
    ├── <object-slug>-report.typ       # the single report, named after the object
    └── figures/                       # local figures
        └── source.yaml                # provenance record for every figure
```

- One topic and one object per leaf; folder and report names use hyphen-case.
- `<object-slug>-report.typ` is the single standalone Typst report, organized
  by essential question, background and hypothesis, investigation and evidence,
  discussion, conclusion, and references.
- `keywords.yaml` holds queryable leaf metadata (`title`, `topic`, `object`,
  `report`, and `keywords`); the report template reads it and renders the keyword
  block.
- `src/` holds repository-local code or data used in the report.
- `report/figures/` holds local figures; `source.yaml` records each image's
  source, DOI, license, and local PDF path.
- The root `.templates/` folder contains the leaf skeleton and report template.

Organic chemistry is the first migrated branch:
`natural-science/chemistry/organic/`. Current object leaves include `sn1-reaction/` and
`sn2-reaction/`, with reports `report/sn1-reaction-report.typ` and
`report/sn2-reaction-report.typ`.

## ❄️ Build

```bash
nix develop
typst compile --root . natural-science/chemistry/organic/<object-slug>/report/<object-slug>-report.typ
```

Format a Typst source file:

```bash
typstyle -i natural-science/chemistry/organic/<object-slug>/report/<object-slug>-report.typ
```

## ♻️ Authoring

1. Copy `.templates/` into a new leaf folder under the relevant domain branch.
2. Rename `report/report.typ` to `report/<object-slug>-report.typ`.
3. Fill `keywords.yaml` with the leaf title, topic, object, report path, and
   queryable keywords.
4. Replace the prompts with a completed inquiry report.
5. Put code and data in `src/`, figures in `report/figures/`, and record every
   figure source in `report/figures/source.yaml`.
6. Compile and format with the commands above.

#### 📝 License

Copyright © 2026 [AshGrey](https://github.com/AshGreyG). <br />
This project is [MIT](LICENSE) licensed.
