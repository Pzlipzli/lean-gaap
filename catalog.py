"""Validate the research dictionary and render the two reference pages."""
from pathlib import Path
from collections import defaultdict,Counter
import json,re,unicodedata
from xml.etree import ElementTree
import lab_build

ROOT=Path(__file__).resolve().parent
read=lab_build.read
def load(name):return json.loads(read('data/'+name+'.json'))
def verify(ok,msg):
    if not ok:raise ValueError(msg)

def references():
    # Local lookup only. Never embed the taxonomy in generated or shared HTML.
    source=ROOT/'.local/us-gaap-ref-2026.xml'
    if not source.exists():return []
    root=ElementTree.parse(source)
    ns='{http://www.w3.org/1999/xlink}'
    by_id,links,concepts={},{},defaultdict(set)
    for r in root.findall('.//{*}reference'):
        d={c.tag.split('}')[-1]:c.text for c in r}
        if d.get('Publisher')!='FASB' or d.get('Name')!='Accounting Standards Codification':continue
        code='-'.join(d.get(k,'') for k in ('Topic','SubTopic','Section','Paragraph'))
        if not re.fullmatch(r'\d{3}-\d{2,3}-S?\d{2}-\d+[A-Z]*',code):continue
        uri=d.get('URI','')
        if not uri.startswith('https://asc.fasb.org/') or not uri.endswith('/'+code):continue
        links[code]=uri
        by_id[r.get(ns+'label')]=code
    loc={x.get(ns+'label'):x.get(ns+'href').split('#')[-1] for x in root.findall('.//{*}loc')}
    for a in root.findall('.//{*}referenceArc'):
        to=by_id.get(a.get(ns+'to'))
        tag=loc.get(a.get(ns+'from'))
        if to and tag:concepts[to].add(tag)
    return [[code,links[code],sorted(concepts[code])] for code in sorted(links)]

def paragraph_ids(r):
    ids=r['asc'].removeprefix('ASC ').split('、')
    head=ids[0].rsplit('-',1)[0]
    return [x if '-' in x else head+'-'+x for x in ids]

def check(terms,bindings,rules,scenes):
    decisions=[line.split('|') for line in read('data/decisions.txt').splitlines() if line and not line.startswith('#')]
    occurrences=load('occurrences')
    known=Counter((x['id'],x['topic'],x['asu'],x['variant'],x['pdfSectionPage']) for x in occurrences)
    found=Counter()
    names=defaultdict(set)
    for k,t in terms.items():
        verify(t['id']==k and all(t[f] and t[f].strip() for f in ('zh','en','note')) and t['refs'],k+' 缺少词义或来源')
        for ref in t['refs']:
            verify(ref['url'].startswith('https://') and ref['cite'],k+' 缺少段落定位')
            if k.startswith('G'):
                page=int(ref['url'].split('#page=')[-1])
                found[k,ref['scope'],ref['asu'],ref['variant'],page]+=1
        for alias in [t['zh'],t['en'],*t['hints'],*scenes['hints'].get(k,[])]:
            norm=re.sub(r'[\s\-‐‑–—]+','',unicodedata.normalize('NFKC',alias).casefold())
            if norm:names[norm].add(k)
    verify(known==found,'词义版本、专题、来源或页码与独立登记表不符 '+str(list((known-found).keys())[:3]))
    verify(set(scenes['hints'])|set(scenes['context'])<=set(terms),'存在未登记的检索词指向')
    specs,_=lab_build.schema()
    verify([s['id'] for s in specs]==[f'R{r["i"]:02d}' for r in rules],'规则目录与 Lean 定义次序不一致')
    params={r['id']+'.'+f['name']:f['type'] for r in specs for f in r['fields']}
    fields={b['pos']:b for b in bindings}
    verify(len(fields)==len(bindings) and fields.keys()==params.keys(),'Lean 参数与字段映射未逐一对应')
    groups=defaultdict(set)
    graph=defaultdict(set)
    for b in bindings:
        pos=b['pos']
        verify(params[pos]==b['type'] and b['links'] and all(k in terms for k in b['links']) and b['scope'] and b['key'],pos+' 缺少类型或词义映射')
        groups[b['key']].add(pos)
    for a,b,mode,note in decisions:
        verify((a in terms and b in terms or a in fields and b in fields) and note,'词义判别缺少对照项 '+a+' '+b)
        if a in fields:
            verify((fields[a]['key']==fields[b]['key'])==(mode=='条件共享'),a+' 和 '+b+' 的语义键与判别表不符')
        if mode=='条件共享':
            graph[a].add(b)
            graph[b].add(a)
    for key,positions in groups.items():
        verify(len({(fields[k]['scope'],fields[k]['type']) for k in positions})==1,'同一个键有多个口径或类型 '+key)
        queue=[next(iter(positions))]
        seen=set()
        while queue:
            k=queue.pop()
            if k not in seen:
                seen.add(k)
                queue.extend(graph[k])
        verify(seen==positions,'没有条件共享依据 '+key)
    return dict(decisions=decisions,occurrences=sum(found.values()),collisions={s:sorted(v) for s,v in names.items() if len(v)>1},
                scopes=len({x['topic'] for x in occurrences}),shared=sum(len(x)>1 for x in groups.values()))

