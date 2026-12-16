#!/usr/bin/env python3
"""Extract SOMC Lesson Planner 2026 PDFs (Phase I-IV) into JSON assets."""
import json, re, sys, os
import pdfplumber

SRC = '/mnt/user-data/uploads/'
FILES = {
    1: 'f0eb2d7f05654e688cfebbe75c5b2629',
    2: 'f8fee4db37e54c67bf49926deec46545',
    3: '321ee90878384548885ce11361065b79',
    4: '367170b615044d11b9c4ba06e57edd49',
}
OUT = sys.argv[1] if len(sys.argv) > 1 else '/home/claude/out'
os.makedirs(OUT, exist_ok=True)

DAYS = ['saturday', 'sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday']
DAY_SHORT = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri']

SUBJ_IDS = {
    'anatomy': 'anatomy', 'physiology': 'physiology', 'biochemistry': 'biochemistry',
    'pharmacology': 'pharmacology', 'forensic medicine & toxicology': 'forensic',
    'pathology': 'pathology', 'microbiology': 'microbiology',
    'community medicine': 'community', 'medicine & allied subjects': 'medicine',
    'medicine': 'medicine', 'surgery & allied subjects': 'surgery', 'surgery': 'surgery',
    'obstetrics & gynaecology': 'obgyn', 'obstetrics': 'obgyn',
}
SUBJ_NAMES = {
    'anatomy': 'Anatomy', 'physiology': 'Physiology', 'biochemistry': 'Biochemistry',
    'pharmacology': 'Pharmacology', 'forensic': 'Forensic Medicine & Toxicology',
    'pathology': 'Pathology', 'microbiology': 'Microbiology',
    'community': 'Community Medicine', 'medicine': 'Medicine & Allied',
    'surgery': 'Surgery & Allied', 'obgyn': 'Obstetrics & Gynaecology',
}


def norm(s):
    return re.sub(r'\s+', ' ', (s or '').replace('\u200b', ' ')).strip()


LAST_PREFIX = {'v': ''}


def bullets(cell):
    """Split a cell into bullet items (each joined on one line).
    Text before the first bullet is stored in LAST_PREFIX['v'] (card/unit heading)."""
    LAST_PREFIX['v'] = ''
    if not cell:
        return []
    cell = cell.replace('\u200b', '')
    if '●' in cell:
        parts = cell.split('●')
        LAST_PREFIX['v'] = norm(parts[0])
        out = [norm(p) for p in parts[1:]]
        return [p for p in out if p]
    t = norm(cell)
    return [t] if t else []


# ---------------------------------------------------------------- time/slots
TIME_RE = re.compile(
    r'(\d{1,2}(?:[.:]\d{2})?)\s*(am|pm)?\s*(?:to|-|–)\s*(\d{1,2}(?:[.:]\d{2})?)\s*(am|pm)', re.I)


def fmt_t(x):
    x = x.replace('.', ':')
    if x.endswith(':00'):
        x = x[:-3]
    return x


def parse_time(text):
    m = TIME_RE.search(text)
    if not m:
        return None
    a, ap, b, bp = m.group(1), m.group(2), m.group(3), m.group(4).lower()
    ap = (ap or bp).lower()
    # "11 to 12 pm" style: start is am when start hour > end hour (e.g. 11 to 1 pm)
    try:
        ah = int(a.split('.')[0].split(':')[0]); bh = int(b.split('.')[0].split(':')[0])
        if not m.group(2) and bp == 'pm' and ah > bh and ah != 12:
            ap = 'am'
    except ValueError:
        pass
    return f'{fmt_t(a)} {ap}–{fmt_t(b)} {bp}' if ap != bp else f'{fmt_t(a)}–{fmt_t(b)} {bp}'


def days_in(text):
    """Return (list of dow, is_range) mentioned in text."""
    low = text.lower()
    found = []
    for m in re.finditer(r'saturday|sunday|monday|tuesday|wednesday|thursday|friday', low):
        found.append((m.start(), DAYS.index(m.group())))
    if not found:
        return [], False
    idx = [d for _, d in found]
    is_range = bool(re.search(r'(saturday|sunday|monday|tuesday|wednesday|thursday)\s*to\s*(sunday|monday|tuesday|wednesday|thursday|friday)', low))
    if is_range and len(idx) >= 2:
        a, b = idx[0], idx[1]
        return list(range(a, b + 1)), True
    return idx, False


