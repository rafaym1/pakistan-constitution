"""Figures and the plain-language explainer -> figures/*.svg and EXPLAINED.md

Every quotation in EXPLAINED.md must be one that Lean already checks (data/quotes.tsv or a `cite` in
Pakistan/Faults.lean) and must be in data/articles.json; every proof link must name a theorem
that exists. The script stops if either fails, so a page cannot quote words Lean has not checked.
"""
import html, json, re, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import cite

ROOT = Path(__file__).resolve().parent.parent
REPO = ''   # e.g. 'https://github.com/OWNER/pakistan-constitution' once published; links to the proofs use it

A = json.load(open(ROOT / 'data' / 'articles.json'))['articles']
CHECKED = {tuple(l.split('\t')) for l in (ROOT / 'data' / 'quotes.tsv').read_text().splitlines()}
CHECKED |= {(a, q) for a, q in re.findall(r'^cite \w+ : art(\w+) says "(.*)"$', (ROOT / 'Pakistan' / 'Faults.lean').read_text(), re.M)}
THEOREMS = {}
for f in (ROOT / 'Pakistan').glob('*.lean'):
    for i, l in enumerate(f.read_text().splitlines(), 1):
        if m := re.match(r'theorem (\w+)', l): THEOREMS[m[1]] = (f.relative_to(ROOT).as_posix(), i)

GRADES = {
    'text': ('In the text', 'The words of the Constitution show this directly.'),
    'model': ('Follows from our model', 'Lean proves it of the rule as we wrote it down from the text.'),
    'reading': ('Our interpretation', 'It depends on reading unclear words one particular way.'),
}

def e(s): return html.escape(s, quote=True)

# ---------- figures: inline SVG drawn against the page's CSS colour roles ----------

FIGCSS = '''
.bg{fill:#f6f6f4}text{font-family:-apple-system,"Segoe UI",Helvetica,Arial,sans-serif}
.lbl{font-size:14px;fill:#191919}.tick{font-size:12.5px;fill:#5c5c5c}.strong{font-weight:600}.inv{fill:#fff}
.grid{stroke:#d9d9d9;stroke-width:1}.axis,.stop{stroke:#191919;stroke-width:2}
.s1{fill:#257de0}.s2{fill:#f47230}.s3{fill:#00a888}.fade{opacity:.45}
.ring{stroke:#f6f6f4;stroke-width:2}.missing{fill:none;stroke:#5c5c5c;stroke-width:1.5;stroke-dasharray:4 3}
.node{fill:#fff;stroke:#c9c9c9;stroke-width:1.5}.warn{fill:#fff4e5;stroke:#c47a00}
.arrow,.bracket{stroke:#5c5c5c;stroke-width:1.5;fill:none}.ahead{fill:#5c5c5c}
'''

def svg(w, h, title, desc, body):
    # a standalone file: GitHub shows it with <img>, so it carries its own styles and background
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" role="img" aria-labelledby="t d">'
            f'<title id="t">{e(title)}</title><desc id="d">{e(desc)}</desc><style>{FIGCSS.strip()}</style>'
            f'<rect class="bg" width="{w}" height="{h}" rx="10"/>{body}</svg>\n')

def text(x, y, s, cls='lbl', anchor='start'):
    return f'<text x="{x}" y="{y}" class="{cls}" text-anchor="{anchor}">{e(s)}</text>'

