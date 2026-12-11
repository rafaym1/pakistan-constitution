"""The register of findings -> Pakistan/Findings.lean and FINDINGS.md"""
import sys
sys.path.insert(0, __import__("os").path.dirname(__file__))
import cite
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
F = 'Fault.'; Q = 'Quote.'
# title, grade, quotes, proofs, caveat
R = [
 ("Elections must follow the term's end, with results due before it", 'model', 'Quote.a224_1 Quote.a224_2', 'art224_1_unsatisfiable', 'Small in practice: under Article 254 a missed deadline alone does not invalidate an act.'),
 ("If the President ignores a Bill the first time, nothing makes it law", 'model', 'Quote.a75_1 Quote.a75_2', 'silence_on_first_presentation', 'The President is still bound to act within ten days. Lawyers disagree: some say silence counts as assent.'),
 ("The non-judges on the Judicial Commission can outvote all its judges", 'model', 'Quote.a175A_1 Quote.a175A_3', 'judges_not_needed_for_appointment', 'Assumes every seat is filled. For the apex courts it takes seven of the eight non-judges, so at least one opposition member must agree.'),
 ("An approved Article 232 emergency has no end date", 'model', 'Quote.a232_2 Quote.a232_3', 'emergency_has_no_sunset governors_rule_bounded', 'The approval steps are modelled as one, and a dissolved National Assembly (232(8)) is not modelled. Parliament can still end it by a majority vote.'),
 ("Security detention has no maximum length if the Review Board keeps approving", 'model', 'Quote.a10_2 Quote.a10_3 Quote.a10_4 Quote.a10_5', 'security_detention_unbounded', 'Only for the security and anti-national cases the proviso lists.'),
 ("The National Assembly can remove a President with no senator's support", 'model', 'Quote.a47_1 Quote.a51_1 Quote.a59_1', 'na_alone_can_remove_president', 'Assumes 288 of its 336 members agree.'),
 ("The Council of Common Interests can deadlock", 'model', 'Quote.a153_1 Quote.a154_1', 'cci_deadlock', 'Assumes full attendance, voting by side.'),
 ("A balanced Federal Constitutional Court cannot have 6, 7, 8, 11 or 12 Judges", 'model', 'Quote.a175B_1 Quote.a175B_2', 'fcc_impossible_sizes', 'The second proviso lets an unbalanced court function, and the court sits with seven Judges now.'),
 ("Parliament could remove the provinces' border veto, then redraw borders", 'reading', 'Quote.a239_2 Quote.a239_3 Quote.a239_4', 'safeguard_is_self_removable boundaries_protected', 'Assumes repealing the veto does not itself "have the effect" of altering limits. A court could also hold federalism to be a feature no amendment may destroy, as some judges suggested in 2015.'),
 ("A non-Muslim senator aged 30 could act as President but not be elected", 'reading', 'Quote.a41_1 Quote.a49_1 Quote.a62_2', 'acting_president_gap', "The President's oath declares its maker a Muslim, and an acting President may have to take it. A 2024 journal article makes the same point."),
 ("High treason by a former President could not be prosecuted", 'reading', 'Quote.a6_1 Quote.a248_1 Quote.a248_2', 'treason_unprosecutable', 'Assumes no exception for treason. The bar lifts while holding a later public office.'),
 ("A five-star officer is harder to remove than the Prime Minister", 'reading', 'Quote.a243_1 Quote.a47_1 Quote.a95_3', 'fiveStar_harder_to_remove_than_pm', 'Assumes "the manner provided under Article 47" includes its two-thirds vote.'),
 ("Water decisions point to a clause about procedure", 'text', 'Fault.water_points_at Fault.what_is_there Fault.what_was_meant', '', 'Before 2010 clause (5) was the appeal to Parliament, so the reference was probably not updated.'),
 ("Acting constitutional judges are appointed under a clause with no procedure", 'reading', 'Fault.acting_judge_points_at Fault.acting_judge_mirror Fault.what_175A_1_says', '', 'The clause may be meant to point at the whole Article.'),
 ("The Supreme Court's seat depends on a clause that does not exist", 'text', 'Fault.seat_points_at Fault.seat_no_clause_3', '', 'Clause (3), on a temporary seat, was removed in 2025 and the reference left.'),
 ("Article 271 points at Article 51(2A), which is gone", 'text', 'Fault.first_assembly_points_at Fault.no_clause_2A', '', 'Only mattered for the first National Assembly.'),
 ("A resigned Prime Minister cannot dissolve the assembly; for a Chief Minister the text is silent", 'text', 'Fault.pm_resigned Fault.cm_resigned', 'resigned_asymmetry', ''),
 ("A Prime Minister is shielded from no-confidence during the budget; a Chief Minister is not", 'text', 'Fault.budget_shield Fault.no_budget_shield', '', 'The provinces had the same shield until 1985.'),
 ("Votes on account last four months federally, three in a province", 'text', 'Fault.four_months Fault.three_months', '', 'Could be deliberate.'),
 ("Split service as a High Court Judge counts for the Supreme Court; the Federal Constitutional Court rule omits those words", 'text', 'Fault.sc_aggregate Fault.fcc_period Fault.fcc_no_aggregate', '', 'Could be deliberate.'),
 ("An emergency lifts free speech, but does not list the right to information", 'text', 'Fault.speech_listed Fault.information_unlisted', 'information_outlasts_speech', 'Article 19A was added in 2010, after the list was written. An Order under 233(2) could still suspend enforcement.'),
 ("Two definitions of “technocrat”: 20 years of experience or 15", 'text', 'Fault.technocrat_213 Fault.technocrat_260', '', 'The 20-year rule dates from 2016, the 15-year one from 2025. The general definition yields where the context requires.'),
 ("Article 62 calls two of its qualifications “disqualifications”", 'text', 'Fault.qualifications Fault.called_disqualifications', '', ''),
 ("The clause on removing Judges misnames the Federal Constitutional Court", 'text', 'Fault.misnamed', '', 'The same name is in the table of contents. The official gazette text could not be read to rule out a misprint.'),
]
o = ['import Pakistan.Faults', 'import Pakistan.Coverage', '/-!', '# What we found, and how sure we are', '', 'Generated by tools/gen_findings.py. Do not edit.', '-/', 'namespace Pakistan', '',
'inductive Grade', '  /-- In the text: the quotations, or the proved absence of words, show it. Whether it is a',
'  mistake is a separate question. -/', '  | text', '  /-- Follows from our model: Lean proves it of the rule as we wrote it down. -/', '  | model',
'  /-- Our interpretation: it depends on reading disputed or unclear words one way. -/', '  | reading', '  deriving DecidableEq, Repr', '',
'structure Finding where', '  title : String', '  grade : Grade', '  quotes : List Lean.Name', '  proofs : List Lean.Name', '  caveat : String', '', 'def findings : List Finding := [']
o.append(',\n'.join('  ⟨"%s", .%s, [%s],\n    [%s],\n    "%s"⟩' % (t, g, ', '.join('``'+x for x in q.split()), ', '.join('``'+x for x in p.split()), c.replace('"', '\\"')) for t, g, q, p, c in R) + ']')
o += ['', '/-- Every finding quotes the law; a model finding has a theorem; an interpretation says what it', 'depends on. -/',
 'theorem findings_supported : findings.all (fun f =>', '    !f.quotes.isEmpty && (f.grade != .model || !f.proofs.isEmpty) &&', '    (f.grade != .reading || f.caveat != "")) = true := by decide +kernel', '', 'end Pakistan', '']
