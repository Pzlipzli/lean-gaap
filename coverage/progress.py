"""Offline ASC status, reservations and duplicate checks for Lean GAAP (Python 3.9+)."""
import argparse
import csv
import hashlib
import io
import json
from pathlib import Path
import re
import subprocess
import sys
from collections import defaultdict

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
PILOT = ROOT / 'Pilot100/Rules.lean'
RULES = ROOT / 'Formalization/Rules'
CLAIMS = HERE / 'claims.tsv'
ID = r'\d{3}-\d{2,3}-S?\d{2}-\d+[A-Z]*'
OWNER = r'[A-Za-z0-9][A-Za-z0-9-]{0,38}'
DIGEST = '055c1a46bd26e4d6cd66131d3d08c255f75576c32f4cb199f1b4bad3893eee31'
# Keep topic families together and bound the size of each GitHub table.
CUTS = [225, 280, 323, 340, 360, 505, 605, 606, 718, 740, 810, 815, 840, 860, 985]
FIELDS = ['asc', 'status', 'owner', 'pending', 'sec', 'lean']


def ensure(test, detail):
    if not test:
        raise ValueError(detail)


def inventory():
    raw = (HERE / 'inventory.txt').read_text(encoding='utf-8')
    ensure(hashlib.sha256(raw.encode()).hexdigest() == DIGEST, 'Inventory differs from the pinned snapshot')
    rows = {}
    for line in raw.splitlines():
        section, *numbers = line.split()
        for token in numbers:
            asc = section + '-' + token.rstrip('*!')
            ensure(re.fullmatch(ID, asc) and asc not in rows, 'Invalid or duplicate ID ' + asc)
            rows[asc] = dict(asc=asc, status='todo', owner='', pending=int('*' in token),
                             sec=int('!' in token), lean='')
    ensure(len(rows) == 23898, 'Inventory size changed')
    return rows


def scan(path, rows):
    """One marker, one def and at least two concrete tests per registered paragraph."""
    source = path.read_text(encoding='utf-8')
    lines = source.splitlines()
    headers = [i for i, s in enumerate(lines) if s.lstrip().startswith('-- ASC ')]
    ensure(headers and len(re.findall(r'(?m)^\s*def\s+', source)) == len(headers),
           f'{path.name}: every rule needs one ASC marker and one definition')
    ensure(not re.search(r'\b(sorry|admit|axiom|unsafe)\b', source), f'Unchecked declaration in {path.name}')
    for i, start in enumerate(headers):
        part = lines[start:(headers + [len(lines)])[i+1]]
        match = re.fullmatch(r'-- ASC (' + ID + r') · \S.*', part[0])
        ensure(match, f'Invalid marker {path.name}:{start+1}')
        asc = match[1]
        ensure(asc in rows, f'{asc} absent from the snapshot. Check the edition and identifier.')
        row = rows[asc]
        ensure(row['status'] == 'todo', f"{asc} already registered at {row['lean']}")
        if path != PILOT:
            ensure(any(re.fullmatch(r'-- Source: https://\S+', s) for s in part),
                   f'{asc} needs a public source URL')
            ensure(any(s.startswith('-- Scope: ') and s[10:].strip() for s in part),
                   f'{asc} needs scope and assumptions')
        defs = [s.split()[1] for s in part if s.startswith('def ')]
        ensure(len(defs) == 1, f'{asc} needs one named definition')
        tests = {s for s in part if s.startswith('example : ' + defs[0] + ' ') and s.endswith(' := by decide')}
        ensure(len(tests) >= 2, f'{asc} needs distinct decidable test cases')
        row.update(status='done', lean=f'{path.relative_to(ROOT).as_posix()}#L{start+1}')


def reservations():
    lines = CLAIMS.read_text(encoding='utf-8').splitlines()
    ensure(lines and lines[0] == 'asc\towner', 'Expected claims.tsv header')
    result = {}
    for line in lines[1:]:
        asc, owner = line.split('\t')
        ensure(asc not in result and re.fullmatch(OWNER, owner), 'Invalid or repeated claim ' + asc)
        result[asc] = owner
    return result


def collect():
    rows = inventory()
    files = [PILOT] + sorted(RULES.rglob('*.lean'))
    for p in files:
        ensure(not p.is_symlink(), 'No symlinks allowed for rules')
        scan(p, rows)
    for asc, owner in reservations().items():
        ensure(asc in rows, 'Unknown reservation ' + asc)
        ensure(rows[asc]['status'] == 'todo', asc + ' already has a model. Remove its claim in this change.')
        rows[asc].update(status='claimed', owner=owner)
    return rows


def as_csv(data):
    buf = io.StringIO()
    writer = csv.DictWriter(buf, fieldnames=FIELDS, lineterminator='\n')
    writer.writeheader()
    writer.writerows(data)
    return buf.getvalue()


def counts(data):
    return [sum(row['status'] == key for row in data) for key in ('done', 'claimed', 'todo')]


