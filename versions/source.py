"""Read the repository's public accounting inputs without executing any source."""
import hashlib
import json
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent


def require(ok, message):
    if not ok:
        raise ValueError(message)


def unique(pairs):
    obj = dict(pairs)
    require(len(obj) == len(pairs), 'Duplicate JSON key')
    return obj


def read(path):
    return json.loads(path.read_text(encoding='utf-8'), object_pairs_hook=unique)


POLICY = read(HERE / 'policy.json')


def digest(obj):
    data = json.dumps(obj, ensure_ascii=False, sort_keys=True, separators=(',', ':'), allow_nan=False)
    return hashlib.sha256(data.encode()).hexdigest()


def manifest(root):
    # Track shared definitions, tests, toolchain and semantic inputs even outside indexed blocks.
    paths = [root / 'lean-toolchain', *root.glob('*.lean')]
    for folder in ('Cases', 'Gaap', 'Pilot100', 'Formalization', 'lab', 'tests'):
        paths.extend(p for p in (root / folder).rglob('*.lean')
                     if not p.relative_to(root).as_posix().startswith('Cases/generated/'))
    paths.extend(root / 'data' / name for name in
                 ['terms.json', 'bindings.json', 'rules.json', 'schema.json',
                  'decisions.txt', 'relations.json', 'occurrences.json'])
    return {p.relative_to(root).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
            for p in sorted(paths) if p.is_file()}


def style(code, name, paragraph):
    """Check the documented, intentionally small subset. Lean still checks types and proofs."""
    identifier = POLICY['identifier']
    require(re.fullmatch(identifier, name), f'{name}: use lowerCamelCase')
    require('\t' not in code and all(s.rstrip() == s for s in code.splitlines()),
            f'{name}: use spaces and remove trailing whitespace')
    require(not re.search(r'\b(sorry|sorryAx|admit|axiom|unsafe)\b', code), f'{name}: unchecked code')
    defs = re.findall(r'^def (.+)$', code, re.M)
    require(len(defs) == 1 and defs[0].startswith(name + ' ') and defs[0].endswith(' :='),
            f'{name}: one def, put the body on the next line')
    require(re.search(r'^def .+ :=\n  \S', code, re.M), f'{name}: indent first body line by two spaces')
    for group in re.findall(r'\(([^():]+) : ', defs[0]):
        require(all(re.fullmatch(identifier, x) for x in group.split()), f'{name}: binder names')
    if paragraph:
        cases = [s for s in code.splitlines() if s.startswith('example ')]
        lhs = set()
        for s in cases:
            m = re.fullmatch(r'example : ' + name + r' (.+?) = .+ := by decide', s)
            require(m, f'{name}: use one-line decidable examples')
            lhs.add(' '.join(m[1].split()))
        require(len(lhs) >= POLICY['minExamples'], f'{name}: use distinct test inputs')


def header(code, key, required=True):
    values = re.findall(r'^-- ' + key + r': (.+)$', code, re.M)
    if not values and not required:
        return ''
    require(len(values) == 1 and values[0].strip(), 'Expected one -- ' + key + ': ...')
    return values[0].strip()


def paragraphs(root, terms, demo_names):
    pilot = root / 'Pilot100/Rules.lean'
    files = sorted((root / 'Formalization/Rules').rglob('*.lean'))
    refs = {}
    if pilot.exists():
        files.insert(0, pilot)
        table = (pilot.parent / 'README.md').read_text(encoding='utf-8')
        for key, label, url in re.findall(r'\[([\dA-Z-]+)\]\(Rules.lean#.*?\[([^]]+)\]\((https://[^)]+)\)', table):
            require(key not in refs, f'Duplicate citation {key}')
            refs[key] = dict(label=label, url=url)
    for path in files:
        rel = path.relative_to(root).as_posix()
        require(not path.is_symlink(), rel)
        src = path.read_text(encoding='utf-8')
        if path == pilot:
            namespace = 'Pilot100'
        else:
            match = re.fullmatch(POLICY['extension'], rel)
            require(match, f'{rel}: use an UpperCamelCase file name')
            namespace = POLICY['namespace'] + match[1]
        require(re.findall(r'^namespace (.+)$', src, re.M) == [namespace]
                and src.rstrip().endswith('\nend ' + namespace), f'{rel}: namespace {namespace}')
        parts = re.split(r'(?m)(?=^-- ASC )', src.rsplit('\nend ' + namespace, 1)[0])[1:]
        require(parts and len(parts) == len(re.findall(r'^def ', src, re.M)), f'{rel}: unindexed def')
        for block in parts:
            code = block.rstrip('\n') + '\n'
            match = re.match(r'-- ASC (' + POLICY['paragraphId'] + r') · (.+)\n', code)
            require(match, f'{rel}: invalid ASC marker')
            key, title = match.groups()
            decl = re.search(r'^def (\S+) ', code, re.M)
            require(decl, f'{key}: no def')
            style(code, decl[1], True)
            if path == pilot:
                require(key in refs, f'{key}: missing Pilot100 source')
                source = refs[key]
            else:
                lead = code[:decl.start()]
                positions = []
                for field in POLICY['requiredHeaders']:
                    header(lead, field)
                    positions.append(lead.index('-- ' + field + ': '))
                require(positions == sorted(positions), f'{key}: follow the standard header order')
                url = header(code, 'Source')
                require(re.fullmatch(r'https://\S+', url), f'{key}: need source URL')
                source = dict(url=url)
            explicit = header(code, 'Terms', required=False)
            deps = set()
            if explicit and not re.fullmatch(r'none \(\S.*\)', explicit):
                links = [k.strip() for k in explicit.split(',')]
                require(len(set(links)) == len(links) and all(k in terms for k in links),
                        f'{key}: duplicate or unknown Terms ID')
                deps.update(links)
            for fn in re.findall(r'\bUSGAAP\.(\w+)', code):
                if fn in demo_names:
                    deps.add(demo_names[fn])
            yield key, dict(kind='paragraph', path=rel, title=title, source=source,
                            name=decl[1], code=code, links=sorted(deps))


def extract(root=ROOT):
    terms = read(root / 'data/terms.json')
    items = {}
    for key, t in terms.items():
        require(re.fullmatch(POLICY['termId'], key) and t['id'] == key, f'Invalid term {key}')
        require(all(t[k].strip() for k in ('zh', 'en', 'note')) and t['refs'] and
                all(r['cite'].strip() and r['url'].startswith('https://') for r in t['refs']),
                f'{key}: missing explanation or citation')
        items[key] = dict(kind='term', path='data/terms.json', term=t)
    src = (root / 'USGAAP.lean').read_text(encoding='utf-8')
    bindings = read(root / 'data/bindings.json')
    names = {}
    for rule in read(root / 'data/rules.json'):
        key = 'R%02d' % rule['i']
        name = rule['name']
        match = re.search(r'^-- ' + key + r' .+?^def ' + re.escape(name) +
                          r' .*?(?=\n\n|\Z)', src, re.M | re.S)
        require(match and key not in items and name not in names, f'{key}: invalid rule definition')
        code = match[0] + '\n'
        style(code, name, False)
        args = [b for b in bindings if b['pos'].startswith(key + '.')]
        links = sorted({t for b in args for t in b['links']})
        require(set(links) <= terms.keys(), f'{key}: unknown term')
        names[name] = key
        items[key] = dict(kind='demo', path='USGAAP.lean', rule=rule, bindings=args,
                          code=code, links=links)
    for key, info in paragraphs(root, terms, names):
        require(key not in items, f'Duplicate paragraph {key}')
        items[key] = info
    return items, manifest(root)