def parse_hours(cell):
    """Parse a 'Teaching hours' cell → list of slot dicts {days:[dow]|[], time:str|None, text:str, flexible:bool}"""
    slots = []
    if not cell:
        return slots
    items = bullets(cell)
    for it in items:
        t = parse_time(it)
        d, is_range = days_in(it)
        if not d and not t:
            continue
        slots.append({'days': d, 'time': t, 'flex': is_range and len(d) >= 4, 'text': it})
    return slots


def slot_label(slots):
    out = []
    for s in slots:
        ds = s['days']
        if s['flex'] and ds:
            dl = f'{DAY_SHORT[ds[0]]}–{DAY_SHORT[ds[-1]]}'
        else:
            dl = ', '.join(DAY_SHORT[d] for d in ds)
        out.append(' · '.join(x for x in [dl, s['time']] if x))
    return '; '.join(out)


def expand_slots(slots):
    """Concrete weekly slots [(dow,time)] — excludes flexible ranges."""
    out = []
    for s in slots:
        if s['flex'] or not s['days']:
            continue
        for d in s['days']:
            out.append((d, s['time']))
    return out


# ------------------------------------------------------------------ events
DATE_RANGE = re.compile(r'(\d{2})\.(\d{2})\.(\d{2})\s*[-–]\s*(\d{2})\.(\d{2})\.(\d{2})')


def iso(d, m, y):
    return f'20{y}-{m}-{d}'


def classify_event(text):
    t = text.lower()
    if re.search(r'eid|puja', t):
        return 'holiday'
    if 'sports' in t:
        return 'holiday'
    if 'leave' in t:
        return 'leave'
    if 'card final' in t or 'ward final' in t:
        return 'cardfinal'
    if 'professional exam' in t:
        return 'professional'
    if 'term exam' in t or 'term examination' in t:
        return 'term'
    if 'item exam' in t:
        return 'item'
    if 'review' in t:
        return 'review'
    if 'feedback' in t:
        return 'feedback'
    return 'note'


WEEK_RE = re.compile(r'^\s*(?:Weak|Week)\s*(\d+)(?:\s*[-–]\s*(\d+))?\s*$', re.I)
WEEK_PREFIX = re.compile(r'^\s*(?:Weak|Week)\s*(\d+)(?:\s*[-–]\s*(\d+))?\s*(.*)$', re.I | re.S)
DAY_RE = re.compile(r'^\s*Day\s*(\d)\s*$', re.I)
QUARTER_RE = re.compile(r'(\d)\s*(?:st|nd|rd|th)\s*Quarter', re.I)


def split_title(topic):
    """Split a topic into (title, description)."""
    topic = norm(topic)
    m = re.match(r'^([^:]{9,70}):\s*(.+)$', topic)
    if m and m.group(2):
        return norm(m.group(1)), norm(m.group(2))
    if len(topic) > 90:
        m2 = re.match(r'^(.{20,90}?)[\-–,;]\s+(.*)$', topic)
        if m2:
            return norm(m2.group(1)), norm(m2.group(2))
    return topic, ''


class Builder:
    def __init__(self, phase):
        self.phase = phase
        self.subjects = {}
        self.classes = []
        self.events = {}
        self.notes = []
        self.dated = []
        self._cid = 0

    def add_subject(self, sid):
        self.subjects[sid] = {'id': sid, 'name': SUBJ_NAMES[sid]}

    def add_class(self, **kw):
        self._cid += 1
        kw['id'] = f'{self.phase}-{self._cid}'
        self.classes.append(kw)

    def add_event(self, week, week_to, etype, title, subject, start=None, end=None):
        key = (etype, title.lower(), week, week_to, start)
        ev = self.events.get(key)
        if ev is None:
            ev = {'week': week, 'weekTo': week_to, 'type': etype, 'title': title,
                  'subjects': [], 'start': start, 'end': end}
            self.events[key] = ev
        if subject and subject not in ev['subjects']:
            ev['subjects'].append(subject)


def global_week(w, offset):
    return w + offset


def handle_week_row(b, st, wk_from, wk_to, topic_cells, hours_cell, extra=None):
    """Create classes/events for one logical (week-range) row."""
    pass


