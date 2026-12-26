"""Reproduce discovery against the pinned Lean sources. Requires Lean 4.19 and Python 3.9+."""
from collections import Counter
from itertools import combinations, product
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT))
import lab_build

BOOL = ('false', 'true')
HEADER = 'import Pilot100.Rules\n\nnamespace Discovery\n\n'
INPUTS = ['USGAAP.lean', 'Pilot100/Rules.lean', 'data/bindings.json', 'data/relations.json',
          'data/rules.json', 'lean-toolchain', 'lab_build.py', 'research/discovery/scan.py']


def require(condition, msg):
    if not condition:
        raise ValueError(msg)


def bits(n):
    return product((0, 1), repeat=n)


def word(xs):
    return ''.join(map(str, xs))


def read(path):
    return (ROOT / path).read_text(encoding='utf8')


def sha(b):
    return hashlib.sha256(b).hexdigest()


def classify():
    items = []
    for block in read('Pilot100/Rules.lean').split('\n-- ASC ')[1:]:
        asc, title = block.splitlines()[0].split(' · ')
        sig = re.search(r'(?m)^def (.+) :=$', block)[1]
        fn, tail = sig.split(' ', 1)
        bind, out = tail.rsplit(' : ', 1)
        groups = re.findall(r'\(([\w ]+) : (Bool|Int|Nat|Option Bool)\)', bind)
        params = [(x, t) for names, t in groups for x in names.split()]
        exact = ' '.join(f'({g} : {t})' for g, t in groups) == bind
        types = [t for _, t in params]
        category = 'unresolved'
        if exact and out in ('Bool', 'Option Bool'):
            if types and set(types) == {'Bool'} and out == 'Bool' and len(types) <= 8:
                category = 'cube'
            elif types == ['Option Bool']:
                category = 'optional'
            elif sum(t in ('Int', 'Nat') for t in types) == 1 and set(types) <= {'Bool','Int','Nat'}:
                category = 'scalar'
        items.append(dict(asc=asc, title=title, fn=fn, sig=sig, params=params, out=out,
                          category=category))
    require(len(items) == len(set(i['asc'] for i in items)) == 100, 'Re-audit the Pilot100 scope')
    return items


def run_lean(tmp, src, build=False):
    binary = shutil.which(os.environ.get('LEAN', 'lean'))
    require(binary, 'Set LEAN to a Lean 4.19.0 executable')
    args = [binary, '-DwarningAsError=true']
    if build:
        args += ['-o', str(Path(src).with_suffix('.olean'))]
    p = subprocess.run(args + [src], cwd=tmp, env=dict(os.environ, LEAN_PATH=str(tmp)),
                       capture_output=True, text=True, timeout=180)
    require(not p.returncode and 'sorryAx' not in p.stdout and 'warning:' not in p.stdout,
            (p.stdout + p.stderr)[:2500] or 'Lean failed')
    return p.stdout


def compile_models(tmp):
    for src in ('lean-toolchain', 'USGAAP.lean', 'Pilot100/Rules.lean'):
        (tmp / src).parent.mkdir(exist_ok=True)
        shutil.copyfile(ROOT / src, tmp / src)
    for src in ('USGAAP.lean', 'Pilot100/Rules.lean'):
        run_lean(tmp, src, True)


def measure(tmp, items, demos, radius):
    # Probe actual imported functions. No translation of the accounting conditions.
    jobs = {}
    for item in items:
        name, n = 'Pilot100.' + item['fn'], len(item['params'])
        if item['category'] == 'cube':
            jobs[item['asc']] = '[' + ', '.join('(' + name + ' ' +
                ' '.join(BOOL[b] for b in row) + ').toNat' for row in bits(n)) + ']'
        elif item['category'] == 'optional':
            jobs[item['asc']] = '[' + ', '.join(f'(({name} {x}).map Bool.toNat).getD 2'
                for x in ('none', '(some false)', '(some true)')) + ']'
        elif item['category'] == 'scalar':
            for fixed in bits(n - 1):
                it = iter(fixed)
                typ = next(t for _, t in item['params'] if t != 'Bool')
                axis = 'i' if typ == 'Nat' else f'(Int.ofNat i - {radius})'
                size = radius + 1 if typ == 'Nat' else radius * 2 + 1
                expr = name + ' ' + ' '.join(BOOL[next(it)] if t == 'Bool' else axis for _, t in item['params'])
                output = f'({expr}).toNat' if item['out'] == 'Bool' else f'(({expr}).map Bool.toNat).getD 2'
                jobs[item['asc'], fixed] = f'((List.range {size}).map fun i => {output})'
    for r in demos.values():
        if r['out'] == 'Bool' and all(f['type'] == 'Bool' for f in r['fields']):
            jobs[r['id']] = '[' + ', '.join('(USGAAP.' + r['name'] + ' ' +
                ' '.join(BOOL[b] for b in row) + ').toNat' for row in bits(len(r['fields']))) + ']'
    program = HEADER + ''.join('#eval IO.println ("ROW" ++ reprStr ' + expr + ')\n'
                               for expr in jobs.values()) + 'end Discovery\n'
    (tmp / 'Observe.lean').write_text(program, encoding='utf8')
    result = run_lean(tmp, 'Observe.lean').split('ROW')
    require(len(result) == len(jobs) + 1 and not result[0].strip(), 'Unexpected Lean output')
    return {k: json.loads(v) for k, v in zip(jobs, result[1:])}