def paragraph_catalog():
    """Only public IDs, statuses, links and original Lean code enter the static page."""
    import csv
    sources={}
    for line in read('Pilot100/README.md').splitlines():
        hit=re.search(r'\[([0-9A-Z-]+)\]\(Rules.lean#.*?\]\((https://[^)]+)\)',line)
        if hit:sources[hit[1]]=hit[2]
    cache={}
    paragraphs={}
    claims={}
    for path in sorted((ROOT/'coverage/lists').glob('*.csv')):
        for row in csv.DictReader(path.read_text(encoding='utf-8').splitlines()):
            code=row['asc']
            if row['status']=='claimed':claims[code]=row['owner']
            if row['status']!='done':continue
            file,anchor=row['lean'].split('#L')
            verify(file=='Pilot100/Rules.lean' or re.fullmatch(r'Formalization/Rules/[A-Za-z0-9_]+\.lean',file),file)
            if file not in cache:cache[file]=read(file).splitlines()
            lines=cache[file]
            start=int(anchor)-1
            marker='-- ASC '+code+' · '
            verify(lines[start].startswith(marker),'清单与 Lean 锚点不一致 '+code)
            end=next((i for i in range(start+1,len(lines)) if lines[i].startswith(('-- ASC ','end '))),len(lines))
            block=lines[start+1:end]
            definition=next(i for i,s in enumerate(block) if s.startswith('def '))
            source=next((s[11:] for s in block[:definition] if s.startswith('-- Source: ')),sources.get(code,''))
            verify(source.startswith('https://'),'缺少段落来源 '+code)
            scope=' '.join(s.removeprefix('-- ').removeprefix('Scope: ') for s in block[:definition]
                           if s.startswith('-- ') and not s.startswith('-- Source: '))
            paragraphs[code]=dict(title=lines[start][len(marker):],scope=scope,source=source,
                                  path=row['lean'],code='\n'.join(block[definition:]).strip())
    return dict(inventory=read('coverage/inventory.txt'),paragraphs=paragraphs,claims=claims)

def build(model,terms,bindings,rules,schema,defs):
    audit=check(terms,bindings,rules,schema)
    shared=dict(terms=terms,bindings=bindings,rules=[dict(r,paragraphs=paragraph_ids(r)) for r in rules],
                schema=schema,defs=defs,audit=audit,relations=load('relations'))
    for page,title in [('dictionary','会计术语词典'),('rules','准则与 Lean')]:
        html=(read('app/catalog.html').replace('@@TITLE@@',title).replace('@@PAGE@@',page)
              .replace('@@STYLE@@',read('app/style.css')+'\n'+read('app/catalog.css'))
              .replace('@@CONTENT@@',lab_build.packed({**shared,**paragraph_catalog()} if page=='rules' else shared)).replace('@@SCRIPT@@',read('app/catalog.js')))
        target=ROOT/(page+'.html')
        target.write_text(lab_build.layout(html,model,page),encoding='utf-8')