def render(rows):
    data = list(rows.values())
    done, active, todo = counts(data)
    groups = defaultdict(list)
    for r in data:
        groups[next(c for c in CUTS if int(r['asc'][:3]) <= c)].append(r)
    output = {}
    lines = ['# ASC 逐段进度', '',
             f'**✅ 已形式化 {done:,}　🟡 已认领 {active:,}　⬜ 未形式化 {todo:,}**　共 {len(rows):,} 个不同段落编号。',
             '', '[按编号查重和认领](GUIDE.md) · [已建模段落与原文出处](../Pilot100/README.md) · [协作约定](../AGENTS.md)',
             '', '点专题所在的 CSV 查看逐条状态。GitHub 预览可能折叠大文件，可用 Raw 查看全部行。',
             '每个编号只计一次。done 表示已有局部 Lean 模型，不代表完整覆盖或专业复核通过。claimed 表示正在处理，应跳过。todo 表示尚未登记模型。',
             '', '## 分组清单', '',
             '| 逐段清单 | ✅ done | 🟡 claimed | ⬜ todo | 合计 |', '|---|---:|---:|---:|---:|']
    for group in groups.values():
        first, last = group[0]['asc'][:3], group[-1]['asc'][:3]
        label = first if first == last else f'{first}-{last}'
        name = f'lists/{label}.csv'
        output[HERE / name] = as_csv(group)
        d, a, t = counts(group)
        lines.append(f'| [ASC {label}]({name}) | {d} | {a} | {t} | {len(group)} |')
    lines.extend(['', '## 已认领', ''])
    lines.extend([f"- {r['asc']} · {r['owner']}" for r in data if r['status'] == 'claimed'] or ['暂无。'])
    lines.extend(['', '## 已形式化', '', '| ASC | Lean 定义与测试 | 版本提示 |', '|---|---|---|'])
    for r in data:
        if r['status'] == 'done':
            note = '待修订标记，需核对适用期' if r['pending'] else '—'
            lines.append(f"| {r['asc']} | [查看代码](../{r['lean']}) | {note} |")
    lines.extend(['', '## 目录范围', '',
                  '依据 [ASC Reader 研究目录](https://asc.understandingaccounting.org/agents/) 2026-09-09 至 10 日采集快照。97 个专题，540 个子专题。含 921 个 SEC 段落、1,015 个带待修订标记的段落。快照日期不代表准则生效日。详见[版本与计数说明](GUIDE.md#snapshot)。',
                  '', '文件由 progress.py 生成。更新时请修改 Lean 代码或认领记录。'])
    output[HERE / 'README.md'] = '\n'.join(lines) + '\n'
    return output


def sync(rows, write=False):
    artifacts = render(rows)
    ensure(not set((HERE / 'lists').glob('*.csv')) - set(artifacts), 'Unexpected CSV in lists/')
    for p, text in artifacts.items():
        if write:
            if not p.exists() or p.read_text(encoding='utf-8') != text:
                p.parent.mkdir(parents=True, exist_ok=True)
                p.write_text(text, encoding='utf-8')
        else:
            ensure(p.exists() and p.read_text(encoding='utf-8') == text,
                   f'{p.name} is stale. Run python3 coverage/progress.py build')
    print('done=%d claimed=%d todo=%d' % tuple(counts(list(rows.values()))))

def lookup(rows, query):
    asc = re.sub(r'^ASC\s*', '', query.strip().upper())
    ensure(asc in rows, f'{query} is not in this snapshot. Check the source before adding it.')
    return rows[asc]


def reserve(rows, ids, owner):
    ensure(re.fullmatch(OWNER, owner), 'Use a public GitHub login without @')
    ensure(len(ids) == len(set(ids)), 'Duplicate ID in this request')
    batch = [lookup(rows, asc) for asc in ids]
    ensure(len({r['asc'] for r in batch}) == len(batch), 'Duplicate normalized ID')
    for r in batch:
        ensure(r['status'] == 'todo', f"{r['asc']} is {r['status']} {r['owner']} {r['lean']}")
    for r in batch:
        r.update(status='claimed', owner=owner)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    subs = parser.add_subparsers(dest='op', required=True)
    for op in ['check', 'build', 'verify', 'export']:
        subs.add_parser(op)
    find = subs.add_parser('status')
    find.add_argument('asc', nargs='+')
    todo = subs.add_parser('next')
    todo.add_argument('prefix', nargs='?', default='')
    todo.add_argument('--limit', type=int, default=10)
    claim = subs.add_parser('claim')
    claim.add_argument('owner')
    claim.add_argument('asc', nargs='+')
    args = parser.parse_args()
    rows = collect()
    if args.op == 'claim':
        sync(rows)
        reserve(rows, args.asc, args.owner)
        body = ''.join(r['asc'] + '\t' + r['owner'] + '\n' for r in rows.values() if r['status'] == 'claimed')
        CLAIMS.write_text('asc\towner\n' + body, encoding='utf-8')
        sync(rows, True)
        return
    if args.op == 'export':
        sys.stdout.write(as_csv(rows.values()))
        return
    if args.op in ('status', 'next'):
        if args.op == 'status':
            result = [lookup(rows, asc) for asc in args.asc]
        else:
            ensure(args.limit > 0, 'Use a positive limit')
            prefix = args.prefix.upper().rstrip('-')
            subset = [r for asc, r in rows.items() if not prefix or asc.startswith(prefix + '-') or asc == prefix]
            ensure(subset, 'Unknown prefix')
            result = [r for r in subset if r['status'] == 'todo'][:args.limit]
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return
    subprocess.run([sys.executable, str(ROOT / 'versions/records.py'), 'check'], cwd=ROOT, check=True)
    if args.op != 'build':
        sync(rows)
    if args.op != 'verify':
        subprocess.run([sys.executable, str(ROOT / 'Pilot100/check.py')], cwd=ROOT, check=True)
    if args.op == 'build':
        sync(rows, True)


if __name__ == '__main__':
    try:
        main()
    except (ValueError, OSError, subprocess.CalledProcessError) as exc:
        sys.exit(str(exc))
