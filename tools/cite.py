"""Citations shared by gen_findings.py and gen_figures.py.

`locate(article, words)` says where quoted words are: the clause, and the page of the official PDF.
`footnotes(markdown)` returns the Markdown footnote definitions for every `[^key]` the text uses,
from data/sources.json. Both stop with an error rather than cite something they cannot find.
"""
import json, re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ARTICLES = json.load(open(ROOT / 'data' / 'articles.json'))['articles']
_P = json.load(open(ROOT / 'data' / 'pages.json'))
SOURCES = json.load(open(ROOT / 'data' / 'sources.json'))

def _letters(s): return re.sub(r'[^A-Za-z]', '', s).lower()

# all pages run together, letters only, with where each page starts
_starts, _all = [], []
for _t in _P['pages']:
    _starts.append(sum(map(len, _all))); _all.append(_letters(_t))
_ALL = ''.join(_all)

def page_of(words, near=0):
    """The 1-based PDF page on which `words` start (searching from page `near`)."""
    i = _ALL.find(_letters(words), _starts[max(near - 1, 0)])
    assert i >= 0, f'not found in the PDF pages: {words}'
    return max(n for n, s in enumerate(_starts, 1) if s <= i)

def printed(n): return _P['printed_page'].get(str(n))

def clause_of(article, words):
    t = ARTICLES[article]; i = t.find(words)
    assert i >= 0, f'not in Article {article}: {words}'
    marks = list(re.finditer(r'(?:^|[.:;—–\]] )\((\d+[A-Z]*)\) ', t[:i + 8]))   # a quotation may itself start with its clause number
    return marks[-1][1] if marks else None

def article_page(article):
    t = ARTICLES[article]
    return page_of(t[:80])

def locate(article, words):
    c = clause_of(article, words)
    n = page_of(words, article_page(article))
    where = f'Article {article}' + (f'({c})' if c else '')
    pp = printed(n)
    return where, f'PDF p. {n}' + (f' (printed p. {pp})' if pp else '')

def footnotes(md):
    seen, order, todo = set(), [], re.findall(r'\[\^([\w-]+)\]', md)
    while todo:
        k = todo.pop(0)
        if k in seen: continue
        assert k in SOURCES, f'no source for [^{k}]'
        seen.add(k); order.append(k)
        todo += re.findall(r'\[\^([\w-]+)\]', SOURCES[k]['cite'])
    out = []
    for k in order:
        s = SOURCES[k]
        out.append(f'[^{k}]: {s["cite"]}' + (f' <{s["url"]}>' if s['url'] else ''))
    return '\n'.join(out)
