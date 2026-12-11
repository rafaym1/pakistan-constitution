# What a proof checker found in Pakistan’s Constitution

We wrote parts of the Constitution as precise rules in [Lean](https://lean-lang.org), a program that checks
proofs, and asked what follows. These are eight of the results, each with one picture. The full list of 24,
with sources, is in [FINDINGS.md](FINDINGS.md).

**How sure we are.** Every quotation below is checked against the official text, letter for letter: the
project does not build if one is wrong. Each finding carries one of three labels:

- **In the text.** The words of the Constitution show this directly.
- **Follows from our model.** Lean proves it of the rule as we wrote it down from the text.
- **Our interpretation.** It depends on reading unclear words one particular way.

None of this has been reviewed by a lawyer, and it is not legal advice. The text is the official Fourteenth
Edition (November 2025, through the 27th Amendment).

## Contents

1. [The election deadline cannot be met](#election-deadline)
2. [A President can stall a Bill by doing nothing](#presidential-silence)
3. [Judges are a minority on the body that picks judges](#judges-outvoted)
4. [An approved emergency has no end date](#emergency-no-end)
5. [The new constitutional court cannot be balanced at its current size](#court-size)
6. [High treason by a former President could not be prosecuted](#immunity-and-treason)
7. [The provinces’ veto over their borders could be removed first](#border-veto)
8. [An emergency lifts free speech but not the right to information](#right-to-information)

<a id="election-deadline"></a>
## The election deadline cannot be met

*Follows from our model.* The Constitution says to hold the election after the Assembly’s term ends, and to announce the results two weeks before it ends.

![The election deadline cannot be met](figures/election-deadline.svg)

Article 224(1) gives a 60-day window for polling that opens on the day the term ends. In the same sentence, it says the results must be declared at least 14 days before “that day”, which is the day the term ends.

Results cannot come before the vote, so no election can follow both rules. In 2002 a military order changed “preceding” to “following” and left the results rule alone.[^lfo][^pk-224]

**The words of the Constitution**

> “within a period of sixty days immediately following the day on which the term of the Assembly is due to expire”  
> — Article 224(1), official text, PDF p. 158 (printed p. 136)[^cop]

> “the results of the election shall be declared not later than fourteen days before that day”  
> — Article 224(1), official text, PDF p. 158 (printed p. 136)[^cop]

**How sure we are.** Follows from our model: Lean proves it of the rule as we wrote it down from the text. Small in practice: Article 254 says an act done late is not invalid for that reason alone. Our suggested fix is to count the results deadline from polling day, as Article 224(2) already does for early elections.

**Outside sources.** We found nobody pointing this out. No court ruling settling it was found.

**Proof.** [`art224_1_unsatisfiable`](Pakistan/Elections.lean#L35)

[Back to contents](#contents)

<a id="presidential-silence"></a>
## A President can stall a Bill by doing nothing

*Follows from our model.* Article 75 says what happens if the President signs a Bill or sends it back, but not if the President does neither.

![A President can stall a Bill by doing nothing](figures/presidential-silence.svg)

When Parliament passes a Bill, the President has ten days to sign it or send it back with objections. If Parliament passes it again, it becomes law after ten more days whatever the President does.

The text gives that automatic route only for the second time. For the first, a President who simply does nothing has broken a duty, but nothing in the text turns the Bill into law.

**The words of the Constitution**

> “the President shall, within ten days,– (a) assent to the Bill; or (b) in the case of a Bill other than a Money Bill, return the Bill”  
> — Article 75(1), official text, PDF p. 67 (printed p. 45)[^cop]

> “the President shall give his assent within ten days, failing which such assent shall be deemed to have been given”  
> — Article 75(2), official text, PDF p. 67 (printed p. 45)[^cop]

**How sure we are.** Follows from our model: Lean proves it of the rule as we wrote it down from the text. Lawyers disagree. When this happened in 2023, the government treated two such Bills as law, and some lawyers agreed.[^dawn-assent][^dawn-analysis]

**Outside sources.** Already debated in 2023.[^dawn-assent][^dawn-analysis] Petitions reached the Supreme Court;[^dawn-sc] we found no ruling. No court ruling settling it was found.

**Proof.** [`silence_on_first_presentation`](Pakistan/Legislation.lean#L81)

[Back to contents](#contents)

<a id="judges-outvoted"></a>
## Judges are a minority on the body that picks judges

*Follows from our model.* Five of the thirteen members who nominate judges to the top courts are judges. Seven votes are enough.

![Judges are a minority on the body that picks judges](figures/judges-outvoted.svg)

Since the 26th Amendment in 2024, the Judicial Commission has included legislators, the Law Minister, the Attorney-General and a member chosen by the Speaker. A nomination needs a majority of all thirteen members.

The members who usually vote with the government hold five votes, so they need only two of the five judges to nominate anyone.[^icj]

**The words of the Constitution**

> “by the majority of its total membership, shall nominate one person for each vacancy”  
> — Article 175A(8), official text, PDF p. 118 (printed p. 96)[^cop]

> “two members from the Senate and two members from the National Assembly”  
> — Article 175A(2), official text, PDF p. 114 (printed p. 92)[^cop]

**How sure we are.** Follows from our model: Lean proves it of the rule as we wrote it down from the text. Assumes every seat is filled. Leaving out every judge would take seven of the eight others, including at least one opposition member.

**Outside sources.** Already known. The International Commission of Jurists’ November 2026 report makes the same count.[^icj] No court ruling settling it was found.

**Proof.** [`judges_not_needed_for_appointment`](Pakistan/Judiciary.lean#L96)

[Back to contents](#contents)

<a id="emergency-no-end"></a>
## An approved emergency has no end date

*Follows from our model.* Federal rule over a province under Article 234 ends within six months. An emergency under Article 232, once approved, has no time limit in the text.

![An approved emergency has no end date](figures/emergency-no-end.svg)

A Proclamation of Emergency must be approved by a joint sitting of Parliament within two months. After that, the text sets no end date. It lasts until it is revoked, or until a majority of Parliament votes it down.

This is not hypothetical: an emergency was declared in Khyber Pakhtunkhwa on 11 October 2026 and approved by a joint sitting of Parliament on 15 October.[^dawn-joint] The Law Minister said Article 232 sets no fixed maximum.[^arabnews]

**The words of the Constitution**

> “shall cease to be in force at the expiration of two months unless before the expiration of that period it has been approved by a resolution”  
> — Article 232(7), official text, PDF p. 167 (printed p. 145)[^cop]

> “no such Proclamation shall in any case remain in force for more than six months”  
> — Article 234(3), official text, PDF p. 169 (printed p. 147)[^cop]

**How sure we are.** Follows from our model: Lean proves it of the rule as we wrote it down from the text. We model the approval steps as one, and leave out the case of a dissolved National Assembly (Article 232(8)). One lawyer disputed the Law Minister’s reading.[^arabnews]

**Outside sources.** Already argued over during the 2026 emergency.[^arabnews] No court ruling settling it was found.

**Proof.** [`emergency_has_no_sunset`](Pakistan/Emergency.lean#L35), [`governors_rule_bounded`](Pakistan/Emergency.lean#L48)

[Back to contents](#contents)

<a id="court-size"></a>
## The new constitutional court cannot be balanced at its current size

*Follows from our model.* The Federal Constitutional Court must have equal numbers of Judges from each Province. With seven Judges, that is impossible.

![The new constitutional court cannot be balanced at its current size](figures/court-size.svg)

Article 175B requires the same number of Judges from each of the four Provinces, and at least one, but never more than a Province’s share, from Islamabad.

Lean checks every possible size: a balanced court can have 5, 9, 10, 13, 14 or 15 Judges, but never 6, 7, 8, 11 or 12. The court now sits with seven.[^wiki-fcc]

**The words of the Constitution**

> “shall have equal number of Judges from each Province and at least one Judge from Islamabad High Court”  
> — Article 175B(1), official text, PDF p. 120 (printed p. 98)[^cop]

> “In no case the number of Judges from the Islamabad High Court shall exceed the numbers of Judges from a Province”  
> — Article 175B(1), official text, PDF p. 120 (printed p. 98)[^cop]

**How sure we are.** Follows from our model: Lean proves it of the rule as we wrote it down from the text. A second proviso says an unbalanced court can still work, so its decisions are not invalid. The breakdown by Province is from Wikipedia and may be out of date.[^wiki-fcc]

**Outside sources.** We found nobody pointing this out. No court ruling settling it was found.

**Proof.** [`fcc_impossible_sizes`](Pakistan/Judiciary.lean#L118)

[Back to contents](#contents)

<a id="immunity-and-treason"></a>
## High treason by a former President could not be prosecuted

*Our interpretation.* Since 2025, a President cannot face criminal proceedings for life, and the treason article makes no exception.

![High treason by a former President could not be prosecuted](figures/immunity-and-treason.svg)

The 27th Amendment changed Article 248 so that no criminal proceedings “whatsoever” can be brought against a President for life. The bar lifts only while a former President holds another public office.

Article 6 makes subverting the Constitution high treason, but it does not override Article 248. Musharraf was convicted in 2019, when immunity still ended with the term.[^wiki-art6]

**The words of the Constitution**

> “No criminal proceedings whatsoever shall be initiated or continued against the President for his life and for a Governor during his term of office”  
> — Article 248(2), official text, PDF p. 180 (printed p. 158)[^cop]

> “shall not apply during the period the President holds a public office after he ceases to be the President”  
> — Article 248(3), official text, PDF p. 180 (printed p. 158)[^cop]

> “shall be guilty of high treason”  
> — Article 6(1), official text, PDF p. 28 (printed p. 6)[^cop]

**How sure we are.** Our interpretation: It depends on reading unclear words one particular way. This is our reading: we assume no exception for treason can be read in. A court might find one.

**Outside sources.** Commentary on the lifelong immunity[^nexus] does not discuss treason, and we found nobody who does. No court ruling settling it was found.

**Proof.** [`treason_unprosecutable`](Pakistan/Offices.lean#L212)

[Back to contents](#contents)

<a id="border-veto"></a>
## The provinces’ veto over their borders could be removed first

*Our interpretation.* A province must agree before its borders change. But the clause that says so could itself be repealed without asking any province.

![The provinces’ veto over their borders could be removed first](figures/border-veto.svg)

Article 239(4) says an amendment that alters a province’s limits needs two-thirds of that Provincial Assembly. Repealing clause (4) alters no border, so on a plain reading it needs only Parliament’s usual two-thirds.

A second amendment could then redraw a border with no provincial vote. Since 2025, Article 239(5) says no court may question any amendment.

**The words of the Constitution**

> “which would have the effect of altering the limits of a Province”  
> — Article 239(4), official text, PDF p. 173 (printed p. 151)[^cop]

> “by the votes of not less than two-thirds of the total membership of the House”  
> — Article 239(1), official text, PDF p. 173 (printed p. 151)[^cop]

> “no court shall have jurisdiction to call in question any amendment”  
> — Article 239(5), official text, PDF p. 173 (printed p. 151)[^cop]

**How sure we are.** Our interpretation: It depends on reading unclear words one particular way. A court could hold that repealing the veto does itself “have the effect” of altering limits, or that federalism is a feature no amendment may destroy, as a majority of judges held in 2015.[^dba]

**Outside sources.** New provinces are being debated in 2026;[^aqsher] we found nobody discussing this route. No court ruling settling it was found.

**Proof.** [`safeguard_is_self_removable`](Pakistan/Amendment.lean#L71)

[Back to contents](#contents)

<a id="right-to-information"></a>
## An emergency lifts free speech but not the right to information

*In the text.* Article 233 lists the rights that stop limiting the State in an emergency. The right to information, added in 2010, is not on the list.

![An emergency lifts free speech but not the right to information](figures/right-to-information.svg)

During an emergency, Articles 15, 16, 17, 18, 19 and 24 (movement, assembly, association, trade, speech and property) stop limiting what the State can do.

Article 19A, the right to information, was added in 2010[^cop-19a] and the list was never updated. So in an emergency you can be silenced, but you keep the right to ask for public information.

**The words of the Constitution**

> “15, 16, 17, 18, 19, and 24”  
> — Article 233(1), official text, PDF p. 167 (printed p. 145)[^cop]

> “the right to have access to information in all matters of public importance”  
> — Article 19A, official text, PDF p. 35 (printed p. 13)[^cop]

**How sure we are.** In the text: The words of the Constitution show this directly. Could be deliberate. The President can still suspend going to court to enforce it, by an Order under Article 233(2).

**Outside sources.** Explainers on the 2026 emergency do not mention it. No court ruling settling it was found.

**Proof.** [`information_outlasts_speech`](Pakistan/Rights.lean#L100)

[Back to contents](#contents)

## How to check this yourself

1. Download the official text from the link in the first note below, and check that its SHA-256 matches.
   Every quotation gives its Article, clause and page: the PDF page as your viewer counts it, and the
   number printed on the page.
2. The project checks every quotation itself: `lake build` fails if any is not in the text, letter for
   letter. [VERIFY.md](VERIFY.md) gives the full steps.
3. News reports and commentary are cited with their date and the date we read them. Pages change;
   if a link breaks, search for the title.

## Sources

[^lfo]: Legal Framework Order, 2002 (Chief Executive’s Order No. 24 of 2002), Article 3(1), Schedule item 22(a)(i): in Article 224(1), “for the word “preceding” the word “following” shall be substituted”. Unofficial copy at pakistani.org, accessed 11–12 December 2026. <https://www.pakistani.org/pakistan/constitution/musharraf_const_revival/lfo.html>
[^pk-224]: pakistani.org, *The Constitution of Pakistan*, Part VIII, Chapter 2, footnote 778 on Article 224(1) (substituted by the Legal Framework Order, 2002, with effect from 21 August 2002, for “preceding”). Unofficial compilation, accessed 11–12 December 2026. <https://www.pakistani.org/pakistan/constitution/part8.ch2.html>
[^cop]: Law and Justice Division, Ministry of Law and Justice, Government of Pakistan. *The Constitution of the Islamic Republic of Pakistan (As amended upto the Twenty-Seventh Amendment)*. Fourteenth Edition. Islamabad, 2025 (preface dated 21 November 2025). PDF hosted by the Provincial Assembly of the Punjab. SHA-256 `1a6740ea1af759b4baa5ddf50ef9a242475876eaa5e996f765dff8f0ecd170f1`. The same laws are on [pakistancode.gov.pk](https://www.pakistancode.gov.pk). <https://www.pakp.gov.pk/wp-content/uploads/2024/07/CoP27thA.pdf>
[^dawn-assent]: Dawn.com. “Of deemed assent and an apology: Legal experts weigh in on Army Act, secrets act debacle”. *Dawn*, 20 August 2023, accessed 11–12 December 2026. <https://www.dawn.com/news/1771211>
[^dawn-analysis]: Wajih Ahmad Sheikh. “Analysis: Differing opinions, one conclusion”. *Dawn*, 21 August 2023, accessed 11–12 December 2026. <https://www.dawn.com/news/1771309>
[^dawn-sc]: Nasir Iqbal. “Status of army, secrets acts stays unchanged, SC told”. *Dawn*, 7 September 2023, accessed 11–12 December 2026. <https://www.dawn.com/news/1774514>
[^icj]: International Commission of Jurists. *Judicial Capture: Independence of the Judiciary in Pakistan after the 26th and 27th Constitutional Amendments*. Geneva, November 2026. Composition: PDF p. 16 (printed p. 12) and PDF p. 27 (printed p. 23); voting and “divided votes”: PDF p. 17 (printed p. 13), accessed 11–12 December 2026. <https://www.icj.org/wp-content/uploads/2026/11/EN_Pakistan-Judicial-Capture.pdf>
[^dawn-joint]: Syed Irfan Raza. “Joint sitting of Parliament endorses emergency, governor’s rule in KP amid opposition outcry”. *Dawn*, 15 October 2026. The resolutions were passed after a procedural motion carried 214–56; no count is given for the resolutions themselves; accessed 11–12 December 2026. <https://www.dawn.com/news/2037325>
[^arabnews]: Naimat Khan. “Emergency rule in Khyber Pakhtunkhwa divides legal experts over powers, effectiveness”. *Arab News Pakistan*, 13 October 2026. Reports Law Minister Azam Nazeer Tarar saying Article 232 sets no fixed maximum, and lawyer Salahuddin Khan Gandapur disputing it; accessed 11–12 December 2026. <https://www.arabnews.pk/pakistan/emergency-rule-in-khyber-pakhtunkhwa-divides-legal-experts-over-powers-effectiveness-3003995>
[^wiki-fcc]: Wikipedia. “Federal Constitutional Court of Pakistan”, section “Current bench” (seven judges, by federating unit), accessed 11 December 2026. A secondary source: check against the court’s own notifications. <https://en.wikipedia.org/wiki/Federal_Constitutional_Court_of_Pakistan>
[^wiki-art6]: Wikipedia. “Article 6 of the Constitution of Pakistan”: a special court convicted Pervez Musharraf of high treason on 17 December 2019, accessed 11 December 2026. <https://en.wikipedia.org/wiki/Article_6_of_the_Constitution_of_Pakistan>
[^nexus]: Zara Sheikh. “Immunity and Accountability: The New Architecture of Article 243 and 248 Protections”. *The Scholarly Nexus*, October 2026, accessed 11–12 December 2026. <https://the-scholarly-nexus.odoo.com/blog/writings-2/immunity-and-accountability-the-new-architecture-of-article-243-and-248-protections-229>
[^dba]: *District Bar Association, Rawalpindi v. Federation of Pakistan* (Supreme Court of Pakistan, 2015). As described in Burhan Zahoor, “Revisiting District Bar Association v The Federation of Pakistan”, *Courting The Law*, 12 January 2026: “Thirteen of seventeen judges held that amendments may be struck down if they damage the Constitution’s salient features”; accessed 11–12 December 2026. <https://courtingthelaw.com/2026/01/12/commentary/revisiting-district-bar-association-v-the-federation-of-pakistan/>
[^aqsher]: A Q Sher. “More Provinces for Pakistan? An Objective Assessment”. Substack, 22 November 2026, accessed 11–12 December 2026. <https://aqsher.substack.com/p/more-provinces-for-pakistan-an-objective>
[^cop-19a]: Official text [^cop], PDF p. 35 (printed p. 13), footnote 2: “New Article 19A ins. by the Constitution (Eighteenth Amdt.) Act, 2010 (10 of 2010), s. 7.”