def compress(values):
    """Fixed order. Skip a bit only when its two residual functions are equal."""
    if len(set(values)) == 1:
        return [('*' * (len(values).bit_length() - 1), values[0])] if values[0] else []
    half = len(values) // 2
    left, right = values[:half], values[half:]
    if left == right:
        return [('*' + mask, sign) for mask, sign in compress(left)]
    return [(b + mask, sign) for b, block in [('0', left), ('1', right)]
            for mask, sign in compress(block)]


def joint_moves(outputs):
    # Inclusion minimality is relative to the starting point. Preserve both directions.
    moves = {}
    for x in range(len(outputs)):
        masks = sorted((x ^ y for y, z in enumerate(outputs) if z != outputs[x]),
                       key=lambda mask: (bin(mask).count('1'), mask))
        minimal = []
        for m in masks:
            if any((j & m) == j for j in minimal):
                continue
            minimal.append(m)
            if m & (m - 1):
                edge = tuple(sorted([x, x ^ m]))
                moves.setdefault(edge, []).append(x)
    return moves


def certificate(item, table, proofs):
    cols = [x for x, _ in item['params']]
    n = len(cols)
    require(len(table) == 2**n and set(table) <= {0, 1}, item['asc'])
    out = dict(args=cols, outputs=word(table), axes=[])
    adj = {}
    for i, col in enumerate(cols):
        vals = []
        for row in bits(n - 1):
            k = int(word(row[:i] + (0,) + row[i:]), 2)
            j = k + (1 << (n - 1 - i))
            require((k, j) not in adj, 'Repeated edge')
            vals.append(table[j] - table[k])
            adj[k, j] = vals[-1]
        masks = compress(vals)
        # Check an independent expansion, including zero and orientation.
        for row, d in zip(bits(n - 1), vals):
            hits = [s for mask, s in masks if all(m == '*' or m == b for m, b in zip(mask, word(row)))]
            require(hits == ([d] if d else []), 'Not an exact signed partition')
        out['axes'].append(dict(axis=col, tested=len(vals), changed=sum(v != 0 for v in vals), masks=masks))
        vs = [f'x{j}' for j in range(n - 1)]
        def call(t):
            return '(Pilot100.' + item['fn'] + ' ' + ' '.join(vs[:i] + [t] + vs[i:]) + ')'
        def count(sign):
            terms = []
            for m, s in masks:
                if s != sign:
                    continue
                g = ' && '.join(('!' if a == '0' else '') + v for a, v in zip(m, vs) if a != '*')
                terms.append(f'(if {g or "true"} then (1 : Nat) else 0)')
            return ' + '.join(terms) or '(0 : Nat)'
        every = '∀ ' + ' '.join(vs) + ' : Bool,\n    ' if vs else ''
        a, b = call('false'), call('true')
        proofs.append(f"-- {item['asc']} / {col}\ntheorem partition_{item['fn']}_{col} :\n    {every}"
                      f"({count(1)} = (if !{a} && {b} then 1 else 0)) ∧\n    "
                      f"({count(-1)} = (if {a} && !{b} then 1 else 0)) := by decide\n")
    require(len(adj) == n * 2**(n - 1), 'Missing edge')
    fm = lambda x: format(x, f'0{n}b')
    joint = joint_moves(table)
    out['joint'] = [[fm(a), fm(b), [fm(x) for x in origins]] for (a, b), origins in sorted(joint.items())]
    # Second, independent criterion: all points strictly between either end and its target.
    def minimal(x, y):
        return all(table[x] == table[z] for z in range(len(table)) if z != y and (z ^ x) & ~(y ^ x) == 0)
    for x, y in combinations(range(len(table)), 2):
        if table[x] == table[y] or (x, y) in adj:
            continue
        check = [a for a, b in ((x,y),(y,x)) if minimal(a,b)]
        require(joint.get((x,y), []) == check, 'Bad joint move')
    return out


