"""Official PDF -> data/articles.json: the words of every Article, without footnotes,
footnote markers, side-notes or page headers.

Usage: python3 -I tools/extract.py CoP27thA.pdf [folder containing pypdf]

Side-notes are Arial or set to the left of the text block; footnotes are in small type below
a rule. Both are told apart by typeface and position, not by guessing at the words.
"""
import hashlib, json, logging, re, sys
from pathlib import Path
if len(sys.argv) > 2: sys.path.append(sys.argv[2])
import pypdf
logging.disable(50)
ROOT = Path(__file__).resolve().parent.parent
PDF = Path(sys.argv[1])
r = pypdf.PdfReader(str(PDF))
dropped = []
# the one table set in small type: Article 106(1)
KEEP = {(81, 'table'): r'.*(General seats|Balochistan|Khyber|Punjab|Sindh|\d+ +\d+)'}

def page_text(pg, n):
    chunks = []
    def v(t, cm, tm, fd, fs):
        if t.strip(): chunks.append((tm[4], tm[5], abs(fs * (tm[0] or 1)), (fd or {}).get('/BaseFont', ''), t))
    pg.extract_text(visitor_text=v)
    rule = [y for x, y, s, f, t in chunks if re.match(r'\s*[_–]{20,}', t)]
    # a rule opens the footnotes only if small type starting with a footnote number follows it;
    # the rules around the table in Article 106 do not
    rule = [q for q in rule if any(0 < q - y < 14 and s < 9 and re.match(r'\s*\d', t) for x, y, s, f, t in chunks)]
    low = max(rule) if rule else -1
    out, last = [], None
    for x, y, s, f, t in chunks:
        if 'CONSTITUTION OF PAKISTAN' in t:
            if m := re.search(r'\b(\d{1,3})\b', t): printed[n] = int(m[1])   # the printed page number sits in the running head
            continue
        if re.match(r'\s*[_–]{5,}', t): continue
        if low > 0 and y <= low + 1: continue                 # footnotes
        if 'Arial' in f and s < 9.5: continue                 # side-notes
        if re.match(r'\s*\d{0,2}\s?(Subs|Ins|ins|Added|New clause|The words? )\b.{0,3}(by|ibid|.*omitted|$)', t) and s < 9: continue   # a footnote on a page with no rule
        if s < 9 and (n, 'table') in KEEP and re.match(KEEP[n, 'table'], t): s = 10
        if s < 9 and not 5 <= s <= 6.5:   # 5.5 is a raised footnote marker, with body text after it
            if not re.fullmatch(r'\s*\d{0,2}\s*[\[\]*]*\s*', t): dropped.append((n, round(x), round(s, 1), t.strip()))
            continue
        if last is not None and abs(y - last) > 4 and out and not out[-1].endswith('\n'): out.append('\n')
        out.append(t); last = y
    return ''.join(out)

printed = {}
pages = [page_text(p, i + 1) for i, p in enumerate(r.pages)]
full = '\n'.join(pages)
start = [m.start() for m in re.finditer(r'PREAMBLE', full)][-1] if 'PREAMBLE' in full else 0
body = full[start:]
stop = re.search(r'(?m)^\s*(?:\d\[)?ANNEX', body)
body = body[:stop.start()]
toc = json.load(open(ROOT / 'data' / 'toc.json'))
pos, marks, missing = 0, [], []
for a, _ in toc:
    m = re.compile(r'(?m)^[ \t]*(?:\d{0,2}\s*\[+)*' + a + r'\s*\.(?!\d)').search(body, pos)
    if not m:  # a footnote marker run into the number, as in "1272." for 272
        m = re.compile(r'(?m)^[ \t]*\d' + a + r'\s*\.(?!\d)').search(body, pos)
        if m and m.start() - pos > 9000: m = None
    if not m: missing.append(a); continue
    marks.append((a, m.start(), m.end())); pos = m.end()

def clean(t):
    t = re.sub(r'(?m)^\s*(\d{0,2}\s*\*\s*)+(\*\s*)*$', '', t)
    t = re.sub(r'\d{0,2}\s*\*(\s+\*)*', ' ', t)
    t = re.split(r'(?m)^\s*(?:\d{0,2}\[?)?(?:PART\s+[IVX]+\s*$|C\s?HAPTER\s+\d)', t)[0]
    t = re.sub(r'(?<![\w.])\d{1,2}\s?\[', '', t).replace('[', '').replace(']', '')
    t = re.sub(r'(\w) ?- ?\n\s*(\w)', r'\1-\2', t)
    t = re.sub(r'[_–]{5,}', ' ', t)
    t = re.sub(r'\s+', ' ', t).strip()
    return re.sub(r'\s+([,;:.)])', r'\1', t)

arts = {}
words = set(re.findall(r'[a-z]+', full.lower()))

def unhyphen(m):
    j = m[1] + m[2]
    return j if j.lower() in words else m[0]

for i, (a, s, e) in enumerate(marks):
    end = marks[i + 1][1] if i + 1 < len(marks) else e + 3000
    arts[a] = re.sub(r'\b([A-Za-z]+)-([a-z]+)\b', unhyphen, clean(body[e:end]))
# Four footnotes are set in body type. Remove exactly those words, and fail if they are not there.
for a, w in [('242', '2Ins. by P.O. No. 14 of 1985, Art. 2 and Sch. '),
             ('249', '1Subs. by the Constitution (Twenty-Seventh Amdt.) Act, 2025 (32 of 2025), s.52, for '),
             ('260', '1 6New defination “technocrat” ins. by Act No. 32 of 2025, s.53. '),
             ('250', '1The words and comma “a Governor,” omitted by the Constitution (First Amdt.) Act, ')]:
    assert arts[a].count(w) == 1, a
    arts[a] = arts[a].replace(w, '')
# Page text, so a citation can give the page a quotation is on (body text only, as on the page).
json.dump({'printed_page': {str(k): v for k, v in sorted(printed.items())}, 'pages': pages},
          open(ROOT / 'data' / 'pages.json', 'w'), ensure_ascii=False)
json.dump({'source': 'https://www.pakp.gov.pk/wp-content/uploads/2024/07/CoP27thA.pdf',
           'sha256': hashlib.sha256(PDF.read_bytes()).hexdigest(), 'articles': arts},
          open(ROOT / 'data' / 'articles.json', 'w'), indent=1, ensure_ascii=False)
print(len(r.pages), 'pages;', len(arts), 'articles; not found:', missing)
print('small-type text dropped from body:', len(dropped)); [print('  ', d) for d in dropped if not re.search(r'Subs|ubs\.|Ins|Added|ibid|Act|Sch|footnote|supra|P\.\s?O|See|Amdt|^.{0,8}$', d[3])]