def fig_election():
    # days relative to the end of the Assembly's term
    lo, hi, x0, x1 = -30, 75, 40, 640
    X = lambda d: x0 + (d - lo) * (x1 - x0) / (hi - lo)
    b = []
    for d in range(-30, 76, 15):
        b.append(f'<line x1="{X(d):.1f}" x2="{X(d):.1f}" y1="70" y2="162" class="grid"/>')
        b.append(text(X(d), 178, ('+' if d > 0 else '') + str(d), 'tick', 'middle'))
    b.append(text(X(lo + 52), 196, 'days from the end of the Assembly’s term', 'tick', 'middle'))
    b.append(f'<rect x="{X(0):.1f}" y="92" width="{X(60) - X(0):.1f}" height="22" rx="4" class="s1"><title>Polling day must fall in these 60 days</title></rect>')
    b.append(text(X(30), 84, 'Polling must happen here (60 days)', 'lbl', 'middle'))
    b.append(f'<line x1="{X(0):.1f}" x2="{X(0):.1f}" y1="40" y2="150" class="axis"/>')
    b.append(text(X(0) + 6, 52, 'Term ends', 'lbl strong'))
    b.append(f'<circle cx="{X(-14):.1f}" cy="128" r="7" class="s2 ring"><title>Results must be declared by day −14</title></circle>')
    b.append(text(X(-14), 152, 'Results due by day −14', 'lbl', 'middle'))
    b.append(f'<path d="M{X(-14) + 10:.1f} 128 H{X(0) - 4:.1f}" class="arrow" marker-end="url(#ah)"/>')
    defs = '<defs><marker id="ah" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0L10 5L0 10z" class="ahead"/></marker></defs>'
    return svg(680, 205, 'The deadline in Article 224(1)',
               'A timeline. Polling must fall in the 60 days after the term ends, but the results must be declared 14 days before the term ends, before polling can start.',
               defs + ''.join(b))

def box(x, y, w, h, s, cls='node'):
    lines = s.split('\n')
    t = ''.join(text(x + w / 2, y + h / 2 + 5 + (i - (len(lines) - 1) / 2) * 17, l, 'lbl', 'middle') for i, l in enumerate(lines))
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="6" class="{cls}"/>' + t

def arrow(x1, y1, x2, y2, label='', dx=0, dy=-6):
    a = f'<path d="M{x1} {y1} L{x2} {y2}" class="arrow" marker-end="url(#ah)"/>'
    if label: a += text((x1 + x2) / 2 + dx, (y1 + y2) / 2 + dy, label, 'tick', 'middle')
    return a

DEFS = '<defs><marker id="ah" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0L10 5L0 10z" class="ahead"/></marker></defs>'

def fig_silence():
    b = [DEFS, box(10, 100, 120, 50, 'Bill sent to\nthe President'),
         box(210, 20, 130, 44, 'Signs it'), box(210, 103, 130, 44, 'Sends it back'), box(210, 186, 130, 44, 'Does nothing', 'node warn'),
         box(400, 103, 120, 44, 'Joint sitting\npasses it again'), box(560, 103, 110, 44, '10 days, then\nlaw anyway'),
         box(560, 20, 110, 44, 'Law'), box(400, 186, 270, 44, 'No rule says what happens', 'node warn'),
         arrow(130, 115, 206, 45), arrow(130, 125, 206, 125), arrow(130, 135, 206, 205),
         arrow(340, 42, 556, 42), arrow(340, 125, 396, 125), arrow(520, 125, 556, 125), arrow(340, 208, 396, 208),
         text(70, 92, 'within 10 days:', 'tick', 'middle')]
    return svg(680, 240, 'What Article 75 says happens to a Bill',
               'A flow chart. Within ten days the President signs the Bill, or sends it back; a Bill passed again becomes law after ten more days. If the President does nothing the first time, no rule says what happens.',
               ''.join(b))

def fig_judges():
    groups = [('Usually with the government', 5, 's1'), ('Judges', 5, 's2'), ('Opposition and bar', 3, 's3')]
    b, x = [], 40
    pos = []
    for name, n, cls in groups:
        for i in range(n):
            b.append(f'<circle cx="{x + 18}" cy="90" r="15" class="{cls} ring"><title>{e(name)}</title></circle>')
            pos.append(x + 18); x += 44
        x += 22
    starts = [40, 40 + 5 * 44 + 22, 40 + 10 * 44 + 44]
    for (name, n, cls), sx in zip(groups, starts):
        b.append(text(sx + n * 22 - 4, 135, f'{name} ({n})', 'lbl', 'middle'))
    b.append(f'<path d="M{pos[0] - 18} 50 H{pos[6] + 18}" class="bracket"/>')
    b.append(f'<path d="M{pos[0] - 18} 50 v10 M{pos[6] + 18} 50 v10" class="bracket"/>')
    b.append(text(40, 38, '7 votes nominate a Judge: 5 from the government side + 2 judges', 'lbl strong'))
    b.append(text(40, 170, 'Every seat counted from Article 175A(2). Who usually votes with whom is from the ICJ’s 2026 report.', 'tick'))
    return svg(680, 185, 'Who sits on the Judicial Commission for the top courts',
               'Thirteen circles: five judges, five members who usually side with the government, and three others (two opposition legislators and the bar’s representative). Seven votes are needed, so the government side needs only two judges.',
               ''.join(b))

