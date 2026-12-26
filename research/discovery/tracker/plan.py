"""Build a deterministic work plan from the preserved discovery evidence. No Lean execution."""
from collections import Counter, defaultdict
from itertools import combinations, product
from math import comb
from pathlib import Path
import hashlib
import json
import re

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
DISC = 'research/discovery/'
BRANCH = 'research/systematic-discovery-v1'
BASE = '7c78185d27d33e07b9360f0196157bbcd948c9e7'
PIN = {DISC+'snapshot.json':'7f505d0a33179a42fb0d8e1e6fa1f39296e9bcb8b37ad192d4444bfbec866b7e',
       'lab/catalog.json':'19bb560dc02406950d04f8e2ea3c93ea0dacd58004d8bbfa48adb4dbf1a2b200',
       'coverage/inventory.txt':'055c1a46bd26e4d6cd66131d3d08c255f75576c32f4cb199f1b4bad3893eee31'}
TARGETS = {
    'A':'单变量。其他输入固定，完整刻画相邻输出是否变化及金额差异，包括例外与无变化范围。',
    'B':'联合变量。只改变指定集合，检查所有方向及真子集，保留使输出变化的包含极小组合。',
    'C':'关系审查。判断两段是否共享事实、约束彼此或通过同一会计对象相关，提供依据。无需重新搜索真值表。',
    'D':'联合审计。按完整连通组核对采纳的约束、例外、允许结果和所有最小冲突，复用历史证据。'}
TERMINAL = {'covered','clear','finding','linked','independent','excluded'}


def need(test, msg):
    if not test:
        raise ValueError(msg)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def digest(x):
    return sha(json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False).encode())


def read(path):
    return json.loads((ROOT / path).read_text(encoding='utf8'))


def natural(asc):
    return tuple(int(x) if x.isdigit() else x for x in re.findall(r'[0-9]+|[A-Z]+',asc))


def signature(sig):
    binders = sig.split(' ',1)[1].rsplit(' : ',1)[0]
    groups = re.findall(r'\(([A-Za-z0-9 ]+) : (Bool|Nat|Int|Option Bool|Option Nat|List Bool|List Nat|List \(Bool × Nat\))\)',binders)
    fields = [(k,t) for group,t in groups for k in group.split()]
    need(fields and len(dict(fields)) == len(fields) and
         ' '.join(f'({a} : {t})' for a,t in groups) == binders, 'Unknown parameter structure: '+sig)
    return fields


def subsets(n):
    for size in range(1,n+1):
        yield from combinations(range(n),size)


def verify_source():
    s = read(DISC+'snapshot.json')
    pins = {**PIN, **s['sha256'], DISC+'Certificates.lean':s['proof_sha256']}
    for name, expected in pins.items():
        need(sha((ROOT/name).read_bytes()) == expected,'Source changed, new scope required: '+name)
    state = {}
    paths = sorted((ROOT/'versions/ledger').glob('*.json'))
    for path in paths:
        batch = read(path)
        need(digest({k:v for k,v in batch.items() if k!='sha256'}) == batch['sha256'],'Bad receipt')
        state.update(batch['entries'])
    need(batch['sha256']==s['receipt'],'Receipt changed. Reconcile versions before issuing work.')
    need(set(s['rules'])=={k for k,e in state.items() if e['snapshot']['kind']=='paragraph'}
         and len(s['rules'])==100,'Unregistered or missing paragraphs')
    return s, state, list(pins)+[p.relative_to(ROOT).as_posix() for p in paths]