def scalar(item, observations, radius, proofs):
    typ = next(t for _, t in item['params'] if t != 'Bool')
    labels = BOOL if item['out'] == 'Bool' else ('some false', 'some true', 'none')
    runs = []
    for fixed in bits(len(item['params']) - 1):
        table = observations[item['asc'], fixed]
        start = 0 if typ == 'Nat' else -radius
        require(len(table) == radius - start + 1, 'Bad scalar table')
        changes = [[start+i, table[i-1], table[i]] for i in range(1, len(table)) if table[i-1] != table[i]]
        rhs = ''.join(f'if n < ({k}) then {labels[a]} else ' for k, a, _ in changes) + labels[table[-1]]
        it = iter(fixed)
        args = ' '.join(BOOL[next(it)] if t == 'Bool' else 'n' for _, t in item['params'])
        name = item['fn']
        tactic = '  rw [Bool.eq_iff_iff]\n' if item['out'] == 'Bool' else ''
        proofs.append(f"-- {item['asc']}\ntheorem intervals_{name}_{word(fixed)} (n : {typ}) :\n"
                      f"    Pilot100.{name} {args} = ({rhs}) := by\n{tactic}"
                      f"  simp [Pilot100.{name}, USGAAP.expenseNow]\n  all_goals repeat' split\n"
                      "  all_goals try simp_all\n  all_goals omega\n")
        runs.append(dict(fixed=word(fixed), initial=table[0], changes=changes))
    return dict(args=item['params'], runs=runs)

def matches(pattern, actual):
    return all(a == '*' or a == b for a, b in zip(pattern, actual))


def cores(outputs):
    """Every signed output request, with * meaning unconstrained. Fixed scope must be feasible."""
    require(outputs, 'Empty scope')
    n = len(next(iter(outputs)))
    require(all(len(r) == n and set(r) <= {'0','1'} for r in outputs), 'Bad output space')
    impossible, possible = set(), {}
    for p in product('*01', repeat=n):
        mask = ''.join(p)
        if mask == '*' * n:
            continue
        witness = next((r for r in sorted(outputs) if matches(mask, r)), None)
        if witness is None:
            impossible.add(mask)
        else:
            possible[mask] = witness
    mins = sorted(m for m in impossible if all(m[:i] + '*' + m[i+1:] not in impossible
                  for i, b in enumerate(m) if b != '*'))
    require(all(any(matches(m, x) for m in mins) for x in impossible), 'Unexplained infeasible request')
    return possible, sorted(impossible), mins


def field_key(f):
    return f['key'], f['type'], f['scope']


def minimal_conflicts(universe, active):
    """All inclusion-minimal sets with no common permitted action at a fixed fact tuple."""
    require(universe and all(v <= universe for v in active.values()), 'Invalid action domain')
    result = []
    for size in range(1, len(active) + 1):
        for group in combinations(sorted(active), size):
            if any(set(core).issubset(group) for core in result):
                continue
            if not universe.intersection(*(active[key] for key in group)):
                result.append(group)
    return result


def classify_conflicts(ids, relations, rows):
    # The normative layer only encodes the registered exclusions. Silence imposes no obligation.
    universe = {word(row) for row in bits(len(ids))
                if not any(kind == 'exclusive' and {a,b} <= set(ids)
                           and row[ids.index(a)] and row[ids.index(b)]
                           for (a,b),kind in relations.items())}
    require(universe, 'Infeasible background, cannot blame individual rules')
    conflicts = {}
    for facts, result in rows.items():
        active = {r: {y for y in universe if y[j] == '1'}
                  for j, r in enumerate(ids) if result[j] == '1'}
        for core in minimal_conflicts(universe, active):
            conflicts.setdefault('+'.join(core), []).append(facts)
    return conflicts