def run_phase(phase):
    pdf = pdfplumber.open(f'{SRC}{FILES[phase]}.pdf')
    b = Builder(phase)
    st = {
        'subject': None, 'section': None, 'layout': None, 'offset': 0, 'dept': None,
        'unit': None, 'slots': [], 'slot_text': '', 'hours_raw': '', 'last_class': None,
        'last_week': None, 'histology': False,
    }

    def reset_subject(sid):
        st.update(subject=sid, section=None, layout=None, offset=0, dept=None, unit=None,
                  slots=[], slot_text='', hours_raw='', last_class=None, last_week=None,
                  histology=False)
        b.add_subject(sid)

    for pi, page in enumerate(pdf.pages):
        text = page.extract_text() or ''
        lines = [norm(l) for l in text.split('\n') if norm(l)]
        body = [l for l in lines if not re.match(r'^SOMC\s*2026\s*Page', l)]
        tables = page.extract_tables()
        # divider page for a subject
        if not tables and 1 <= len(body) <= 4 and pi >= 3:
            nm = norm(' '.join(body)).lower()
            key = None
            for k in SUBJ_IDS:
                if nm.startswith(k.split(' &')[0]):
                    key = SUBJ_IDS[k]
            if 'integrated teaching' in nm:
                st.update(subject=None, section=None, layout=None)
                continue
            if key:
                reset_subject(key)
                continue
        if pi < 3:
            continue
        # section headings
        heads = [l for l in body if l.startswith('❖')]
        if not heads and body and re.match(r'^(Tutorial|Practical|Lecture|Small group|Histology Class)', body[0], re.I) and len(body[0]) < 70 and tables:
            heads = [body[0]]
        if 'Histology Class Schedule' in text:
            st['histology'] = True
            heads = heads or ['Histology Class Schedule']
        sec_iter = iter(heads)
        if not tables:
            # text-only section pages (clinical teaching): store as notes
            if heads and st['subject']:
                b.notes.append({'subject': st['subject'], 'title': norm(heads[0].lstrip('❖')),
                                'lines': [l for l in body if not l.startswith('❖')]})
            continue
        cur_head = None
        for ti, t in enumerate(tables):
            if heads:
                try:
                    cur_head = norm(next(sec_iter).lstrip('❖'))
                except StopIteration:
                    cur_head = None
                if cur_head and cur_head != st['section']:
                    st.update(offset=0, slots=[], slot_text='', unit=None, last_class=None,
                              layout=None, dept=None, last_week=None, hours_raw='')
                    if 'histology' not in cur_head.lower():
                        st['histology'] = False
                st['section'] = cur_head or st['section']
            process_table(b, st, t, pi + 1)

    return b


def kind_for_section(sec, hist):
    s = (sec or '').lower()
    if hist:
        return 'histology'
    if 'lecture' in s:
        return 'lecture'
    if 'tutorial' in s or 'practical' in s or 'small group' in s:
        return 'tutorial'
    if 'integrated' in s:
        return 'integrated'
    return 'lecture'


def table_header_kind(t):
    h = [norm(c).lower() for c in t[0]]
    n = len(h)
    if h and h[0].startswith('sn'):
        return 'sn'
    if h[0].startswith('subject') and n == 4:
        return 'subj_week'
    if h[0].startswith('subject') and n == 5:
        return 'micro_tut'
    if h[0].startswith('subject') and n == 2:
        return 'index'
    if h[0].startswith('time') and n == 3:
        return 'week3'
    if h[0].startswith('time') and n == 4 and 'days' in h[1]:
        return 'dissect'
    if h[0].startswith('time') and n == 4:
        return 'community'
    if h[0] in ('date', 'component', 'category', 'small group', 'duration'):
        return 'notes_table'
    return None


def infer_layout(t, prev=None):
    n = len(t[0])
    if n == 3:
        return 'week3'
    if n == 5:
        return 'micro_tut'
    if n == 4:
        sample = [r for r in t if r and any(c for c in r)]
        for r in sample:
            c1 = norm(r[1]) if len(r) > 1 and r[1] else ''
            if WEEK_RE.match(c1):
                return 'subj_week'
            if DAY_RE.match(c1):
                return 'dissect'
        if prev in ('dissect', 'community', 'subj_week'):
            return prev
        return 'community'
    return None