(ROOT / 'Pakistan' / 'Findings.lean').write_text('\n'.join(o))
CHECKED = '''## Checked against outside sources

All 24 findings were checked on 11–12 December 2026: against the official PDF’s own footnotes, which
record each amendment;[^cop] another copy of the text at pakistani.org; news reports; and commentary.
No court ruling settling any of them was found. The Supreme Court’s site and the National Assembly’s
copy of the 27th Amendment could not be read, so a ruling may exist.

| Finding | What we found | New? |
|---|---|---|
| Election deadline | A 2002 order changed “preceding” to “following” and left the results deadline.[^lfo][^pk-224] Going back would clash with caretaker governments; count the results deadline from polling instead, as 224(2) does. | Nobody found pointing it out |
| President ignoring a Bill | Arose in 2023. Most lawyers quoted agree with us; some do not.[^dawn-assent][^dawn-analysis] Petitions were filed;[^dawn-sc] no ruling found. | Known |
| Judges outvoted | 5 of 13 members are judges, and they are often outvoted. The government usually has five votes and needs seven.[^icj] | Known |
| Emergency with no end date | In use: declared in Khyber Pakhtunkhwa on 11 October 2026 and approved by a joint sitting on 15 October.[^dawn-joint] The Law Minister said Article 232 sets no maximum; a lawyer disputed it.[^arabnews] | Known |
| Detention with no maximum | The proviso to 10(7) reads as we modelled it. | Not checked further |
| President removed by the National Assembly alone | 288 of 432 is two-thirds. Older reports use 442 seats, from before the tribal areas merged. | Not discussed |
| Council of Common Interests deadlock | No rule for a tie found. In 2021 the Prime Minister did not count his three ministers’ votes.[^nation] | Not discussed |
| Impossible court sizes | The Federal Constitutional Court has seven Judges: two each from Punjab and Sindh, one each from Balochistan, Khyber Pakhtunkhwa and Islamabad.[^wiki-fcc] Seven cannot be balanced. | Nobody found pointing it out |
| Border veto | New provinces are being debated in 2026;[^aqsher] nobody found discusses removing 239(4). In 2015 a majority of judges held that some amendments may be struck down;[^dba] 239(5) now bars courts from reviewing any. | Nobody found pointing it out |
| Non-Muslim acting President | A 2024 journal article makes the same point.[^jdss] | Known |
| Treason by a former President | Commentary on lifelong immunity[^nexus] does not discuss treason. Musharraf was convicted in 2019,[^wiki-art6] when immunity ended with the term. | Nobody found pointing it out |
| Five-star officers | Commentary says the same.[^nexus] | Known |
| Water decisions | Today’s 154(7) was clause (5) before 2010.[^pk-154] | Nobody found pointing it out |
| Acting constitutional judges | Not found elsewhere. | Not checked further |
| Supreme Court’s seat | Clause (3) was removed by the 27th Amendment.[^cop-183] | Nobody found pointing it out |
| Article 271 and 51(2A) | Transitional; harmless. | Not checked further |
| Resigned Chief Minister | Both copies agree; nothing found on it. | Not checked further |
| Budget shield | Article 136 was replaced in 1985;[^cop-136] the text before then had the same shield.[^pk-136] | Not checked further |
| Votes on account | Both copies agree; no amendment recorded. | Not checked further |
| High Court service | The official PDF has it; no other copy read. | Not checked further |
| Right to information in an emergency | Article 19A was added in 2010;[^cop-19a] 233 was not updated. | Nobody found pointing it out |
| “technocrat” | Article 213’s 20 years dates from 2016;[^cop-213] Article 260’s 15 years from 2025.[^cop-260] | Not checked further |
| “disqualifications” | Not found elsewhere. | Not checked further |
| Misnamed court | The words were inserted in 2025;[^cop-209] the table of contents uses the same name.[^cop-toc] | Not checked further |

“Nobody found pointing it out” means we searched and found nothing; it does not mean nobody has.

## Sources
'''
import re
QT = [l.split('\t') for l in (ROOT / 'data' / 'quotes.tsv').read_text().splitlines()]
QUOTE = {}
_n = {}
for a, w in QT:
    _n[a] = _n.get(a, 0) + 1; QUOTE['Quote.a%s_%d' % (a, _n[a])] = (a, w)