def clusters(demos, observations, proofs):
    relations = {tuple(sorted([a,b])): kind for a,b,kind,*_ in json.loads(read('data/relations.json'))}
    pairs, edges = [], {k:set() for k in demos}
    for a, b in combinations(sorted(demos), 2):
        shared = {field_key(x) for x in demos[a]['fields']} & {field_key(x) for x in demos[b]['fields']}
        if not shared:
            status = 'no_direct_link'
        elif not (a in observations and b in observations):
            status = 'needs_numeric_relation'
        else:
            status = relations.get((a,b), 'unreviewed')
            edges[a].add(b)
            edges[b].add(a)
        pairs.append([a,b,status])
    components, seen = [], set()
    for label in sorted(demos):
        if label in seen or not edges[label]:
            continue
        component, frontier = set(), {label}
        while frontier:
            r = frontier.pop()
            component.add(r)
            frontier |= edges[r] - component
        seen.update(component)
        ids = sorted(component)
        require(len(ids) <= 8, 'Over budget: mark this component unresolved')
        fields, wiring = [], {}
        for rid in ids:
            wiring[rid] = []
            for f in demos[rid]['fields']:
                if rid == 'R04' and f['key'] == 'overTime':
                    wiring[rid].append(None)  # project scope, point-in-time only
                    continue
                k = field_key(f)
                if k not in fields:
                    fields.append(k)
                wiring[rid].append(fields.index(k))
        require(len(fields) <= 12, 'Over budget: too many facts')
        vs = ['x'+str(i) for i in range(len(fields))]
        def args(rid, row, zero):
            return [zero if j is None else row[j] for j in wiring[rid]]
        rows = {}
        for row in bits(len(fields)):
            rows[word(row)] = word(observations[r][int(word(args(r,row,0)),2)] for r in ids)
        possible, impossible, mins = cores(set(rows.values()))
        def target(mask, values):
            clauses = []
            for r, bit in zip(ids, mask):
                if bit != '*':
                    expr = 'USGAAP.' + demos[r]['name'] + ' ' + ' '.join(args(r, values, 'false'))
                    clauses.append(f"({expr} = {BOOL[int(bit)]})")
            return ' ∧ '.join(clauses)
        # Check a concrete assignment for each reachable output vector and the impossibility
        # of each minimal excluded vector. Together they classify every partial request.
        for mask in sorted(set(rows.values())):
            facts = next(k for k,v in rows.items() if v == mask)
            proofs.append(f"theorem reach_{label}_{mask} :\n    " +
                          target(mask,[BOOL[int(k)] for k in facts]) + ' := by decide\n')
        for m in mins:
            used = sorted({j for r, b in zip(ids, m) if b != '*' for j in wiring[r] if j is not None})
            bind = '∀ ' + ' '.join(vs[j] for j in used) + ' : Bool, ' if used else ''
            proofs.append(f"theorem exclude_{label}_{m.replace('*','X')} :\n    {bind}"
                          f" ¬ ({target(m,vs)}) := by decide\n")
        checks=[]
        for (a,b), kind in sorted(relations.items()):
            if {a,b} <= component:
                hits = [k for k,v in rows.items() if v[ids.index(a)] == v[ids.index(b)] == '1']
                require(kind in ('exclusive','compatible'), 'Unrecognized relation')
                status = ('overlap' if hits else 'disjoint') if kind == 'exclusive' else (
                    'coexistence_witness' if hits else 'no_witness')
                checks.append(dict(ids=[a,b], claim=kind, result=status, hits=hits))
        components.append(dict(ids=ids, conflicts=classify_conflicts(ids, relations, rows), facts=fields, rows=rows, reachable=len(possible),
                               unreachable=impossible, minimal=mins, checks=checks))
    require(sum(len(g['checks']) for g in components) == len(relations), 'Lost a registered relation')
    return dict(pairs=pairs, components=components)


