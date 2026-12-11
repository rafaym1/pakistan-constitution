"""Check every page citation against the official PDF itself.

    python3 tools/check_citations.py CoP27thA.pdf      (needs: pip install pypdf)

1. The PDF must be the exact file cited (same SHA-256).
2. Every quotation the project uses (data/quotes.tsv and the `cite` lines of Pakistan/Faults.lean)
   must start on the PDF page we cite for it. Footnote numbers, brackets, spaces and line breaks
   are ignored, because the PDF prints them inside the text.
"""
import hashlib, json, re, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import cite
import logging, pypdf
logging.getLogger("pypdf").setLevel(logging.ERROR)   # silence font warnings

ROOT = Path(__file__).resolve().parent.parent
pdf = Path(sys.argv[1])
want = json.load(open(ROOT / 'data' / 'articles.json'))['sha256']
got = hashlib.sha256(pdf.read_bytes()).hexdigest()
if got != want: sys.exit(f'wrong file: SHA-256 {got}, expected {want}')

pages = [p.extract_text() or '' for p in pypdf.PdfReader(pdf).pages]
L = lambda s: re.sub(r'[^a-z]', '', re.sub(r'\d', '', s.lower()))
quotes = [tuple(l.split('\t')) for l in (ROOT / 'data' / 'quotes.tsv').read_text().splitlines()]
quotes += re.findall(r'^cite \w+ : art(\w+) says "(.*)"$', (ROOT / 'Pakistan' / 'Faults.lean').read_text(), re.M)
bad = 0
for a, w in quotes:
    where, page = cite.locate(a, w)
    n = int(re.match(r'PDF p\. (\d+)', page)[1])
    here, both = L(pages[n - 1]), L(pages[n - 1] + (pages[n] if n < len(pages) else ''))
    if not (L(w)[:40] in here and L(w) in both):
        bad += 1; print(f'NOT ON {page}: {where}: {w}')
print(f'SHA-256 matches. {len(quotes)} quotations: {len(quotes) - bad} on the cited page, {bad} not.')
sys.exit(1 if bad else 0)