def fig_emergency():
    x0, x1 = 150, 640
    X = lambda m: x0 + m * (x1 - x0) / 12
    b = [DEFS]
    for m in range(0, 13, 2):
        b.append(f'<line x1="{X(m):.1f}" x2="{X(m):.1f}" y1="30" y2="150" class="grid"/>')
        b.append(text(X(m), 170, f'{m}', 'tick', 'middle'))
    b.append(text((x0 + x1) / 2, 190, 'months after it is declared', 'tick', 'middle'))
    b.append(text(140, 64, 'Governor’s rule (234)', 'lbl', 'end'))
    b.append(f'<rect x="{x0}" y="50" width="{X(6) - x0:.1f}" height="22" rx="4" class="s1"><title>Article 234: six months at most</title></rect>')
    b.append(f'<line x1="{X(6):.1f}" x2="{X(6):.1f}" y1="44" y2="78" class="stop"/>')
    b.append(text(X(6) + 8, 66, 'ends by 6 months at most', 'tick'))
    b.append(text(140, 124, 'Emergency (232)', 'lbl', 'end'))
    b.append(f'<rect x="{x0}" y="110" width="{X(2) - x0:.1f}" height="22" rx="4" class="s2"><title>Must be approved by a joint sitting within two months</title></rect>')
    b.append(f'<rect x="{X(2) + 2:.1f}" y="110" width="{x1 - X(2) - 2:.1f}" height="22" rx="4" class="s2 fade"><title>After approval: no end date</title></rect>')
    b.append(arrow(x1 - 30, 121, x1 + 8, 121))
    b.append(text(X(1), 103, 'approval needed', 'tick', 'middle'))
    b.append(text(X(7), 103, 'once approved, no end date in the text', 'tick', 'middle'))
    return svg(680, 200, 'How long the two kinds of emergency rule can last',
               'Two bars. Governor’s rule under Article 234 stops at six months at most. An emergency under Article 232 needs approval within two months; after that the text sets no end date. Parliament can still end it by a majority vote.',
               ''.join(b))

def fig_court():
    units = [('Punjab', 2), ('Sindh', 2), ('Balochistan', 1), ('Khyber Pakhtunkhwa', 1), ('Islamabad', 1)]
    b = []
    for i, (u, n) in enumerate(units):
        y = 30 + i * 34
        b.append(text(170, y + 17, u, 'lbl', 'end'))
        for j in range(2):
            x = 190 + j * 40
            if j < n:
                b.append(f'<rect x="{x}" y="{y}" width="30" height="24" rx="4" class="s1"><title>{e(u)}: Judge {j + 1}</title></rect>')
            elif u != 'Islamabad':
                b.append(f'<rect x="{x + 1}" y="{y + 1}" width="28" height="22" rx="4" class="missing"><title>Seat needed for balance</title></rect>')
    b.append(text(300, 48, 'Today: 7 Judges', 'lbl strong'))
    b.append(text(300, 70, 'Equal numbers from each Province and 1 to that', 'tick'))
    b.append(text(300, 88, 'many from Islamabad allows 5, 9, 10, 13, 14, 15 …', 'tick'))
    b.append(text(300, 106, 'but never 6, 7, 8, 11 or 12.', 'tick'))
    b.append(text(300, 136, 'Dashed: the two seats a balanced court of 9 would add.', 'tick'))
    return svg(680, 205, 'Where the Federal Constitutional Court’s Judges come from',
               'Punjab and Sindh have two Judges each; Balochistan, Khyber Pakhtunkhwa and Islamabad have one each: seven in all. A balanced court cannot have seven Judges; two more seats, for Balochistan and Khyber Pakhtunkhwa, would make a balanced nine.',
               ''.join(b))

