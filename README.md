# The Constitution of Pakistan in Lean 4

We wrote parts of Pakistan’s Constitution (as amended through the 27th Amendment, November 2025)
as precise rules in [Lean](https://lean-lang.org), a program that checks proofs, and asked what
follows from them. The result is 24 findings: deadlines that cannot be met, gaps, references that
point at the wrong clause, and rules whose consequences are easy to miss.

Every quotation is checked letter for letter against the
[official text](https://www.pakp.gov.pk/wp-content/uploads/2024/07/CoP27thA.pdf) (Ministry of Law
and Justice, Fourteenth Edition), and cites its Article, clause and page. [VERIFY.md](VERIFY.md)
says how to check everything yourself. None of this has been reviewed by a lawyer, and it is not
legal advice.

## What are these findings saying?

They are not for or against anything. This project takes no political side. Think of it as
proofreading the Constitution with a very strict proofreader: Lean does not care about politics,
only about what the rules say when read exactly, whether they fit together, and what they allow.

The findings are of three kinds.

**1. Drafting mistakes.** The words contradict themselves, or point at the wrong place, usually
left over from an amendment. They are like typos in a contract, and the fix is a change of wording.
- The election rule says to vote *after* the Assembly’s term ends, but to announce the results
  *before* it ends. Both cannot happen.
- A clause on water disputes points to “clause (5)” of another Article, which was renumbered in 2010
  and now means something else.
- One Article misnames the new Federal Constitutional Court.

**2. Gaps.** The text does not say what happens in a situation that can really occur. Gaps matter
because people end up arguing, or going to court, over what the Constitution “really” means.
- If the President neither signs nor returns a Bill, nothing says whether it becomes law. This
  happened in 2023 and caused a dispute.
- If the council that settles disputes between the federal government and the provinces splits
  evenly, nothing breaks the tie.

**3. Powers that are easy to miss.** The rules work as written, but they allow more than most
readers would notice.
- Judges are a minority on the body that picks judges.
- An approved emergency has no time limit.
- A former President cannot face criminal charges for life, even for treason.
- The provinces’ veto over their own borders could itself be removed first.

This third kind is where politics comes in. One person may think such a rule is sensible, another
that it is dangerous. The project does not say which. It shows exactly what the text permits, so
that the argument can be about something precise.

In one sentence: this is what Pakistan’s Constitution says when read exactly, including where it
contradicts itself, where it is silent, and what it quietly allows.

## What we found

Eight of the findings, one picture each. Each links to the full explanation, with the exact words
of the Constitution and the sources.

<!-- findings:start -->
### 1. The election deadline cannot be met

![The election deadline cannot be met](figures/election-deadline.svg)

The Constitution says to hold the election after the Assembly’s term ends, and to announce the results two weeks before it ends. Results cannot come before the vote, so no election can follow both rules. In 2002 a military order changed “preceding” to “following” and left the results rule alone.

*Follows from our model.* [Full explanation, quotations and sources →](EXPLAINED.md#the-election-deadline-cannot-be-met)

### 2. A President can stall a Bill by doing nothing

![A President can stall a Bill by doing nothing](figures/presidential-silence.svg)

Article 75 says what happens if the President signs a Bill or sends it back, but not if the President does neither. Only on the second round does the text turn silence into law. The first time, a President who simply does nothing has broken a duty, but nothing in the text makes the Bill law.

*Follows from our model.* [Full explanation, quotations and sources →](EXPLAINED.md#a-president-can-stall-a-bill-by-doing-nothing)

### 3. Judges are a minority on the body that picks judges

![Judges are a minority on the body that picks judges](figures/judges-outvoted.svg)

Five of the thirteen members who nominate judges to the top courts are judges. Seven votes are enough. The members who usually vote with the government hold five votes, so they need only two of the five judges to nominate anyone.

*Follows from our model.* [Full explanation, quotations and sources →](EXPLAINED.md#judges-are-a-minority-on-the-body-that-picks-judges)

### 4. An approved emergency has no end date

![An approved emergency has no end date](figures/emergency-no-end.svg)

Federal rule over a province under Article 234 ends within six months. An emergency under Article 232, once approved, has no time limit in the text. This is not hypothetical: an emergency was declared in Khyber Pakhtunkhwa on 11 October 2026 and approved by a joint sitting of Parliament on 15 October. The Law Minister said Article 232 sets no fixed maximum.

*Follows from our model.* [Full explanation, quotations and sources →](EXPLAINED.md#an-approved-emergency-has-no-end-date)

### 5. The new constitutional court cannot be balanced at its current size

![The new constitutional court cannot be balanced at its current size](figures/court-size.svg)

The Federal Constitutional Court must have equal numbers of Judges from each Province. With seven Judges, that is impossible. Lean checks every possible size: a balanced court can have 5, 9, 10, 13, 14 or 15 Judges, but never 6, 7, 8, 11 or 12. The court now sits with seven.

*Follows from our model.* [Full explanation, quotations and sources →](EXPLAINED.md#the-new-constitutional-court-cannot-be-balanced-at-its-current-size)

### 6. High treason by a former President could not be prosecuted

![High treason by a former President could not be prosecuted](figures/immunity-and-treason.svg)

Since 2025, a President cannot face criminal proceedings for life, and the treason article makes no exception. Article 6 makes subverting the Constitution high treason, but it does not override Article 248. Musharraf was convicted in 2019, when immunity still ended with the term.

*Our interpretation.* [Full explanation, quotations and sources →](EXPLAINED.md#high-treason-by-a-former-president-could-not-be-prosecuted)

### 7. The provinces’ veto over their borders could be removed first

![The provinces’ veto over their borders could be removed first](figures/border-veto.svg)

A province must agree before its borders change. But the clause that says so could itself be repealed without asking any province. A second amendment could then redraw a border with no provincial vote. Since 2025, Article 239(5) says no court may question any amendment.

*Our interpretation.* [Full explanation, quotations and sources →](EXPLAINED.md#the-provinces-veto-over-their-borders-could-be-removed-first)

### 8. An emergency lifts free speech but not the right to information

![An emergency lifts free speech but not the right to information](figures/right-to-information.svg)

Article 233 lists the rights that stop limiting the State in an emergency. The right to information, added in 2010, is not on the list. Article 19A, the right to information, was added in 2010 and the list was never updated. So in an emergency you can be silenced, but you keep the right to ask for public information.

*In the text.* [Full explanation, quotations and sources →](EXPLAINED.md#an-emergency-lifts-free-speech-but-not-the-right-to-information)
<!-- findings:end -->

## All 24 findings

Each finding is labelled by how sure we are:

- **In the text**: the words of the Constitution show it directly.
- **Follows from our model**: Lean proves it of the rule as we wrote it down from the text.
- **Our interpretation**: it depends on reading unclear words one particular way.

<!-- all:start -->
| Finding | How sure |
|---|---|
| Water decisions point to a clause about procedure | In the text |
| The Supreme Court's seat depends on a clause that does not exist | In the text |
| Article 271 points at Article 51(2A), which is gone | In the text |
| A resigned Prime Minister cannot dissolve the assembly; for a Chief Minister the text is silent | In the text |
| A Prime Minister is shielded from no-confidence during the budget; a Chief Minister is not | In the text |
| Votes on account last four months federally, three in a province | In the text |
| Split service as a High Court Judge counts for the Supreme Court; the Federal Constitutional Court rule omits those words | In the text |
| An emergency lifts free speech, but does not list the right to information | In the text |
| Two definitions of “technocrat”: 20 years of experience or 15 | In the text |
| Article 62 calls two of its qualifications “disqualifications” | In the text |
| The clause on removing Judges misnames the Federal Constitutional Court | In the text |
| Elections must follow the term's end, with results due before it | Follows from our model |
| If the President ignores a Bill the first time, nothing makes it law | Follows from our model |
| The non-judges on the Judicial Commission can outvote all its judges | Follows from our model |
| An approved Article 232 emergency has no end date | Follows from our model |
| Security detention has no maximum length if the Review Board keeps approving | Follows from our model |
| The National Assembly can remove a President with no senator's support | Follows from our model |
| The Council of Common Interests can deadlock | Follows from our model |
| A balanced Federal Constitutional Court cannot have 6, 7, 8, 11 or 12 Judges | Follows from our model |
| Parliament could remove the provinces' border veto, then redraw borders | Our interpretation |
| A non-Muslim senator aged 30 could act as President but not be elected | Our interpretation |
| High treason by a former President could not be prosecuted | Our interpretation |
| A five-star officer is harder to remove than the Prime Minister | Our interpretation |
| Acting constitutional judges are appointed under a clause with no procedure | Our interpretation |
<!-- all:end -->

The full list, with where each finding rests in the text, caveats and sources:
[FINDINGS.md](FINDINGS.md).

## For technical readers

Core Lean 4 only; no Mathlib. To check every proof and every quotation:

```
lake build
```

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
