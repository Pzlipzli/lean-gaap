"""Index rule-to-key incidences, not rule pairs. No fuzzy match may exclude a rule."""
import argparse
import json
from pathlib import Path

from cores import digest, read_json, require


def route(cards, expected):
    """Conservative candidate components. A decision to split still needs scope review."""
    items={}
    waiting=[]
    parent={}
    rank={}
    anchors={}
    incidence=0
    unions=0

    def root(a):
        while parent[a]!=a:
            parent[a]=parent[parent[a]]
            a=parent[a]
        return a

    def connect(a,b):
        nonlocal unions
        a,b=root(a),root(b)
        if a==b:
            return
        if rank[a]<rank[b]:
            a,b=b,a
        parent[b]=a
        if rank[a]==rank[b]:
            rank[a]+=1
        unions+=1

    for obj in cards:
        name=obj['id']
        require(isinstance(name,str) and name and name not in items,'Repeated or missing rule id')
        require(isinstance(obj['revision'],str) and obj['revision'],'Missing revision')
        require(obj['status'] in ('draft','reviewed'),'Invalid review status')
        ready=obj['status']=='reviewed'
        for field in ('reads','effects','constraints'):
            xs=obj[field]
            require(isinstance(xs,list) and all(isinstance(x,str) and x.strip() for x in xs),
                    'Bad keys in '+name)
            require(len(xs)==len(set(xs)), 'Repeated key in '+name)
        if ready:
            require(all(isinstance(obj.get(k),str) and obj[k].strip()
                        for k in ('domain','exceptions','evidence','reviewer','mapping'))
                    and obj['effects'], 'Reviewed card needs scope, effects, mapping and evidence')
        else:
            waiting.append(name)
        items[name]=dict(obj,**{f:sorted(obj[f]) for f in ('reads','effects','constraints')})
        parent[name]=name
        rank[name]=0
        # One shared key space: producer/consumer and two writers must meet.
        # Even a single constraint spanning many rules remains one node, not a clique.
        for k in sorted(set(obj['reads']+obj['effects']+obj['constraints'])):
            incidence+=1
            if k in anchors:
                connect(name,anchors[k])
            else:
                anchors[k]=name
    require(set(items)==set(expected) and len(items)==len(expected),'Inventory and cards differ')
    components={}
    for name in sorted(items):
        components.setdefault(root(name),[]).append(name)
    groups=[]
    for names in components.values():
        key=digest(['routing-v1',[items[n] for n in names]])
        groups.append(dict(id=key,members=names))
    return dict(rules=len(items),keys=len(anchors),incidences=incidence,unions=unions,
                pending=sorted(waiting),ready_for_separation_review=bool(items) and not waiting,
                groups=groups)


def invalidated(before,after):
    """Old and new groups are matched by all member revisions, mappings and constraints."""
    old={g['id']:g['members'] for g in before['groups']}
    new={g['id']:g['members'] for g in after['groups']}
    return dict(reusable=sorted(new.keys()&old.keys()),retired=sorted(old.keys()-new.keys()),
                reroute=sorted(new.keys()-old.keys()))


def main():
    p=argparse.ArgumentParser()
    p.add_argument('file',type=Path)
    p.add_argument('--previous',type=Path)
    args=p.parse_args()
    def load(path):
        x=read_json(path)
        return route(x['cards'],x['expected'])
    index=load(args.file)
    if args.previous:
        index['delta']=invalidated(load(args.previous),index)
    print(json.dumps(index,ensure_ascii=False,indent=2))


if __name__=='__main__':
    main()