def fig_immunity():
    x0, x1 = 170, 640
    b = [DEFS]
    marks = [(x0, 'Takes office'), (330, 'Leaves office'), (470, 'Later public office'), (560, '')]
    for x, s in marks[:3]:
        b.append(f'<line x1="{x}" x2="{x}" y1="30" y2="160" class="grid"/>')
        b.append(text(x, 180, s, 'tick', 'middle'))
    b.append(text(160, 64, 'Before 2025', 'lbl', 'end'))
    b.append(f'<rect x="{x0}" y="50" width="{330 - x0}" height="22" rx="4" class="s3"><title>Immune only while in office</title></rect>')
    b.append(text(160, 112, 'Since 2025', 'lbl', 'end'))
    b.append(f'<rect x="{x0}" y="98" width="{470 - x0 - 2}" height="22" rx="4" class="s2"><title>Immune for life…</title></rect>')
    b.append(f'<rect x="{560 + 2}" y="98" width="{x1 - 562 - 20}" height="22" rx="4" class="s2"><title>…immune again afterwards</title></rect>')
    b.append(arrow(x1 - 30, 109, x1 + 8, 109))
    b.append(text(515, 113, 'not immune', 'tick', 'middle'))
    b.append(text(x0, 145, 'Article 6 (high treason) has no exception to this bar.', 'tick'))
    return svg(680, 190, 'When a President can face criminal proceedings',
               'Before the 27th Amendment of 2025, a President was immune from criminal proceedings only while in office. Now the bar lasts for life, lifting only while the former President holds a later public office. Article 6 on high treason creates no exception.',
               ''.join(b))

def fig_border():
    b = [DEFS,
         box(20, 30, 190, 70, 'Amendment 1:\nrepeal clause (4)'), box(250, 30, 190, 70, 'Needs two-thirds of\neach House'),
         box(480, 30, 180, 70, 'No provincial vote:\nborders unchanged yet', 'node warn'),
         box(20, 140, 190, 70, 'Amendment 2:\nredraw a border'), box(250, 140, 190, 70, 'Needs two-thirds of\neach House'),
         box(480, 140, 180, 70, 'Clause (4) is gone:\nno provincial vote', 'node warn'),
         arrow(210, 65, 246, 65), arrow(440, 65, 476, 65), arrow(210, 175, 246, 175), arrow(440, 175, 476, 175),
         arrow(115, 100, 115, 136)]
    return svg(680, 225, 'Two amendments that would bypass the province’s vote',
               'First an amendment repeals Article 239(4), which needs two-thirds of each House but, on our reading, no provincial vote because it changes no border. Then a second amendment redraws a border with no provincial vote at all.',
               ''.join(b))

def fig_rights():
    rights = [('15', 'Movement'), ('16', 'Assembly'), ('17', 'Association'), ('18', 'Trade'), ('19', 'Speech'), ('24', 'Property'), ('19A', 'Information')]
    b = []
    for i, (n, s) in enumerate(rights):
        x = 30 + i * 90
        lifted = n != '19A'
        b.append(f'<rect x="{x}" y="40" width="78" height="60" rx="6" class="{"s2" if lifted else "node"}"><title>Article {n}: {"lifted" if lifted else "not on the list"}</title></rect>')
        b.append(text(x + 39, 66, n, 'lbl strong' + (' inv' if lifted else ''), 'middle'))
        b.append(text(x + 39, 86, s, 'tick' + (' inv' if lifted else ''), 'middle'))
    b.append(text(30, 125, 'Filled: these rights stop limiting the State during an emergency (Article 233(1)).', 'tick'))
    b.append(text(30, 145, 'Outlined: the right to information, added in 2010, is not on the list.', 'tick'))
    return svg(680, 160, 'Which rights an emergency lifts automatically',
               'Six rights, Articles 15, 16, 17, 18, 19 and 24, stop limiting the State during an emergency. Article 19A, the right to information, is not on the list.',
               ''.join(b))

# ---------- the findings ----------

