# Japanese

Domain branch for Japanese language learning at `language/japanese/`.

## Structure

```text
language/japanese/
├── grammar/
│   ├── writing-system/
│   ├── particles/
│   ├── verb-conjugation/
│   ├── adjectives/
│   ├── sentence-patterns/
│   └── keigo/
└── vocabulary/
    ├── keywords.yaml
    ├── vocabularies/
    │   ├── katakana.yaml
    │   ├── family.yaml
    │   ├── numbers.yaml
    │   ├── verbs.yaml
    │   ├── adjectives.yaml
    │   ├── nouns.yaml
    │   └── adverbs.yaml
    └── report/
        └── vocabulary-report.typ
```

## Grammar reports

Each grammar domain has its own report leaf:

- `grammar/writing-system/report/writing-system-report.typ` - kana, dakuon,
  handakuon, sokuon, chōon, yōon, and pitch accent.
- `grammar/particles/report/particles-report.typ` - case particles, topic/subject,
  listing, reason, comparison, quotation.
- `grammar/verb-conjugation/report/verb-conjugation-report.typ` - verb classes,
  masu/te/ta/nai forms, potential and derived forms.
- `grammar/adjectives/report/adjectives-report.typ` - i-adjectives and
  na-adjectives, comparison, adjective-to-verb patterns.
- `grammar/sentence-patterns/report/sentence-patterns-report.typ` - ongoing
  action, requests, desire, ability, giving/receiving, conjecture.
- `grammar/keigo/report/keigo-report.typ` - respectful, humble, polite language.

## Vocabulary YAML editing

Vocabulary is manually managed in `vocabulary/vocabularies/*.yaml`. Edit a YAML
file to add, remove, or correct words, then compile the vocabulary report:

```bash
cd language/japanese/vocabulary
typst compile --root . report/vocabulary-report.typ
```

Each YAML file uses the same shape:

```yaml
title: "File title"
description: "Optional description"
sections:
  - title: "Section title"
    note: "Optional note"
    columns:
      - key: "word"
        label: "Word"
      - key: "meaning"
        label: "Meaning"
    rows:
      - word: "例"
        meaning: "example"
```

To add a new vocabulary YAML file, place it in `vocabularies/` and append its
filename to `data-files` near the top of
`vocabulary/report/vocabulary-report.typ`.
