# How to check this project

Everything here can be checked against the official text, and most of it by machine. This page
says how, and what cannot be checked that way.

## 1. Get the official text

The source is the Fourteenth Edition of the Constitution published by the Ministry of Law and
Justice (November 2025, as amended up to the 27th Amendment):

```bash
curl -LO https://www.pakp.gov.pk/wp-content/uploads/2024/07/CoP27thA.pdf
```

```bash
shasum -a 256 CoP27thA.pdf
```

The result must be `1a6740ea1af759b4baa5ddf50ef9a242475876eaa5e996f765dff8f0ecd170f1`. If it is
not, the file has changed since we read it, and page numbers may differ.

## 2. Check one quotation by hand

Every quotation in [EXPLAINED.md](EXPLAINED.md) and every row of [FINDINGS.md](FINDINGS.md) gives
the Article, the clause and two page numbers: the PDF page as your viewer counts it, and the
number printed on the page (always 22 less). Open the page and read the words.

The official PDF prints footnote numbers and brackets inside the text, marking amended words; for
example `1[Federal Constitutional Court]`. Our quotations leave those marks out and are otherwise
letter for letter, including the edition's own spelling.

## 3. Check every quotation by machine

The project will not build if any quotation is not in the text. Install Lean (see
[lean-lang.org](https://lean-lang.org/install/)); this project uses the version in `lean-toolchain`:

```bash
lake build
```

`cite name : art239 says "..."` in [Pakistan/Quotes.lean](Pakistan/Quotes.lean) and
[Pakistan/Faults.lean](Pakistan/Faults.lean) is a theorem that those words appear in Article 239;
`absent name : art136 lacks "..."` is a theorem that they appear nowhere in it. Lean's kernel
re-checks each one, so neither the search nor our scripts have to be trusted.

## 4. Check that the text Lean reads is the official text

[Pakistan/Text.lean](Pakistan/Text.lean) holds the words of each Article, extracted from the PDF.
To extract them again yourself and compare (needs `pip install pypdf`):

```bash
python3 -I tools/extract.py CoP27thA.pdf && python3 -I tools/gen_text.py
```

Then look for differences with `git diff Pakistan/Text.lean data/articles.json`; there should be
none. The extractor removes footnotes, side-notes and page headers by their type size and position
on the page, not by the words.

## 5. Check every page citation

```bash
python3 tools/check_citations.py CoP27thA.pdf
```

This confirms the PDF's SHA-256, then checks that every quotation starts on the page we cite.

## 6. Check the outside sources

News reports, commentary and court cases are listed under **Sources** at the end of
[FINDINGS.md](FINDINGS.md) and [EXPLAINED.md](EXPLAINED.md), with their dates and the dates we read
them; [data/sources.json](data/sources.json) holds the same list. Notes say which sources are
unofficial (pakistani.org is a private compilation, and Wikipedia is a secondary source). Web pages
change: if a link breaks, search for the title.

## What a machine cannot check

- **Whether we read each rule correctly.** Lean proves that a finding follows from the rule *as we
  wrote it down*. Each rule in `Pakistan/*.lean` sits next to the words it rests on, so you can
  compare them. Findings marked *Follows from our model* or *Our interpretation* depend on this.
- **Whether a finding matters in law.** Courts may read the text differently, and other laws,
  rulings or practice may fill a gap. None of this has been reviewed by a lawyer.
- **Whether anyone has said it before.** “Nobody found pointing it out” means our searches found
  nothing, not that nobody has.

## Known gaps

- 217 of the 329 Articles are only listed, not modelled ([Coverage.lean](Pakistan/Coverage.lean)).
- The Preamble and the Schedules are not in the checked text.
- We could not read the Supreme Court's website or the National Assembly's copy of the 27th
  Amendment, so a ruling or a correction may exist that we did not see.
- The Federal Constitutional Court's current membership comes from Wikipedia.

If you find a mistake, please open an issue with the Article, the page and what is wrong.