def scalar_patterns(rec, fields, axes):
    """Partition integer origins at every output cut and the preimage of every cut.
    Returns all disjoint changing contexts from the already certified slice functions.
    A numeric step is oriented upwards. A Boolean-only step anchors its first bit at 0.
    For compound changes either endpoint can be the minimal origin.
    """
    number = next(i for i,(_,t) in enumerate(fields) if t in ('Nat','Int'))
    pos = [i for i in range(len(fields)) if i!=number]
    numeric = number in axes
    lo = 0 if fields[number][1]=='Nat' else None
    runs = {r['fixed']:r for r in rec['runs']}
    need(len(runs)==2**len(pos),'Missing interval slice')
    cuts = {cut for r in runs.values() for cut,_,_ in r['changes']}
    if numeric:
        cuts |= {k-1 for k in cuts}
    bounds = [lo]+sorted(k for k in cuts if lo is None or k>lo)+[None]
    def value(b,n):
        r = runs[b]
        v = r['initial']
        for k,_,z in r['changes']:
            if k<=n:
                v=z
        return v
    def move(b,n,steps,sign):
        return ''.join(str(1-int(x)) if j in steps else x for j,x in zip(pos,b)),n+sign*int(number in steps)
    hits = []
    proper = [p for size in range(1,len(axes)) for p in combinations(axes,size)]
    for left,right in zip(bounds,bounds[1:]):
        n = left if left is not None else (right-1 if right is not None else 0)
        for b in map(''.join,product('01',repeat=len(pos))):
            if not numeric and b[pos.index(axes[0])]=='1':
                continue
            end,m = move(b,n,axes,1)
            start_z,end_z = value(b,n),value(end,m)
            if start_z==end_z:
                continue
            origins = []
            for x,y,z,sign in ((b,n,start_z,1),(end,m,end_z,-1)):
                if all(value(*move(x,y,p,sign))==z for p in proper):
                    origins.append(sign)
            if origins:
                hits.append([left,right,b,end,start_z,end_z,origins])
    return hits


def history(s):
    """Prior website results use different scopes. Keep the original references, never promote them."""
    old = read('lab/catalog.json')
    links = defaultdict(list)
    names = {}
    for r in read('data/rules.json'):
        parts = r['asc'].removeprefix('ASC ').split('、')
        names['R%02d'%r['i']] = [x if '-' in x else parts[0].rsplit('-',1)[0]+'-'+x for x in parts]
    for row in old['rows']:
        for asc in names[row['rule']]:
            links[asc].append([row['id'],row['status'],row['pairs']])
    pairs = {}
    for a,b,kind in s['cross']['pairs']:
        for l,r in product(names[a],names[b]):
            if l!=r:
                pairs.setdefault(tuple(sorted((l,r),key=natural)),[]).append([a,b,kind])
    return links,pairs


def prior(s):
    """Runtime details for each previously examined interaction, including impossible requests."""
    rows = []
    for c in s['cross']['components']:
        for v in product('*01',repeat=len(c['ids'])):
            m = ''.join(v)
            if set(m)=={'*'}:
                continue
            ok = [k for k,w in c['rows'].items() if all(x=='*' or x==y for x,y in zip(m,w))]
            need(bool(ok)==(m not in c['unreachable']), 'Cross evidence mismatch')
            rows.append(dict(group='+'.join(c['ids']),request=m,examples=ok,minimal=m in c['minimal']))
    need(len(rows)==88 and len({(r['group'],r['request']) for r in rows})==88,'Missing historical output requests')
    return rows