def process_table(b, st, t, page_no):
    if not t:
        return
    hk = table_header_kind(t)
    if hk in ('index',):
        return
    if hk == 'notes_table':
        rows = [[norm(c) for c in r] for r in t]
        hdr = rows[0]
        lines = [' | '.join(x for x in r if x) for r in rows[1:] if any(r)]
        if st['subject']:
            b.notes.append({'subject': st['subject'], 'title': norm(st['section'] or 'Info'),
                            'header': hdr, 'lines': lines})
        return
    if hk == 'sn':
        for r in t[1:]:
            if not r or not r[1]:
                continue
            m = re.match(r'(\d{2})\.(\d{2})\.(\d{2})', norm(r[1]))
            if not m:
                continue
            b.dated.append({
                'date': iso(m.group(1), m.group(2), m.group(3)),
                'title': norm(r[2]) if len(r) > 2 else '',
                'disciplines': bullets(r[3]) if len(r) > 3 else [],
                'coordinator': norm(r[4]) if len(r) > 4 else '',
            })
        return
    if st['subject'] is None:
        return
    layout = hk or infer_layout(t, st['layout'])
    if hk:
        st['layout'] = hk
        data_rows = t[1:]
    else:
        st['layout'] = layout
        data_rows = t
    if layout is None:
        return
    for r in data_rows:
        r = list(r) + [None] * (5 - len(r))
        process_row(b, st, layout, r, page_no)


