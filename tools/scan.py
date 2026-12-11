"""Look for faults in the text: data/articles.json -> data/scan.json.

Everything here is a CANDIDATE. A person must read it before it is called a fault; the ones that
survived are in Pakistan/Faults.lean.
"""
import difflib, json, re
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
A = json.load(open(ROOT / 'data' / 'articles.json'))['articles']
TOC = dict(json.load(open(ROOT / 'data' / 'toc.json')))
gone = {a for a, t in TOC.items() if not t} | {a for a, t in A.items() if re.match(r'^.{0,60}Omitted', t)}
out = {'missing_article': [], 'missing_clause': [], 'mirror': [], 'spelling': []}

def has_clause(a, c): return re.search(r'(?:^|[\s.:;])\(%s\)' % re.escape(c), re.sub(r'(?:clauses?|paragraphs?|and|or|to) \(%s\)' % re.escape(c), '', A[a])) is not None
refs = 0
for a, t in A.items():
    if a in gone: continue
    for m in re.finditer(r'\bArticles? (\d+[A-Z]*)', t):
        refs += 1
        if m[1] not in TOC or m[1] in gone: out['missing_article'].append((a, m[1], t[max(0, m.start()-90):m.end()+30]))
    for m in re.finditer(r'clauses? \((\d+[A-Z]*)\)(?:,? (?:to|and|or) \((\d+[A-Z]*)\))?( of (?:the |that |this |said )?(?:Article (\d+[A-Z]*)|Article)?)?', t):
        target = m[4] or (None if m[3] else a)
        if target is None or target not in A: continue
        for c in (m[1], m[2]):
            if c and not has_clause(target, c): out['missing_clause'].append((a, target, c, t[max(0, m.start()-60):m.end()+40]))

PAIRS = [('53','108'),('55','127'),('58','112'),('48','105'),('73','115'),('75','116'),('76','117'),('77','127'),('80','120'),('82','122'),
 ('83','123'),('84','124'),('85','125'),('86','126'),('89','128'),('90','129'),('91','130'),('92','132'),('94','133'),('95','136'),('97','137'),
 ('98','138'),('99','139'),('100','140'),('43','103'),('46','131'),('52','107'),('68','114'),('166','167'),('179','175I'),('180','175J'),('181','175K'),('177','175C'),('178','175D'),('188','175G')]
SUB = [('Majlis-e-Shoora (Parliament)','ASSEMBLY'),('National Assembly','ASSEMBLY'),('Provincial Assembly','ASSEMBLY'),('Chief Minister','HEAD'),('Prime Minister','HEAD'),
 ('President','STATE'),('Governor','STATE'),('Provincial','GOVT'),('Federal Constitutional Court','COURT'),('Supreme Court','COURT'),('Federal','GOVT'),('Federation','UNIT'),('Province','UNIT')]
def norm(t):
    for x, y in SUB: t = t.replace(x, y)
    return re.findall(r"[\w'-]+", t)
for f, p in PAIRS:
    if f not in A or p not in A: continue
    x, y = norm(A[f]), norm(A[p])
    s = difflib.SequenceMatcher(None, x, y, autojunk=False)
    d = [(' '.join(x[i:j]), ' '.join(y[k:l])) for o, i, j, k, l in s.get_opcodes() if o != 'equal']
    out['mirror'].append((f, p, round(s.ratio(), 2), d))
try: D = {w.strip().lower() for w in open('/usr/share/dict/words')}
except OSError: D = set()
from collections import Counter
cnt = Counter(w for t in A.values() for w in re.findall(r'\b[a-z]{5,}\b', t))
def known(w): return any(v in D for v in (w, w[:-1], w[:-2], w[:-2]+'e', w[:-3], w[:-3]+'e', w[:-3]+'y', w.replace('our','or'), w.replace('is','iz'), w[:-1]+'e', w[:-4]))
out['spelling'] = [(w, [a for a in A if re.search(r'\b%s\b' % w, A[a])]) for w, c in cnt.items() if c <= 2 and D and not known(w)]
json.dump(out, open(ROOT / 'data' / 'scan.json', 'w'), indent=1, ensure_ascii=False)
print(refs, 'article references;', {k: len(v) for k, v in out.items()})
