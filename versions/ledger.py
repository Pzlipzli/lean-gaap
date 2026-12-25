"""Append-only public receipts. All timestamps refer to the project, never to ASC applicability."""
from datetime import date, datetime, timezone
import json
from pathlib import Path
import re
import subprocess
import tempfile

from source import POLICY, ROOT, digest, extract, header, read, require

ORIGINS = [
    '6ba21b61887901d046ce7f1f08dc6266a90e1bdd',
    '38db74fda4339225c88df459eaa9d22cedbd14ec',
    'e868274c8ab8d43f079da8cb6b473c324cbd2938',
    '808e4d9ef803ccc67b1305a8e23d9bbf9ad11df5',
    'e334ba5a6461371c0cd7461220849c687f91f311',
]
ANCHOR = 'f527116b55ff564240c268294932ded4046f779257e105d354d2d70ee9b3c025'
HISTORY = ROOT / POLICY['history']


def git(*args):
    return subprocess.check_output(['git', '-C', str(ROOT), *args])


def encoding(obj):
    return json.dumps(obj, ensure_ascii=False, indent=2, sort_keys=True, allow_nan=False) + '\n'


def filename(n):
    return f'{n:06d}.json'


def check_base(base, folder=HISTORY):
    sha = git('rev-parse', '--verify', '--end-of-options', base + '^{commit}').decode().strip()
    paths = git('ls-tree', '-r', '--name-only', sha, POLICY['history']).decode().splitlines()
    for path in paths:
        actual = folder / Path(path).name
        require(actual.is_file() and actual.read_bytes() == git('show', sha + ':' + path),
                'Published receipt changed or removed: ' + path)
    print(f'Compared {len(paths)} published batches with {sha[:12]}')


def origin(commit):
    # Replay selected data and Lean text only. Never import or run code from historical commits.
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        for name in git('ls-tree', '-r', '--name-only', commit).decode().splitlines():
            if name.endswith('.lean') or name.startswith('data/') or name in ('lean-toolchain', 'Pilot100/README.md'):
                require(not Path(name).is_absolute() and '..' not in Path(name).parts, name)
                out = root / name
                out.parent.mkdir(parents=True, exist_ok=True)
                out.write_bytes(git('show', commit + ':' + name))
        return extract(root)


def text(value):
    return isinstance(value, str) and value.strip() and value.strip().lower() not in ('todo', 'tbd', '?', '待填')


def valid_date(s):
    require(re.fullmatch(r'\d{4}-\d{2}-\d{2}', s), 'Use YYYY-MM-DD')
    return date.fromisoformat(s)


def validate_note(note, legacy):
    if legacy:
        require(note == {'kind': 'import', 'review': 'unreviewed', 'windows': []}, 'Invalid import')
        return
    require(note['kind'] in POLICY['changeKinds'] and text(note['reason']), 'Specify change kind and reason')
    require(note['review'] in POLICY['reviewStates'], 'Invalid review state')
    require(isinstance(note['windows'], list), 'windows must be a list')
    require(text(note['edition']) and re.fullmatch(r'https://\S+', note['citation']),
            'Identify source edition and public URL')
    valid_date(note['checkedOn'])
    for w in note['windows']:
        require(all(text(w[k]) for k in ('entity', 'basis', 'transition', 'earlyAdoption')), 'Incomplete window')
        start = valid_date(w['from'])
        require(w['until'] is None or start < valid_date(w['until']), 'Window end must be after start')
    if note['kind'] in ('amendment', 'retirement'):
        require(text(note.get('authority')) and text(note.get('effect')),
                'Identify amendment authority and its effect on this item')
    if note['review'] == 'reviewed':
        require(note['windows'] and text(note.get('reviewer')) and
                re.fullmatch(r'https://\S+', note.get('reviewEvidence', '')),
                'Reviewed entries need applicability, public reviewer and review evidence')
    else:
        require(not note.get('reviewer') and not note.get('reviewEvidence'), 'Clear reviewer on unreviewed entries')


def delta(state, items, also=()):
    missing = sorted(state.keys() - items.keys())
    require(not missing, f'Do not erase stable IDs {missing}. Preserve prior models and document retirement.')
    require(set(also) <= items.keys(), 'Unknown ID in --also')
    result, versions = {}, {}
    for key, snap in items.items():  # terms, then interactive models, then paragraphs
        old = state.get(key)
        if old and snap['path'] == 'Pilot100/Rules.lean' and old['snapshot']['code'] != snap['code']:
            for field in ('Scope', 'Terms', 'Mapping'):
                header(snap['code'].split('\ndef ', 1)[0], field)
        before = old['rev'] if old else 0
        links = {k: versions[k] for k in snap.get('links', [])}
        if not old or old['snapshot'] != snap or old['requires'] != links or key in also:
            result[key] = dict(id=key, rev=before + 1, previous=digest(old) if old else None,
                               snapshot=snap, requires=links)
        versions[key] = before + int(key in result)
    return result