def plan():
    s,state,files = verify_source()
    anchors = {line.split()[1]:n for n,line in enumerate((ROOT/DISC/'Certificates.lean').read_text().splitlines(),1)
               if line.startswith('theorem ')}
    links,pairs = history(s)
    ids = sorted(s['rules'],key=natural)
    tasks = {}
    keys = defaultdict(list)
    def add(section,ascs,axes=(),evidence=None,info=None):
        path = section+'/'+('+'.join(ascs))+('/'+'+'.join(axes) if axes else '')
        need(path not in tasks,'Duplicate path '+path)
        record = dict(id=path,stage=section,asc=ascs,axes=list(axes),status='covered' if evidence else 'todo',
                      evidence=evidence,info=info or {},versions=[state[a]['rev'] for a in ascs])
        record['key']=digest(['v1',path,[digest(state[a]) for a in ascs]])
        tasks[path]=record
        keys[section].append(path)
    def proofs(names):
        need(names and all(k in anchors for k in names),f'Missing theorem {names}')
        return [f'Certificates.lean#L{anchors[k]}' for k in names]
    expected=0
    for asc in ids:
        r = s['rules'][asc]
        fields = signature(r['sig'])
        n = len(fields)
        expected+=2**n-1
        fn = r['sig'].split()[0]
        kind=r['category']
        grouped=Counter()
        if kind=='cube':
            need([x for x,_ in fields]==r['args'] and len(r['axes'])==n,'Axis mismatch')
            for a,b,origins in r['joint']:
                grouped[tuple(i for i in range(n) if a[i]!=b[i])]+=1
        for axis in subsets(n):
            names=[fields[i][0] for i in axis]
            i=axis[0]
            info=dict(prior=links[asc])
            ev=None
            stage='A' if len(axis)==1 else 'B'
            if kind=='cube' and stage=='A':
                a=r['axes'][i]
                need(a['axis']==names[0] and a['tested']==2**(n-1),'Missing axis evidence')
                ev=dict(method='lean-axis',tested=a['tested'],hits=a['changed'],
                        refs=proofs([f'partition_{fn}_{names[0]}']))
            elif kind=='cube':
                ev=dict(method='finite-minimal',tested=2**(n-1),hits=grouped[axis],
                        refs=[f'snapshot.json/rules/{asc}/joint','scan.py#joint_moves'])
            elif kind=='scalar':
                patterns=scalar_patterns(r,fields,axis)
                ev=dict(method='interval' if stage=='A' and fields[i][1]!='Bool' else 'interval-derived',
                        hits=len(patterns),patterns=patterns,
                        refs=proofs(['intervals_'+fn+'_'+v['fixed'] for v in r['runs']]))
            elif kind=='optional':
                need(n==1 and len(r['outputs'])==3,'Unsupported optional input')
                ev=dict(method='three-states',tested=3,hits=sum(a!=b for a,b in combinations(r['outputs'],2)),
                        refs=proofs([f'optional_{fn}_{j}' for j in range(3)]))
            elif kind=='targeted_proof' and stage=='A':
                name={'book':'bookStep','flows':'flowStep','fair':'fairStep'}[names[0]]
                ev=dict(method='lean-difference',refs=proofs([name]))
            add(stage,[asc],names,ev,info)
    need(len(tasks)==expected,'Missing parameter subset')
    for a,b in combinations(ids,2):
        add('C',[a,b],info=dict(prior=pairs.get((a,b),[])))
    need(len(keys['C'])==comb(len(ids),2),'Missing pair')
    ordered={k:tasks[k] for stage in 'ABC' for k in keys[stage]}
    for num,t in enumerate(ordered.values(),1):
        t['order']=num
    return ordered, s, files


def groups(tasks):
    """Group once, after every pair has a reviewed decision. Never infer independence from absence."""
    pairs=[t for t in tasks.values() if t['stage']=='C']
    if any(t['status'] not in ('linked','independent') for t in pairs):
        return None
    adj=defaultdict(set)
    for t in pairs:
        if t['status']=='linked':
            a,b=t['asc']
            adj[a].add(b)
            adj[b].add(a)
    result=[]
    seen=set()
    for a in sorted(adj,key=natural):
        if a in seen:
            continue
        stack=[a]
        component=set()
        while stack:
            b=stack.pop()
            component.add(b)
            stack.extend(adj[b]-component)
        seen.update(component)
        ids=sorted(component,key=natural)
        inside=[t for t in pairs if set(t['asc'])<=component]
        key=digest(['v1','D',[(t['key'],t['status'],t.get('proof')) for t in inside]])
        result.append(dict(id='D/'+'+'.join(ids),stage='D',key=key,asc=ids,axes=[],status='todo',
                           versions=[],evidence=None,info={},order=len(tasks)+len(result)+1))
    return result
