"""Read the published reference cases once. Never construct V1's all-pairs list or change claims."""
import argparse
from collections import defaultdict
from itertools import product
from pathlib import Path
import csv
import io
import json
import sys

from cores import Search, digest, encode, require
from routing import route, invalidated
from symbolic import BooleanSearch, benchmark, triage_benchmark

HERE=Path(__file__).resolve().parent
TRACKER=HERE.parent/'tracker'
sys.path.insert(0,str(TRACKER))
from plan import natural, read, verify_source

BASE='d19f5250870ce3c321a86760cf2419e841899f83'


def blank(rid,version):
    return dict(id=rid,revision=version,status='draft',domain='',reads=[],effects=[],
                constraints=[],exceptions='',mapping='',evidence='',reviewer='')


def cards(snapshot,ledger):
    """Seed mappings from the old demos as hints only, never certify by lexical similarity."""
    by_asc=defaultdict(list)
    demos={}
    labels={}
    for rule in read('data/rules.json'):
        rid='R%02d'%rule['i']
        demos[rid]=blank(rid,digest(ledger[rid]))
        parts=rule['asc'].removeprefix('ASC ').split('、')
        head=parts[0].rsplit('-',1)[0]
        for a in parts:
            by_asc[a if '-' in a else head+'-'+a].append(rid)
    for f in read('data/bindings.json'):
        rid=f['pos'].split('.')[0]
        key='fact|'+f['key']+'|'+f['type']+'|'+f['scope']
        demos[rid]['reads'].append(key)
        labels[key]=f['zh']
    for a,b,kind,*_ in read('data/relations.json'):
        key='declared|'+kind+'|'+a+'|'+b
        for rid in (a,b):
            demos[rid]['constraints'].append(key)
    pending=defaultdict(list)
    total=0
    # Import already generated paths once, never run plan.plan() or generate another power set.
    with (TRACKER/'paths.csv').open(encoding='utf8') as inp:
        for row in list(csv.reader(inp))[1:]:
            total+=1
            stage,asc,axis=row[1].split('/')
            require(stage in ('A','B') and asc in snapshot['rules'],'Invalid legacy path')
            if row[3]=='todo':
                pending[asc].append(stage+'/'+axis)
    ids=sorted(snapshot['rules'],key=natural)
    result=[]
    for asc in ids:
        entry=ledger[asc]
        item=blank(asc,digest(entry))
        item['model']=snapshot['rules'][asc]['sig']
        item['title']=snapshot['rules'][asc]['title']
        item['version']=entry['rev']
        item['previous_dependencies']=entry['requires']
        item['demo_refs']=by_asc[asc]
        item['open_at_baseline']=pending[asc]
        # A multi-paragraph demo does not justify copying its bindings into each paragraph.
        # Offer candidate keys for review; the three verified key lists start empty.
        item['hints']=sorted({k for r in by_asc[asc] for k in demos[r]['reads']+demos[r]['constraints']})
        result.append(item)
    return {'expected':ids,'cards':result},list(demos.values()),total


def recover(group):
    """Find impossible signed output requests over the stored, reachable outputs.
    No enumeration of the 3^n possible partial assignments during search.
    """
    ids=group['ids']
    outcomes=sorted(set(group['rows'].values()))
    names=[[rid+'='+b for b in '01'] for rid in ids]
    reject={q:[y for y in outcomes if y[i]!=q[-1]] for i,row in enumerate(names) for q in row}
    case=dict(scope='archived outputs '+digest(group['rows']),treatments=outcomes,rejects=reject,mutex=names)
    result=Search(case).run()
    require(result['complete'],'Budget exhausted, no full set to compare')
    patterns=[]
    for found in result['results']:
        selected=dict(q.split('=') for q in found['core'])
        patterns.append(''.join(selected.get(i,'*') for i in ids))
    require(sorted(patterns)==sorted(group['minimal']),'Core mismatch')
    # Validation against every old classification, performed only for this small reference set.
    checks=0
    bad=set(group['unreachable'])
    for query in map(''.join,product('*01',repeat=len(ids))):
        if query=='*'*len(ids):
            continue
        excluded=any(all(a=='*' or a==b for a,b in zip(mask,query)) for mask in patterns)
        require(excluded==(query in bad),'Mismatch: '+query)
        checks+=1
    return dict(rules=ids,v1_queries=checks,distinct_outputs=len(outcomes),patterns=sorted(patterns),
                search_nodes=result['stats']['nodes'],certificates=result['results'])