for k, a, w in re.findall(r'^(?:cite|absent) (\w+) : art(\w+) (?:says|lacks) "(.*)"$', (ROOT / 'Pakistan' / 'Faults.lean').read_text(), re.M):
    QUOTE['Fault.' + k] = (a, w)
ABSENT = set(re.findall(r'^absent (\w+)', (ROOT / 'Pakistan' / 'Faults.lean').read_text(), re.M))

def where(q):
    out = []
    for name in q.split():
        a, w = QUOTE[name]
        if name.split('.')[1] in ABSENT:
            c = re.fullmatch(r'\.? ?\((\w+)\)', w)
            out.append(f'Art. {a}: no clause ({c[1]})' if c else f'Art. {a}: no “{w}”'); continue
        wh, pg = cite.locate(a, w)
        out.append(f'{wh.replace("Article ", "Art. ")}, {pg.replace(" (printed", "<br>(printed")}')
    return '<br>'.join(dict.fromkeys(out))

m = ['# Findings', '', 'Generated by `tools/gen_findings.py`. Each line is checked in [Findings.lean](Pakistan/Findings.lean).', 'None has been reviewed by a lawyer. All have been [checked against outside sources](#checked-against-outside-sources).', '']
for g, h, d in [('text', 'In the text', 'The words themselves show it. Whether it is a mistake is a separate question.'), ('model', 'Follows from our model', 'Lean proves it of the rule as we wrote it down. We could have written it down wrongly.'), ('reading', 'Our interpretation', 'It depends on reading unclear words one way.')]:
        m += ['## ' + h, '', d, '', '| Finding | Where in the official text[^cop] | Caveat |', '|---|---|---|'] + ['| %s | %s | %s |' % (t, where(q), c) for t, gg, q, p, c in R if gg == g] + ['']
md = '\n'.join(m + [CHECKED])
(ROOT / 'FINDINGS.md').write_text(md + '\n' + cite.footnotes(md) + '\n')

# the short table on the front page
rows = ['| Finding | How sure |', '|---|---|']
for g in ('text', 'model', 'reading'):
    rows += ['| %s | %s |' % (x[0], {'text': 'In the text', 'model': 'Follows from our model', 'reading': 'Our interpretation'}[g]) for x in R if x[1] == g]
s = (ROOT / 'README.md').read_text()
a, b = '<!-- all:start -->', '<!-- all:end -->'
assert s.count(a) == 1 and s.count(b) == 1
(ROOT / 'README.md').write_text(s[:s.index(a) + len(a)] + '\n' + '\n'.join(rows) + '\n' + s[s.index(b):])
from collections import Counter; print(len(R), Counter(x[1] for x in R))
