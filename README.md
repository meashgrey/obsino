<div align="center" name="markdown">

![Obsino](https://socialify.git.ci/AshGreyG/Obsino/image?custom_language=Typst&description=1&font=Source+Code+Pro&language=1&logo=https%3A%2F%2Fraw.githubusercontent.com%2FNixOS%2Fnixos-artwork%2F9d2cdedd73d64a068214482902adea3d02783ba8%2Flogo%2Fnix-snowflake-colours.svg&name=1&owner=1&pattern=Charlie+Brown&theme=Dark)

[![Typst](https://img.shields.io/badge/Typst-239DAD?logo=typst&logoColor=fff)](https://typst.app/)
[![Nix](https://img.shields.io/badge/Nix-5277C3?logo=nixos&logoColor=fff)](https://nixos.org/)
[![MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

</div>

![Rule](https://cdn.jsdelivr.net/gh/andreasbm/readme/assets/lines/rainbow.png)

## ✨ Features

**Obsino** is a digital knowledge tree — a personal knowledge base organized by
academic discipline. Knowledge is written directly as standalone
**inquiry-based learning articles in [Typst](https://typst.app/)**.

Domain branches remain separate:

| Branch            | Fields                                                       |
| ----------------- | ------------------------------------------------------------ |
| `formal-science/` | mathematics, computer science, algorithms, cryptography      |
| `natural-science/` | physics, biology, chemistry                                  |
| `healthcare/`     | pharmacy, pharmaceutics, pharmaceutical analysis             |
| `engineering/`    | computer engineering, AI, security, software verification     |

## 🌱 Leaf-node structure

Each **topic** and **object** lives as one leaf folder:

```text
<domain>/<field>/<branch>/<object-slug>/
├── article.typ   # inquiry-based learning article
├── src/          # source code, models, scripts, data
└── report/       # inquiry reports and generated outputs
```

- One topic and one object per leaf; folder names use hyphen-case.
- `article.typ` is a standalone Typst document organized around an inquiry
  cycle: essential question → prior knowledge → observation → hypothesis →
  investigation → explanation → evaluation → reflection → sources.
- `src/` holds the repository-local code or data used in the inquiry.
- `report/` holds written reports and generated results.
- The root `.templates/` folder contains the leaf skeleton, article template,
  and report template.

Organic chemistry is the first migrated branch:
`natural-science/chemistry/organic/`. It has no object leaves yet; copy
`.templates/` into that branch when the first object is added.

## ❄️ Build

```bash
nix develop
typst compile natural-science/chemistry/organic/<object-slug>/article.typ
typst compile natural-science/chemistry/organic/<object-slug>/report/report.typ
```

Format a Typst source file:

```bash
typstyle -i natural-science/chemistry/organic/<object-slug>/article.typ
```

## ♻️ Authoring

1. Copy `.templates/` to a new leaf folder under the relevant domain branch.
2. Replace the prompts in `article.typ` with a real inquiry.
3. Put code and data in `src/`, reports in `report/`.
4. Compile and format with the commands above.

#### 📝 License

Copyright © 2026 [AshGrey](https://github.com/AshGreyG). <br />
This project is [MIT](LICENSE) licensed.