def report(tmp, radius):
    items, demos = classify(), {r['id']:r for r in lab_build.schema()[0]}
    observations = measure(tmp,items,demos,radius)
    proofs, rules, counts = [], {}, Counter()
    for item in items:
        key, kind = item['asc'], item['category']
        rec = dict(category=kind, sig=item['sig'], title=item['title'])
        if kind == 'cube':
            rec.update(certificate(item, observations[key], proofs))
            counts['vertices'] += len(rec['outputs'])
            counts['joint_pairs'] += len(rec['joint'])
            counts['joint_origin_target'] += sum(len(q[2]) for q in rec['joint'])
            for axis in rec['axes']:
                counts['axes'] += 1
                counts['edges'] += axis['tested']
                counts['flips'] += axis['changed']
                counts['disjoint_patterns'] += len(axis['masks'])
        elif kind == 'scalar':
            rec.update(scalar(item,observations,radius,proofs))
            counts['slices'] += len(rec['runs'])
            counts['breaks_in_slices'] += sum(len(x['changes']) for x in rec['runs'])
        elif kind == 'optional':
            rec['outputs'] = observations[key]
            for j, x in enumerate(['none', '(some false)', '(some true)']):
                expected = ['some false','some true','none'][rec['outputs'][j]]
                proofs.append(f"theorem optional_{item['fn']}_{j} : Pilot100.{item['fn']} {x} = {expected} := by decide\n")
        elif key == '360-10-35-17':
            require(item['fn'] == 'longLivedLoss', 'Review hand-written theorem targets')
            rec['category'] = 'targeted_proof'
            proofs.append(LOSS)
        rules[key] = rec
    cross = clusters(demos,observations,proofs)
    code = HEADER + '\n'.join(proofs) + '\nend Discovery\n'
    require(not re.search(r'\b(sorry|admit|native_decide|axiom|unsafe)\b', code), 'Unchecked proof')
    (tmp / 'Certificates.lean').write_text(code, encoding='utf8')
    run_lean(tmp,'Certificates.lean')
    counts['theorems'] = code.count('theorem ')
    latest = sorted((ROOT / 'versions/ledger').glob('*.json'))[-1]
    return dict(schema=1, receipt=json.loads(latest.read_text(encoding='utf8'))['sha256'],
                sha256={p:sha((ROOT / p).read_bytes()) for p in INPUTS},
                proof_sha256=sha(code.encode()), radius=radius, counts=counts,
                classes=Counter(r['category'] for r in rules.values()), rules=rules, cross=cross)


# Separate, hand-written hypotheses for the three numeric axes of one model.
LOSS = '''
theorem bookStep (b u f : Int) :
    Pilot100.longLivedLoss (b + 1) u f - Pilot100.longLivedLoss b u f =
      (if b < u ∨ b < f then 0 else if b = u then b + 1 - f else 1) := by
  simp only [Pilot100.longLivedLoss, USGAAP.loss]
  all_goals repeat' split
  all_goals omega
theorem flowStep (b u f : Int) :
    Pilot100.longLivedLoss b (u + 1) f - Pilot100.longLivedLoss b u f =
      (if u + 1 = b ∧ f < b then f - b else 0) := by
  simp only [Pilot100.longLivedLoss, USGAAP.loss]
  all_goals repeat' split
  all_goals omega
theorem fairStep (b u f : Int) :
    Pilot100.longLivedLoss b u (f + 1) - Pilot100.longLivedLoss b u f =
      (if u < b ∧ f < b then -1 else 0) := by
  simp only [Pilot100.longLivedLoss, USGAAP.loss]
  all_goals repeat' split
  all_goals omega
'''

def main():
    cli = argparse.ArgumentParser()
    cli.add_argument('--radius', type=int, default=40)
    cli.add_argument('--refine', action='store_true', help='double a short probe up to 40 on proof failure')
    cli.add_argument('--check', action='store_true', help='also compare to the published snapshot')
    args = cli.parse_args()
    require(1 <= args.radius <= 500, 'radius must be 1..500')
    subprocess.run([sys.executable, str(ROOT / 'versions/records.py'), 'check'], cwd=ROOT, check=True)
    with tempfile.TemporaryDirectory(prefix='gaap-scan-') as tmp:
        folder = Path(tmp)
        compile_models(folder)
        radius = args.radius
        while True:
            try:
                r = report(folder, radius)
                break
            except ValueError as exc:
                if not args.refine or radius >= 40 or 'Certificates.lean:' not in str(exc):
                    raise
                print(f'No certificate at radius {radius}. Refining the sample.', flush=True)
                radius = min(40, radius * 2)
        data = json.dumps(r,ensure_ascii=False,indent=1,sort_keys=True) + '\n'
        if args.check:
            require(data == (HERE / 'snapshot.json').read_text(encoding='utf8'), 'Snapshot mismatch')
            require((HERE / 'Certificates.lean').read_bytes() == (folder / 'Certificates.lean').read_bytes(),
                    'Certificate mismatch')
        output = ROOT / '.build' / 'systematic' / sha(data.encode())[:16]
        output.mkdir(parents=True,exist_ok=True)
        (output / 'snapshot.json').write_text(data,encoding='utf8')
        shutil.copyfile(folder / 'Certificates.lean',output / 'Certificates.lean')
        print(dict(r['classes']), dict(r['counts']))
        print(output.relative_to(ROOT))


if __name__ == '__main__':
    try:
        main()
    except (ValueError, OSError, subprocess.SubprocessError) as exc:
        sys.exit(f'UNRESOLVED. No result issued for this run.\n{exc}')
