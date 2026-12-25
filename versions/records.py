"""Query, draft, append and verify Lean GAAP receipts. Run from the repository root."""
import argparse
from pathlib import Path
import re
import subprocess
import sys

from ledger import HISTORY, check_base, create, delta, draft, encoding, filename, load, save
from source import HERE, digest, extract, read, require

INDEX = HERE / 'INDEX.md'


def changed(old, new):
    if not old:
        return ['initial']
    fields = [k for k in sorted(new['snapshot']) if new['snapshot'][k] != old['snapshot'].get(k)]
    if old['requires'] != new['requires']:
        fields.append('requires')
    return fields or ['evidence']


def trace(batches, key):
    prev = None
    for b in batches:
        if key in b['entries']:
            e = b['entries'][key]
            yield dict(batch=filename(b['number']), batchSha256=b['sha256'],
                       recordedAt=b['recordedAt'], sourceCommit=b.get('sourceCommit'),
                       committedAt=b.get('committedAt'), actor=b['actor'], summary=b['summary'],
                       changed=changed(prev, e), sha256=digest(e), entry=e)
            prev = e


def impact(state, key):
    seen, frontier, edges = {key}, {key}, []
    while frontier:
        more = set()
        for dep, e in sorted(state.items()):
            for parent in sorted(frontier.intersection(e['requires'])):
                edges.append(dict(source=parent, dependent=dep, usesRevision=e['requires'][parent]))
                more.add(dep)
        frontier = more - seen
        seen.update(more)
    return dict(id=key, rev=state[key]['rev'], scope='recorded links only', edges=edges)


def render(batches, state, folder=HISTORY):
    links = {}
    for b in batches:
        name = filename(b['number'])
        for i, line in enumerate((folder / name).read_text(encoding='utf-8').splitlines(), 1):
            m = re.fullmatch(r'    "([A-Z0-9-]+)": \{', line)
            if m and m[1] in b['entries']:
                e = b['entries'][m[1]]
                links.setdefault(m[1], []).append(f"[v{e['rev']}](ledger/{name}#L{i})")
    lines = ['# 版本索引', '', '[凭证说明](README.md) · [AI 转写流程](AI.md)', '',
             '点击版本号查看当时的内容。v 是项目修订序号。依赖或证据变动也会产生新版本。'
             '适用期和复核结论请查各版 decision。', '',
             '由 records.py 生成，按稳定 ID 查找。', '']
    for kind, label in [('term', '术语'), ('paragraph', 'ASC 段落'), ('demo', '交互模型')]:
        lines.extend([f'## {label}', '', '| ID | 名称 | 历次版本 | 当前直接依赖 |',
                      '|---|---|---|---|'])
        for key, e in sorted(state.items()):
            snap = e['snapshot']
            if snap['kind'] != kind:
                continue
            if kind == 'term':
                name = snap['term']['zh'] + ' · ' + snap['term']['en']
            elif kind == 'demo':
                name = snap['rule']['name']
            else:
                name = snap['title'] + ' · ' + snap['name']
            name = name.replace('|', r'\|').replace('\n', ' ')
            require(len(links.get(key, [])) == e['rev'], f'Cannot index {key}. Keep receipt formatting.')
            deps = ', '.join(f'{k} v{n}' for k, n in sorted(e['requires'].items()))
            lines.append(f"| {key} | {name} | {' → '.join(links[key])} | {deps or '—'} |")
        lines.append('')
    return '\n'.join(lines)


def check(batches, state, current):
    items, files = current
    pending = sorted(delta(state, items))
    old = batches[-1]['files']
    paths = sorted(k for k in files.keys() | old.keys() if files.get(k) != old.get(k))
    require(not (pending or paths), 'Missing receipts: ' + ', '.join(pending + paths)
            + '. Run python3 versions/records.py draft')
    require(INDEX.read_text(encoding='utf-8') == render(batches, state),
            'Stale versions/INDEX.md. Run python3 versions/records.py index')


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    subs = cli.add_subparsers(dest='op', required=True)
    for sub in ('show', 'history', 'impact'):
        q = subs.add_parser(sub)
        q.add_argument('id', type=str.upper)
        if sub == 'show':
            q.add_argument('--rev', type=int)
    d = subs.add_parser('draft')
    d.add_argument('--also', nargs='+', default=[], type=str.upper, metavar='ID')
    subs.add_parser('record').add_argument('plan', type=Path)
    subs.add_parser('index')
    c = subs.add_parser('check')
    c.add_argument('--base', help='compare previously published batches byte for byte')
    c.add_argument('--origins', action='store_true', help='replay original Git sources (full clone)')
    args = cli.parse_args()
    if args.op == 'check' and args.base:
        check_base(args.base)
    batches, state = load(origins=getattr(args, 'origins', False))
    if args.op in ('show', 'history', 'impact'):
        key = args.id
        require(key in state, 'Unknown ID: ' + key)
        if args.op == 'impact':
            result = impact(state, key)
        elif args.op == 'history':
            result = list(trace(batches, key))
            for record in result:
                e = record.pop('entry')
                record.update(rev=e['rev'], requires=e['requires'], decision=e['decision'])
        else:
            rev = state[key]['rev'] if args.rev is None else args.rev
            require(1 <= rev <= state[key]['rev'], 'No such revision')
            result = list(trace(batches, key))[rev - 1]
        sys.stdout.write(encoding(result))
        return
    if args.op == 'draft':
        sys.stdout.write(encoding(draft(batches, state, extract(), args.also)))
        return
    if args.op == 'record':
        batch = create(batches, state, extract(), read(args.plan))
        path = save(batch)
        print(f'Appended {path.name} ({len(batch["entries"])} entries)')
        batches, state = load()
    if args.op in ('record', 'index'):
        INDEX.write_text(render(batches, state), encoding='utf-8')
    check(batches, state, extract())
    print(f'{len(batches)} batches / {len(state)} IDs / {sum(e["rev"] for e in state.values())} receipts verified')


if __name__ == '__main__':
    try:
        main()
    except (ValueError, KeyError, TypeError, OSError, subprocess.CalledProcessError) as exc:
        sys.exit(f'Versions: {exc}')