def draft(batches, state, current, also=()):
    items, files = current
    old = batches[-1]['files'] if batches else {}
    paths = sorted(k for k in files.keys() | old.keys() if files.get(k) != old.get(k))
    pending = delta(state, items, also)
    require(pending or paths, 'No changes to record. For evidence only, use draft --also ID.')
    changes = {}
    for key, event in pending.items():
        previous = state.get(key)
        kind = 'new' if not previous else 'review' if key in also else 'correction'
        if previous and previous['requires'] != event['requires'] and previous['snapshot'] == event['snapshot']:
            kind = 'dependency'
        changes[key] = dict(kind=kind, reason='', edition='', citation='', checkedOn='', windows=[],
                            review='unreviewed', reviewer='', reviewEvidence='')
    return dict(parent=batches[-1]['sha256'] if batches else None, also=sorted(also),
                inputs=digest([files, pending]), changedFiles=paths, actor='', summary='', changes=changes)


def create(batches, state, current, plan, commit=None):
    expected = draft(batches, state, current, plan['also'])
    for field in ('parent', 'inputs', 'changedFiles', 'also'):
        require(plan[field] == expected[field], f'Stale draft ({field}). Generate a fresh draft.')
    require(plan['changes'].keys() == expected['changes'].keys(), 'Missing or extra receipt IDs')
    require(text(plan['summary']), 'Explain the batch in summary')
    legacy = commit is not None
    require(plan['actor'] in (['unknown'] if legacy else POLICY['actors']), 'Set actor to ai, human or mixed')
    events = delta(state, current[0], plan['also'])
    for key, event in events.items():
        note = plan['changes'][key]
        validate_note(note, legacy)
        if not legacy:
            require(valid_date(note['checkedOn']) <= date.today(), 'Source check date is in the future')
            require((key not in state) == (note['kind'] == 'new'), f'{key}: use new only for new IDs')
            require(note['kind'] != 'dependency' or expected['changes'][key]['kind'] == 'dependency',
                    f'{key}: no dependency-only change')
        event['decision'] = note
    now = datetime.now(timezone.utc).isoformat(timespec='seconds')
    batch = dict(schema=1, number=len(batches) + 1, parent=expected['parent'], recordedAt=now,
                 actor=plan['actor'], summary=plan['summary'], files=current[1], entries=events,
                 toolchain=(ROOT / 'lean-toolchain').read_text(encoding='utf-8').strip())
    if legacy:
        batch.update(sourceCommit=commit, committedAt=git('show', '-s', '--format=%cI', commit).decode().strip())
        batch['toolchain'] = git('show', commit + ':lean-toolchain').decode().strip()
    batch['sha256'] = digest(batch)
    return batch


def load(folder=HISTORY, origins=False):
    batches, state = [], {}
    for n, path in enumerate(sorted(folder.glob('*.json')), 1):
        require(path.name == filename(n) and not path.is_symlink(), f'Broken batch sequence: {path.name}')
        b = read(path)
        body = {k: v for k, v in b.items() if k != 'sha256'}
        require(b['schema'] == 1 and b['number'] == n and b['sha256'] == digest(body),
                f'Bad hash or sequence: {path.name}')
        require(b['parent'] == (batches[-1]['sha256'] if batches else None), 'Broken parent hash')
        legacy = n <= len(ORIGINS)
        require(b.get('sourceCommit') == (ORIGINS[n-1] if legacy else None), 'Invalid historical source')
        if n == len(ORIGINS):
            require(b['sha256'] == ANCHOR, 'Historical baseline changed')
        require(text(b['summary']) and b['actor'] in (['unknown'] if legacy else POLICY['actors']), path.name)
        for key, entry in b['entries'].items():
            prev = state.get(key)
            require(entry['id'] == key and entry['rev'] == (prev['rev'] + 1 if prev else 1)
                    and entry['previous'] == (digest(prev) if prev else None), 'Broken revision chain: ' + key)
            validate_note(entry['decision'], legacy)
        state.update(b['entries'])
        for key, entry in state.items():
            require(entry['requires'] == {k: state[k]['rev'] for k in entry['snapshot'].get('links', [])},
                    f'Outdated linked revision: {key}')
        if origins and legacy:
            items, files = origin(b['sourceCommit'])
            require(not delta(state, items) and files == b['files'], 'Historical snapshot mismatch: ' + path.name)
        batches.append(b)
    require(len(batches) >= len(ORIGINS), 'Missing historical receipts')
    return batches, state


def save(batch, folder=HISTORY):
    path = folder / filename(batch['number'])
    with path.open('x', encoding='utf-8', newline='\n') as out:
        out.write(encoding(batch))
    return path