def process_row(b, st, layout, r, page_no):
    sid = st['subject']
    # section markers / quarter rows
    first = norm(r[0])
    mq = QUARTER_RE.search(first)
    if first and 'next year' in first.lower():
        st['offset'] = 52
    if mq and not any(norm(c) for c in r[1:]):
        return
    if first and not any(norm(c) for c in r[1:]) and not WEEK_RE.match(first):
        # unit/card heading (Thorax, Card 1, ...)
        st['unit'] = first
        return

    # normalise columns per layout
    dept = None
    week_cell = None
    day_cell = None
    topics_cell = None
    topics_cell2 = None
    hours_cell = None
    chapter = None
    if layout == 'week3':
        week_cell, topics_cell, hours_cell = r[0], r[1], r[2]
    elif layout == 'subj_week':
        dept = norm(r[0]) or None
        week_cell, topics_cell, hours_cell = r[1], r[2], r[3]
        if dept:
            if dept != st['dept']:
                st['offset'] = 0
                st['slots'] = []; st['slot_text'] = ''
            st['dept'] = dept
    elif layout == 'dissect':
        week_cell, day_cell, topics_cell, hours_cell = r[0], r[1], r[2], r[3]
    elif layout == 'community':
        week_cell, chapter, topics_cell, hours_cell = r[0], r[1], r[2], r[3]
    elif layout == 'micro_tut':
        d = norm(r[0])
        if d:
            if d != st['dept']:
                st['offset'] = 0
            st['dept'] = d
        week_cell, topics_cell, topics_cell2, hours_cell = r[1], r[2], r[3], r[4]
    else:
        return

    if hours_cell and norm(hours_cell):
        slots = parse_hours(hours_cell)
        st['hours_raw'] = norm(hours_cell)
        if slots:
            st['slots'] = slots
            st['slot_text'] = slot_label(slots)
        elif layout == 'dissect':
            st['slot_text'] = ''

    wk = norm(week_cell)
    day = norm(day_cell) if day_cell else ''
    topics = bullets(topics_cell)
    if layout == 'dissect' and wk and day and not DAY_RE.match(day) and not topics:
        topics = [day]; day = ''
    prefix = LAST_PREFIX['v']
    if prefix and layout in ('week3', 'subj_week') and not re.search(r'week', prefix, re.I):
        st['unit'] = prefix

    # continuation row (page break)
    if not wk and not day:
        if topics and st['last_class'] is not None:
            lc = st['last_class']
            lc['topics'].extend(topics)
        return

    mday = DAY_RE.match(day) if day else None
    mw = WEEK_RE.match(wk) if wk else None
    if wk and not mw:
        # "Week 6-7 Card final examination (Thorax) Superior extremity" or similar
        mp = WEEK_PREFIX.match(wk)
        if mp:
            w1 = int(mp.group(1)); w2 = int(mp.group(2)) if mp.group(2) else w1
            rest = norm(mp.group(3))
            if rest:
                topics = [rest] + topics
            mw = (w1, w2)
        else:
            return
    elif mw:
        w1 = int(mw.group(1)); w2 = int(mw.group(2)) if mw.group(2) else w1
    else:
        # Day row inheriting the previous week
        if st['last_week'] is None:
            return
        w1, w2 = st['last_week']
        w1 -= st['offset']; w2 -= st['offset']
    if wk:
        st['last_week'] = (w1 + st['offset'], w2 + st['offset'])
    gw1, gw2 = w1 + st['offset'], w2 + st['offset']
    if mday is not None and not wk:
        gw1, gw2 = st['last_week']

    kind = kind_for_section(st['section'], st['histology'])
    if layout == 'dissect':
        kind = 'dissection'
    if layout == 'micro_tut':
        kind = 'tutorial'

    # microbiology tutorial/practical: two classes per week in two columns
    if layout == 'micro_tut':
        c1 = norm(' '.join(bullets(topics_cell)))
        c2 = norm(' '.join(bullets(topics_cell2))) if topics_cell2 else ''
        full = norm(c1 + ' ' + c2)
        if classify_event(full) != 'note' and not re.search(r'tutorial|practical', full, re.I):
            et = classify_event(full)
            b.add_event(gw1, gw2, et, full, sid)
            st['last_class'] = None
            return
        made = False
        for ci, txt in enumerate([c1, c2]):
            if not txt:
                continue
            txt = re.sub(r'^Tutorial:\s*', '', txt)
            parts = re.split(r'\s*Practical:\s*', txt, maxsplit=1)
            tut = norm(parts[0]) or 'Practical'
            prac = norm(parts[1]) if len(parts) > 1 else ''
            is_item = bool(re.match(r'^Item', tut, re.I))
            for w in range(gw1, gw2 + 1):
                b.add_class(subject=sid, dept=st['dept'], kind='tutorial', week=w, weekTo=w,
                            dow=None, time=None, title=tut,
                            desc=('Practical: ' + prac) if prac else '', topics=[tut] + (['Practical: ' + prac] if prac else []),
                            unit=st['dept'], label=f'Class {ci + 1}', slot=st['slot_text'],
                            approx=False, exam='item' if is_item else None)
            st['last_class'] = b.classes[-1]
            made = True
        return

    # no bullets → event row
    is_event = False
    ev_text = ''
    if topics and not any('●' in (topics_cell or '') for _ in [0]) and layout != 'dissect':
        is_event = True
    if layout == 'dissect' and topics and not (topics_cell and '●' in topics_cell):
        is_event = True
    if is_event:
        full = norm(' '.join(topics))
        # category-style rows (Tutorial / PBL / Skill Lab) in small group tables are classes
        etype = classify_event(full)
        if etype == 'note':
            b.add_class(subject=sid, dept=st['dept'], kind=kind, week=gw1, weekTo=gw2, dow=None,
                        time=None, title=full, desc='', topics=[full], unit=st['unit'],
                        label=None, slot=st['slot_text'], approx=False, exam=None)
            st['last_class'] = b.classes[-1]
        else:
            dm = DATE_RANGE.search(full)
            start = end = None
            title = full
            if dm:
                start = iso(dm.group(1), dm.group(2), dm.group(3))
                end = iso(dm.group(4), dm.group(5), dm.group(6))
                title = norm(DATE_RANGE.sub('', full).replace('()', ''))
                title = norm(title.strip('() '))
            if etype == 'cardfinal' and layout == 'dissect':
                title = title
            b.add_event(gw1, gw2, etype, title, sid, start, end)
            st['last_class'] = None
        return

    if not topics:
        return

    # second tutorial column (micro tutorials: 2 classes/week)
    topic_sets = [topics]
    if layout == 'micro_tut' and topics_cell2:
        topic_sets.append(bullets(topics_cell2))
        # keep as a single block list so both classes show
    if layout == 'micro_tut':
        merged = []
        for i, ts in enumerate(topic_sets):
            if ts:
                merged.append(f'Class {i + 1}: ' + ' '.join(ts))
        topics = merged

    # item exam style
    exam = None
    if topics and all(re.match(r'^item exam', x, re.I) for x in topics[:1]):
        exam = 'item'
    if layout == 'dissect' and re.match(r'^item exam', topics[0], re.I):
        exam = 'item'

    slots = st['slots']
    exp = expand_slots(slots)
    label = None
    dow = None
    time = None
    approx = False
    if layout == 'dissect':
        label = f'Day {mday.group(1)}' if mday else None
        if mday:
            dn = int(mday.group(1))
            dow = dn - 1  # Day 1 = Saturday … Day 5 = Wednesday
            time = '10:30 am–12:30 pm / 12:30–2:30 pm'
        b.add_class(subject=sid, dept=st['dept'], kind='dissection', week=gw1, weekTo=gw2,
                    dow=dow, time=time, title=split_title(topics[0])[0],
                    desc=' '.join(topics) if len(topics) > 1 else split_title(topics[0])[1],
                    topics=topics, unit=st['unit'], label=label, slot='Sat–Wed · Day ' +
                    (mday.group(1) if mday else '?'), approx=True, exam=exam)
        st['last_class'] = b.classes[-1]
        return

    # lecture/tutorial: map topics to concrete weekly slots when counts allow
    n, m = len(topics), len(exp)
    if kind in ('lecture',) and m >= 1 and n >= 1 and (n == m or n == 1 or (n > m)):
        # assign
        if n == m:
            groups = [[topics[i]] for i in range(m)]; apx = False
        elif n == 1:
            groups = [[topics[0]] for _ in range(m)]; apx = False
        else:
            groups = [topics[(j * n) // m:((j + 1) * n) // m] for j in range(m)]; apx = True
        for j, g in enumerate(groups):
            dow_j, time_j = exp[j]
            title, desc = split_title(g[0])
            if len(g) > 1:
                desc = '; '.join(g[1:]) if not desc else desc + '; ' + '; '.join(g[1:])
            for w in range(gw1, gw2 + 1):
                b.add_class(subject=sid, dept=st['dept'], kind=kind, week=w, weekTo=w, dow=dow_j,
                            time=time_j, title=title, desc=desc, topics=g, unit=norm(chapter) or st['unit'],
                            label=None, slot=st['slot_text'], approx=apx, exam=None)
            st['last_class'] = b.classes[-1]
        return
    # week-level entry (no safe day mapping)
    for w in range(gw1, gw2 + 1):
        title, desc = split_title(topics[0])
        if len(topics) > 1:
            desc = '; '.join(topics[1:]) if not desc else desc + '; ' + '; '.join(topics[1:])
        if chapter and kind == 'lecture':
            title = f'{norm(chapter)}'
            desc = ' · '.join(topics)
        b.add_class(subject=sid, dept=st['dept'], kind=kind, week=w, weekTo=w, dow=None, time=None,
                    title=title, desc=desc, topics=topics, unit=norm(chapter) or st['unit'], label=None,
                    slot=st['slot_text'], approx=False, exam=exam)
    st['last_class'] = b.classes[-1]


def finish(b):
    # merge duplicate events (same type/week-range/normalised title)
    merged = {}
    for ev in b.events.values():
        key = (ev['type'], ev['week'], ev['weekTo'], re.sub(r'[^a-z]', '', ev['title'].lower())[:18])
        m = merged.get(key)
        if m is None:
            merged[key] = dict(ev)
            merged[key]['subjects'] = list(ev['subjects'])
        else:
            for sub in ev['subjects']:
                if sub not in m['subjects']:
                    m['subjects'].append(sub)
            if not m['start'] and ev['start']:
                m['start'], m['end'] = ev['start'], ev['end']
    evs = list(merged.values())
    for e in evs:
        e['title'] = re.sub(r'\bpuja\b', 'Puja', e['title'])
        if e['title'].lower().startswith('durga'):
            e['title'] = 'Durga Puja'
    evs.sort(key=lambda e: (e['week'], e['type']))
    if b.phase == 1:
        b.notes.insert(0, {'subject': 'anatomy', 'title': 'Small group teaching (Tutorial, Dissection, Demonstration)',
            'lines': ['Tutorial class: 1 hour, 8 to 9 am, two days a week (every Monday & Tuesday).',
                      'Dissection & demonstration class: 2 hours, either 10.30 am to 12.30 pm or 12.30 pm to 2.30 pm, five days a week.',
                      'Histology: 1 day/week (2 hours).']})
    return {
        'phase': b.phase,
        'subjects': list(b.subjects.values()),
        'classes': b.classes,
        'events': evs,
        'notes': b.notes,
        'dated': b.dated,
    }


if __name__ == '__main__':
    for ph in (1, 2, 3, 4):
        b = run_phase(ph)
        data = finish(b)
        with open(f'{OUT}/phase{ph}.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, separators=(',', ':'))
        print(f'Phase {ph}: {len(data["classes"])} classes, {len(data["events"])} events, '
              f'{len(data["notes"])} notes, {len(data["dated"])} dated, subjects='
              f'{[s["id"] for s in data["subjects"]]}')