def fixed_facts(group):
    """Separate control: preserve V1's declared exclusions at each fixed fact row.
    This adapter enumerates treatments for the small archived groups only.
    """
    ids=group['ids']
    require(len(ids)<=8,'Use an explicit treatment model or a symbolic backend for larger groups')
    pairs=[tuple(ids.index(k) for k in rule['ids']) for rule in group['checks'] if rule['claim']=='exclusive']
    for check in group['checks']:
        require(check['claim'] in ('exclusive','compatible'),'Unsupported archived relationship')
        i,j=(ids.index(k) for k in check['ids'])
        hits=[k for k,row in group['rows'].items() if row[i]==row[j]=='1']
        require(sorted(hits)==sorted(check['hits']),'Archived coexistence witness mismatch')
    cnf=[[-(i+1),-(j+1)] for i,j in pairs]
    ys=[y for y in map(''.join,product('01',repeat=len(ids))) if not any(y[i]==y[j]=='1' for i,j in pairs)]
    cache={}
    conflicts=defaultdict(list)
    for facts,output in group['rows'].items():
        # Same complete set of active requirements and same background => identical question.
        case=dict(scope='v1-declared|'+','.join(ids),treatments=ys,rejects={
            k:[y for y in ys if y[i]=='0'] for i,k in enumerate(ids) if output[i]=='1'})
        engine=Search(case)
        if engine.key not in cache:
            explicit=engine.run()
            model=BooleanSearch(dict(scope=case['scope'],variables=len(ids),background=cnf,
                                     rules={k:[[i+1]] for i,k in enumerate(ids) if output[i]=='1'}))
            implicit=model.run()
            first=model.first()
            require(implicit['complete'] and
                    sorted(c['core'] for c in implicit['results'])==sorted(c['core'] for c in explicit['results']),
                    'Explicit / symbolic conflict mismatch')
            require(first['status']==('one_core' if explicit['results'] else 'feasible'),
                    'First pass mismatch')
            cache[engine.key]=explicit
        answer=cache[engine.key]
        require(answer['complete'],'No complete answer')
        for item in answer['results']:
            conflicts['+'.join(item['core'])].append(facts)
    require(dict(conflicts)==group['conflicts'],'Normative control mismatch')
    return dict(rules=ids,fact_rows=len(group['rows']),distinct_decisions=len(cache),
                memo_hits=len(group['rows'])-len(cache),conflicts=dict(conflicts),
                explicit_and_symbolic_agree=True,checked_relations=len(group['checks']))


def stress(n):
    # Unique n-way minimal conflict. Every rule is essential, deleting it leaves one witness.
    ys=[f'T{i:04}' for i in range(n)]
    case=dict(scope='synthetic diagonal',treatments=ys,rejects={f'R{i:04}':[y] for i,y in enumerate(ys)})
    result=Search(case).run()
    require(result['complete'] and len(result['results'])==1,'Missing synthetic core')
    c=result['results'][0]
    require(len(c['core'])==n and all(case['rejects'][r]==[y] for r,y in c['after_removing'].items()),
            'Incomplete witness')
    return dict(synthetic=True,rules=n,treatments=n,core_size=n,nodes=result['stats']['nodes'])


def synthetic_index(n):
    # Fixed 10-rule coordination units; only the first unit changes on an input revision.
    cards=[]
    for i in range(n):
        item=blank('r'+str(i),'1')
        item['reads']=['fact'+str(i)]
        item['constraints']=['shared'+str(i//10)]
        cards.append(item)
    expected=[c['id'] for c in cards]
    before=route(cards,expected)
    cards[0]['revision']='2'
    after=route(cards,expected)
    delta=invalidated(before,after)
    return dict(synthetic=True,rules=n,pairs=n*(n-1)//2,groups=len(before['groups']),
                incidences=before['incidences'],unions=before['unions'],
                reused_groups=len(delta['reusable']),changed_groups=len(delta['reroute']))


def pilot():
    snapshot,ledger,_=verify_source()
    draft,demos,path_count=cards(snapshot,ledger)
    rows=draft['cards']
    needs=[c for c in rows if c['open_at_baseline']]
    demo_groups=route(demos,[d['id'] for d in demos])
    groups=snapshot['cross']['components']
    require(all(any(g['members']==c['ids'] for g in demo_groups['groups']) for c in groups),
            'Historical dependency group not recovered')
    report=dict(source=BASE,ledger=snapshot['receipt'],pilot_size=len(rows),
                legacy_paths=path_count,legacy_pending=sum(len(c['open_at_baseline']) for c in needs),
                boundary_packages=len(needs),interface_reviews=len(rows),
                legacy_pair_reviews=len(rows)*(len(rows)-1)//2,model_cards_with_hints=sum(bool(c['hints']) for c in rows),
                missing_explicit_dependencies=sum(not c['previous_dependencies'] for c in rows),
                approved_interfaces=0,pilot_clearance=False,
                demo_candidates=demo_groups,archived_requests=[recover(c) for c in groups],
                fixed_facts=[fixed_facts(c) for c in groups],stress=[stress(n) for n in [3,4,10,100,1000]],
                symbolic_chain=benchmark(100),triage=triage_benchmark(20),
                synthetic_index=synthetic_index(23898))
    output=io.StringIO()
    writer=csv.writer(output,lineterminator='\n')
    writer.writerow(['段落','主题','项目修订','接口状态','旧版显式依赖','候选交互映射','原有待查路径数','同一模型的待查路径（起点）'])
    for c in rows:
        writer.writerow([c['id'],c['title'],c['version'],'待复核',','.join(c['previous_dependencies']),
                         ','.join(c['demo_refs']),len(c['open_at_baseline']),' | '.join(c['open_at_baseline'])])
    return report,{'report.json':json.dumps(report,ensure_ascii=False,indent=2)+'\n',
                   'interfaces.json':json.dumps(draft,ensure_ascii=False,indent=2)+'\n',
                   'packages.csv':output.getvalue()}


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--write',action='store_true',help='write baseline artifacts in an empty directory')
    parser.add_argument('--out',type=Path,default=HERE)
    args=parser.parse_args()
    r,files=pilot()
    if args.write:
        require(not any((args.out/key).exists() for key in files),'Do not overwrite reviewed files')
        args.out.mkdir(parents=True,exist_ok=True)
    for name,content in files.items():
        path=args.out/name
        if args.write:
            path.write_text(content,encoding='utf8')
        else:
            require(path.read_text(encoding='utf8')==content,'Baseline drift: '+name)
    print(encode({k:v for k,v in r.items() if k not in ('demo_candidates','archived_requests')}))
    for row in r['archived_requests']:
        print(row['rules'],row['v1_queries'],'queries ->',row['search_nodes'],'nodes',row['patterns'])


if __name__=='__main__':
    main()
