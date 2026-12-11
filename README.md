# The Constitution of Pakistan in Lean 4

**New here?** [EXPLAINED.md](EXPLAINED.md) shows eight findings in plain language, one picture each.
Every quotation cites its Article, clause and page in the official text; [VERIFY.md](VERIFY.md) says how to check it all.

A partial formalization of the Constitution of the Islamic Republic of Pakistan, 1973, as
amended through the **Twenty-seventh Amendment** (November 2025). Core Lean only; no Mathlib.

```
lake build
```

Source: [official Fourteenth Edition](https://www.pakp.gov.pk/wp-content/uploads/2024/07/CoP27thA.pdf),
Ministry of Law and Justice, November 2025.

| File | Subject |
|---|---|
| `Basic` | Provinces, seats, voting thresholds |
| `Rights` | Fundamental Rights, detention, rights in an emergency |
| `Offices` | Eligibility, cabinets, removal, immunity |
| `Legislation` | How a Bill becomes law; Ordinances |
| `Federation` | Federal and provincial powers; the councils |
| `Judiciary` | Courts, precedent, appointments |
| `Elections` | Timing, the presidential count, committees |
| `Emergency` | Part X |
| `Amendment` | Part XI |
| `Islamic` | Part IX and the Federal Shariat Court |
| `Text`, `Quotes` | The official text, and the words each rule rests on |
| `Faults` | Broken references, mismatched twin rules, clashing definitions |
| `Findings` | Every finding, graded ([list](FINDINGS.md)) |
| `Coverage` | Every Article, and how far it is modelled |

## What the proofs mean

A theorem here shows what follows from **this model** of the text. Lean checks the reasoning.
It cannot check that the model reads the text correctly: that is a legal judgment, and court
decisions are not modelled. This is not legal advice.

- Undefined phrases ("Injunctions of Islam", "ameen", "reasonable restriction") are left as
  arbitrary propositions.
- Most Articles are only listed, not modelled. See `Coverage`.

## Checked quotations

`cite name : art239 says "..."` compiles only if those words are in Article 239, letter for letter.
`absent name : art136 lacks "..."` compiles only if they are nowhere in it. Articles only: the
Preamble and Schedules are not included.

A quotation shows the words exist. It does not show that the rule beside it reads them correctly.
The text was extracted from the PDF by `tools/extract.py`, which records the PDF's SHA-256.

## Rebuilding the generated files

```
python3 tools/extract.py CoP27thA.pdf   # needs pypdf
python3 tools/gen_text.py
python3 tools/gen_quotes.py             # from data/quotes.tsv
python3 tools/gen_coverage.py
python3 tools/gen_findings.py
python3 tools/gen_figures.py           # figures/*.svg and EXPLAINED.md
python3 tools/scan.py                   # fault candidates, for a person to check
python3 tools/check_citations.py CoP27thA.pdf   # every page citation, against the PDF
```

## Licence

Code and proofs: Apache 2.0 ([LICENSE](LICENSE)). Writing and figures: CC BY 4.0. The text of the
Constitution is the Government of Pakistan's and is not covered. Details in [NOTICE](NOTICE).

## Credit

The quotation checker in `Pakistan/Kernel` is adapted from
[Leanvidhan](https://github.com/Kuberwastaken/leanvidhan) by Kuber Mehta, Apache License 2.0
(see `LICENSES/`).