F = [
 dict(slug='election-deadline', grade='model', fig=fig_election,
      title='The election deadline cannot be met',
      lede='The Constitution says to hold the election after the Assembly’s term ends, and to announce the results two weeks before it ends.',
      plain=['Article 224(1) gives a 60-day window for polling that opens on the day the term ends. In the same sentence, it says the results must be declared at least 14 days before “that day”, which is the day the term ends.',
             'Results cannot come before the vote, so no election can follow both rules. In 2002 a military order changed “preceding” to “following” and left the results rule alone.[^lfo][^pk-224]'],
      quotes=[('224', 'within a period of sixty days immediately following the day on which the term of the Assembly is due to expire'),
              ('224', 'the results of the election shall be declared not later than fourteen days before that day')],
      caveat='Small in practice: Article 254 says an act done late is not invalid for that reason alone. Our suggested fix is to count the results deadline from polling day, as Article 224(2) already does for early elections.',
      outside='We found nobody pointing this out.', proofs=['art224_1_unsatisfiable']),
 dict(slug='presidential-silence', grade='model', fig=fig_silence,
      title='A President can stall a Bill by doing nothing',
      lede='Article 75 says what happens if the President signs a Bill or sends it back, but not if the President does neither.',
      plain=['When Parliament passes a Bill, the President has ten days to sign it or send it back with objections. If Parliament passes it again, it becomes law after ten more days whatever the President does.',
             'Only on the second round does the text turn silence into law. The first time, a President who simply does nothing has broken a duty, but nothing in the text makes the Bill law.'],
      quotes=[('75', 'the President shall, within ten days,– (a) assent to the Bill; or (b) in the case of a Bill other than a Money Bill, return the Bill'),
              ('75', 'the President shall give his assent within ten days, failing which such assent shall be deemed to have been given')],
      caveat='Lawyers disagree. When this happened in 2023, the government treated two such Bills as law, and some lawyers agreed.[^dawn-assent][^dawn-analysis]',
      outside='Already debated in 2023.[^dawn-assent][^dawn-analysis] Petitions reached the Supreme Court;[^dawn-sc] we found no ruling.', proofs=['silence_on_first_presentation']),
 dict(slug='judges-outvoted', grade='model', fig=fig_judges,
      title='Judges are a minority on the body that picks judges',
      lede='Five of the thirteen members who nominate judges to the top courts are judges. Seven votes are enough.',
      plain=['Since the 26th Amendment in 2024, the Judicial Commission has included legislators, the Law Minister, the Attorney-General and a member chosen by the Speaker. A nomination needs a majority of all thirteen members.',
             'The members who usually vote with the government hold five votes, so they need only two of the five judges to nominate anyone.[^icj]'],
      quotes=[('175A', 'by the majority of its total membership, shall nominate one person for each vacancy'),
              ('175A', 'two members from the Senate and two members from the National Assembly')],
      caveat='Assumes every seat is filled. Leaving out every judge would take seven of the eight others, including at least one opposition member.',
      outside='Already known. The International Commission of Jurists’ November 2026 report makes the same count.[^icj]', proofs=['judges_not_needed_for_appointment']),
 dict(slug='emergency-no-end', grade='model', fig=fig_emergency,
      title='An approved emergency has no end date',
      lede='Federal rule over a province under Article 234 ends within six months. An emergency under Article 232, once approved, has no time limit in the text.',
      plain=['A Proclamation of Emergency must be approved by a joint sitting of Parliament within two months. After that, the text sets no end date. It lasts until it is revoked, or until a majority of Parliament votes it down.',
             'This is not hypothetical: an emergency was declared in Khyber Pakhtunkhwa on 11 October 2026 and approved by a joint sitting of Parliament on 15 October.[^dawn-joint] The Law Minister said Article 232 sets no fixed maximum.[^arabnews]'],
      quotes=[('232', 'shall cease to be in force at the expiration of two months unless before the expiration of that period it has been approved by a resolution'),
              ('234', 'no such Proclamation shall in any case remain in force for more than six months')],
      caveat='We model the approval steps as one, and leave out the case of a dissolved National Assembly (Article 232(8)). One lawyer disputed the Law Minister’s reading.[^arabnews]',
      outside='Already argued over during the 2026 emergency.[^arabnews]', proofs=['emergency_has_no_sunset', 'governors_rule_bounded']),
 dict(slug='court-size', grade='model', fig=fig_court,
      title='The new constitutional court cannot be balanced at its current size',
      lede='The Federal Constitutional Court must have equal numbers of Judges from each Province. With seven Judges, that is impossible.',
      plain=['Article 175B requires the same number of Judges from each of the four Provinces, and at least one, but never more than a Province’s share, from Islamabad.',
             'Lean checks every possible size: a balanced court can have 5, 9, 10, 13, 14 or 15 Judges, but never 6, 7, 8, 11 or 12. The court now sits with seven.[^wiki-fcc]'],
      quotes=[('175B', 'shall have equal number of Judges from each Province and at least one Judge from Islamabad High Court'),
              ('175B', 'In no case the number of Judges from the Islamabad High Court shall exceed the numbers of Judges from a Province')],
      caveat='A second proviso says an unbalanced court can still work, so its decisions are not invalid. The breakdown by Province is from Wikipedia and may be out of date.[^wiki-fcc]',
      outside='We found nobody pointing this out.', proofs=['fcc_impossible_sizes']),
 dict(slug='immunity-and-treason', grade='reading', fig=fig_immunity,
      title='High treason by a former President could not be prosecuted',
      lede='Since 2025, a President cannot face criminal proceedings for life, and the treason article makes no exception.',
      plain=['The 27th Amendment changed Article 248 so that no criminal proceedings “whatsoever” can be brought against a President for life. The bar lifts only while a former President holds another public office.',
             'Article 6 makes subverting the Constitution high treason, but it does not override Article 248. Musharraf was convicted in 2019, when immunity still ended with the term.[^wiki-art6]'],
      quotes=[('248', 'No criminal proceedings whatsoever shall be initiated or continued against the President for his life and for a Governor during his term of office'),
              ('248', 'shall not apply during the period the President holds a public office after he ceases to be the President'),
              ('6', 'shall be guilty of high treason')],
      caveat='This is our reading: we assume no exception for treason can be read in. A court might find one.',
      outside='Commentary on the lifelong immunity[^nexus] does not discuss treason, and we found nobody who does.', proofs=['treason_unprosecutable']),
 dict(slug='border-veto', grade='reading', fig=fig_border,
      title='The provinces’ veto over their borders could be removed first',
      lede='A province must agree before its borders change. But the clause that says so could itself be repealed without asking any province.',
      plain=['Article 239(4) says an amendment that alters a province’s limits needs two-thirds of that Provincial Assembly. Repealing clause (4) alters no border, so on a plain reading it needs only Parliament’s usual two-thirds.',
             'A second amendment could then redraw a border with no provincial vote. Since 2025, Article 239(5) says no court may question any amendment.'],
      quotes=[('239', 'which would have the effect of altering the limits of a Province'),
              ('239', 'by the votes of not less than two-thirds of the total membership of the House'),
              ('239', 'no court shall have jurisdiction to call in question any amendment')],
      caveat='A court could hold that repealing the veto does itself “have the effect” of altering limits, or that federalism is a feature no amendment may destroy, as a majority of judges held in 2015.[^dba]',
      outside='New provinces are being debated in 2026;[^aqsher] we found nobody discussing this route.', proofs=['safeguard_is_self_removable']),
 dict(slug='right-to-information', grade='text', fig=fig_rights,
      title='An emergency lifts free speech but not the right to information',
      lede='Article 233 lists the rights that stop limiting the State in an emergency. The right to information, added in 2010, is not on the list.',
      plain=['During an emergency, Articles 15, 16, 17, 18, 19 and 24 (movement, assembly, association, trade, speech and property) stop limiting what the State can do.',
             'Article 19A, the right to information, was added in 2010[^cop-19a] and the list was never updated. So in an emergency you can be silenced, but you keep the right to ask for public information.'],
      quotes=[('233', '15, 16, 17, 18, 19, and 24'),
              ('19A', 'the right to have access to information in all matters of public importance')],
      caveat='Could be deliberate. The President can still suspend going to court to enforce it, by an Order under Article 233(2).',
      outside='Explainers on the 2026 emergency do not mention it.', proofs=['information_outlasts_speech']),
]

