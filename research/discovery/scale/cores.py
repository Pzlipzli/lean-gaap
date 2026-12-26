"""Enumerate inclusion-minimal inconsistent sets for a fixed finite decision, without a k limit."""
import argparse
from hashlib import sha256
import json
from pathlib import Path

VERSION = 'finite-cover-v1'


def require(cond, msg):
    if not cond:
        raise ValueError(msg)


def read_json(path):
    def unique(pairs):
        out=dict(pairs)
        require(len(out)==len(pairs),'Duplicate JSON key')
        return out
    return json.loads(path.read_text(encoding='utf8'),object_pairs_hook=unique)


def encode(x):
    return json.dumps(x, ensure_ascii=False, separators=(',', ':'), sort_keys=True)


def digest(x):
    return sha256(encode(x).encode()).hexdigest()


def ones(bits):
    while bits:
        b = bits & -bits
        yield b.bit_length()-1
        bits ^= b


class Limit(Exception):
    """The current node has not been decided."""


class Search:
    """One case: rejectors per treatment, plus optional mutually exclusive query literals.
    Rules with an empty rejection set have no effect. Never use an empty treatment domain.
    """
    def __init__(self, case):
        require(isinstance(case, dict) and set(case) <= {'scope','treatments','rejects','mutex'}, 'Invalid fields')
        require(isinstance(case['scope'],str) and case['scope'].strip(), 'Name the exact facts and edition')
        ys, rows = case['treatments'], case['rejects']
        require(isinstance(ys,list) and ys and all(isinstance(x,str) and x for x in ys)
                and len(set(ys))==len(ys),'Invalid or empty treatment universe')
        require(isinstance(rows,dict) and all(isinstance(k,str) and k for k in rows), 'Bad rules')
        self.rules=sorted(rows)
        indices={v:i for i,v in enumerate(self.rules)}
        blockers={a:0 for a in ys}
        for i,r in enumerate(self.rules):
            require(isinstance(rows[r],list) and len(rows[r])==len(set(rows[r])) and
                    all(y in blockers for y in rows[r]), 'Invalid rejection list: '+r)
            for y in rows[r]:
                blockers[y] |= 1<<i
        # A rare uncovered treatment usually gives a small branching factor.
        self.options=sorted(ys,key=lambda y:(bin(blockers[y]).count('1'),y))
        self.blockers=[blockers[y] for y in self.options]
        order={y:i for i,y in enumerate(self.options)}
        self.full=(1<<len(ys))-1
        self.cover=[sum(1<<order[y] for y in rows[r]) for r in self.rules]
        self.mutex=[0]*len(self.rules)
        for pair in case.get('mutex',[]):
            require(isinstance(pair,list) and len(pair)==2 and all(x in indices for x in pair)
                    and pair[0]!=pair[1], 'Invalid mutually exclusive query')
            i,j=(indices[x] for x in pair)
            self.mutex[i]|=1<<j
            self.mutex[j]|=1<<i
        self.key=digest([VERSION,case['scope'],self.rules,self.options,
                         [hex(i) for i in self.cover],[hex(i) for i in self.mutex]])

    def describe(self, selected):
        # private = treatments rejected by exactly one selected rule.
        covered=private=0
        for i in ones(selected):
            mask=self.cover[i]
            private=(private & ~mask) | (mask & ~covered)
            covered |= mask
        return covered,private

    def certificate(self,selected,private):
        out={}
        for i in ones(selected):
            unique=private & self.cover[i]
            require(unique,'Missing deletion witness')
            out[self.rules[i]]=self.options[next(ones(unique))]
        return dict(core=sorted(out),after_removing=out)

    def expand(self,chosen,available,results,stats):
        covered,private=self.describe(chosen)
        if any(not (private & self.cover[i]) for i in ones(chosen)):
            stats['redundant']+=1
            return None
        if covered==self.full:
            results.append(self.certificate(chosen,private))
            return None
        pivot=next(ones(self.full ^ covered))
        return self.blockers[pivot] & available

    def run(self,budget=100000,checkpoint=None):
        """Count a visited search node once, even across checkpoints. No recursion limit."""
        require(isinstance(budget,int) and budget>=0,'Invalid node budget')
        if checkpoint is None:
            stack=[(0,(1<<len(self.rules))-1,None)]
            stats={'nodes':0,'dead':0,'redundant':0}
            results=[]
        else:
            body=checkpoint['state']
            require(checkpoint['checksum']==digest(body) and body['key']==self.key,
                    'Stale or damaged checkpoint')
            stack=[(int(a,16),int(b,16),None if c is None else int(c,16)) for a,b,c in body['stack']]
            stats=dict(body['stats'])
            results=list(body['results'])
        reason="node budget"
        remaining=budget
        while stack:
            chosen,available,candidates=stack[-1]
            if candidates is None:
                if not remaining:
                    break
                remaining-=1
                stats['nodes']+=1
                try:
                    candidates=self.expand(chosen,available,results,stats)
                except Limit as e:
                    stats['nodes']-=1
                    reason=str(e)
                    break
                if candidates is None:
                    stack.pop()
                    continue
                if not candidates:
                    stats['dead']+=1
                    stack.pop()
                    continue
            if not candidates:
                stack.pop()
                continue
            # Partition all remaining extensions by the first rejector chosen for pivot.
            bit=candidates & -candidates
            available ^= bit
            stack[-1]=(chosen,available,candidates ^ bit)
            stack.append((chosen|bit,available & ~self.mutex[bit.bit_length()-1],None))
        out=dict(key=self.key,complete=not stack,stats=dict(stats),results=results)
        if stack:
            out['reason']=reason
            body=dict(key=self.key,stats=stats,results=results,
                      stack=[[hex(a),hex(b),None if c is None else hex(c)] for a,b,c in stack])
            out['checkpoint']=dict(state=body,checksum=digest(body))
        return out


def main():
    cli=argparse.ArgumentParser()
    cli.add_argument('case',type=Path)
    cli.add_argument('--budget',type=int,default=100000)
    cli.add_argument('--resume',type=Path,help='prior incomplete JSON result')
    args=cli.parse_args()
    case=read_json(args.case)
    prior=None
    if args.resume:
        prior=read_json(args.resume)['checkpoint']
    print(json.dumps(Search(case).run(args.budget,prior),ensure_ascii=False,indent=2))


if __name__=='__main__':
    main()