# ---------- EXPLAINED.md ----------

def proof_link(t):
    f, line = THEOREMS[t]
    return f'[`{t}`]({f}#L{line})'

def explained():
    o = ['# What a proof checker found in Pakistan’s Constitution', '',
         'We wrote parts of the Constitution as precise rules in [Lean](https://lean-lang.org), a program that checks',
         'proofs, and asked what follows. These are eight of the results, each with one picture. The full list of 24,',
         'with sources, is in [FINDINGS.md](FINDINGS.md).', '',
         '**How sure we are.** Every quotation below is checked against the official text, letter for letter: the',
         'project does not build if one is wrong. Each finding carries one of three labels:', '']
    o += [f'- **{n}.** {m}' for n, m in GRADES.values()]
    o += ['', 'None of this has been reviewed by a lawyer, and it is not legal advice. The text is the official Fourteenth',
          'Edition (November 2025, through the 27th Amendment).', '', '## Contents', '']
    o += [f'{i}. [{d["title"]}](#{d["slug"]})' for i, d in enumerate(F, 1)]
    for d in F:
        for a, q in d['quotes']:
            assert (a, q) in CHECKED, f'not a Lean-checked quotation: {a}: {q}'
            assert q in A[a], f'not in the text: {a}: {q}'
        for t in d['proofs']: assert t in THEOREMS, t
        name, meaning = GRADES[d['grade']]
        o += ['', f'<a id="{d["slug"]}"></a>', f'## {d["title"]}', '', f'*{name}.* {d["lede"]}', '',
              f'![{d["title"]}](figures/{d["slug"]}.svg)', ''] + [p + '\n' for p in d['plain']]
        o += ['**The words of the Constitution**', '']
        for a, q in d['quotes']:
            where, page = cite.locate(a, q)
            o += [f'> “{q}”  ', f'> — {where}, official text, {page}[^cop]', '']
        o += [f'**How sure we are.** {name}: {meaning} {d["caveat"]}', '',
              f'**Outside sources.** {d["outside"]} No court ruling settling it was found.', '',
              '**Proof.** ' + ', '.join(proof_link(t) for t in d['proofs']), '', '[Back to contents](#contents)']
    o += ['', '## How to check this yourself', '',
          '1. Download the official text from the link in the first note below, and check that its SHA-256 matches.',
          '   Every quotation gives its Article, clause and page: the PDF page as your viewer counts it, and the',
          '   number printed on the page.',
          '2. The project checks every quotation itself: `lake build` fails if any is not in the text, letter for',
          '   letter. [VERIFY.md](VERIFY.md) gives the full steps.',
          '3. News reports and commentary are cited with their date and the date we read them. Pages change;',
          '   if a link breaks, search for the title.', '', '## Sources', '']
    md = '\n'.join(o)
    return md + '\n' + cite.footnotes(md) + '\n'

def anchor(title):
    return re.sub(r'[^\w\- ]', '', title.lower()).replace(' ', '-')

def put(path, tag, body):
    s = path.read_text()
    a, b = f'<!-- {tag}:start -->', f'<!-- {tag}:end -->'
    assert s.count(a) == 1 and s.count(b) == 1, f'markers missing in {path.name}'
    path.write_text(s[:s.index(a) + len(a)] + '\n' + body + '\n' + s[s.index(b):])

def readme_block():
    o = []
    for i, d in enumerate(F, 1):
        name = GRADES[d['grade']][0]
        more = re.sub(r'\[\^[\w-]+\]', '', d['plain'][-1])   # footnotes live in EXPLAINED.md
        o += [f'### {i}. {d["title"]}', '', f'![{d["title"]}](figures/{d["slug"]}.svg)', '',
              f'{d["lede"]} {more}', '',
              f'*{name}.* [Full explanation, quotations and sources →](EXPLAINED.md#{anchor(d["title"])})', '']
    return '\n'.join(o).rstrip()

if __name__ == '__main__':
    put(ROOT / 'README.md', 'findings', readme_block())
    (ROOT / 'figures').mkdir(exist_ok=True)
    for d in F: (ROOT / 'figures' / f'{d["slug"]}.svg').write_text(d['fig']())
    (ROOT / 'EXPLAINED.md').write_text(explained())
    print(len(F), 'figures written to figures/, and EXPLAINED.md')
