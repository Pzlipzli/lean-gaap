"""Minimal conflicts over implicit Boolean choices. Reference backend, no external packages."""
import argparse
import json
from pathlib import Path

from cores import Limit, Search, digest, ones, read_json, require


def holds(clause, true_vars):
    return any((abs(lit) in true_vars)==(lit>0) for lit in clause)


def model(clauses, limit):
    """Iterative DPLL. A set of true variables is a witness, None means unsatisfiable.
    An interrupted decision returns neither answer. Unconstrained variables default to false.
    """
    pending=[{}]
    while pending:
        a=pending.pop()
        while True:
            if limit<=0:
                raise Limit('solver budget: increase --solver-limit and resume')
            limit-=1
            shortest=None
            changed=False
            for clause in clauses:
                if any(a.get(abs(lit))==(lit>0) for lit in clause):
                    continue
                unbound=[lit for lit in clause if abs(lit) not in a]
                if not unbound:
                    break
                if len(unbound)==1:
                    lit=unbound[0]
                    a[abs(lit)]=lit>0
                    changed=True
                elif shortest is None or len(unbound)<len(shortest):
                    shortest=unbound
            else:
                if changed:
                    continue
                if shortest is None:
                    return {v for v,b in a.items() if b}
                v=abs(shortest[0])
                pending.append({**a,v:True})
                pending.append({**a,v:False})
            break
    return None


class BooleanSearch(Search):
    """Conjunction of background facts and one CNF per selected rule."""
    def __init__(self,case,solver_limit=10000):
        require(set(case)=={'scope','variables','background','rules'},'Invalid CNF fields')
        require(isinstance(case['scope'],str) and case['scope'].strip(),'Missing scope')
        n=case['variables']
        require(type(n) is int and n>0 and type(solver_limit) is int and solver_limit>0,'Invalid bounds')
        rows=case['rules']
        require(isinstance(rows,dict) and all(isinstance(k,str) and k for k in rows),'Bad ids')
        self.rules=sorted(rows)
        self.background=case['background']
        self.blocks=[rows[k] for k in self.rules]
        for block in [self.background]+self.blocks:
            require(isinstance(block,list) and all(isinstance(c,list) and
                    all(type(i) is int and 1<=abs(i)<=n for i in c) for c in block),'Bad clause')
        self.limit=solver_limit
        self.key=digest(['boolean-v1',case])
        self.mutex=[0]*len(self.rules)

    def solve(self,selected):
        cs=self.background+[c for i in ones(selected) for c in self.blocks[i]]
        return model(cs,self.limit)

    def first(self):
        """Existence plus one inclusion-minimal explanation in at most n+2 solver calls."""
        calls=0
        def query(selected):
            nonlocal calls
            calls+=1
            return self.solve(selected)

        chosen=(1<<len(self.rules))-1
        result={'key':self.key,'mode':'first','all_cores_enumerated':False}
        try:
            y=query(chosen)
            if y is not None:
                return dict(result,status='feasible',all_cores_enumerated=True,witness=sorted(y),calls=calls)
            require(query(0) is not None,'Inconsistent background: repair facts before checking rules')
            deletion={}
            for i in reversed(range(len(self.rules))):
                smaller=chosen ^ (1<<i)
                witness=query(smaller)
                if witness is None:
                    chosen=smaller
                else:
                    # Later removals only relax this witness's obligations.
                    deletion[self.rules[i]]=sorted(witness)
            first=dict(core=sorted(deletion),after_removing=deletion)
            out=dict(result,status='one_core',calls=calls,**first)
            if chosen==(1<<len(self.rules))-1:
                # Every proper subset is feasible. This is the only possible minimal core.
                out['all_cores_enumerated']=True
            else:
                body=self.run(0)['checkpoint']['state']
                body['results']=[first]
                body['stats']['seed']=hex(chosen)
                out['checkpoint']=dict(state=body,checksum=digest(body))
            return out
        except Limit as e:
            return dict(result,status='unknown',calls=calls,reason=str(e).replace(' and resume',' and retry'))

    def expand(self,chosen,available,results,stats):
        seed=int(stats.get('seed','0'),16)
        if seed and chosen & seed==seed:
            # The first core was already reported. Neither it nor a superset can be new.
            stats['redundant']+=1
            return None
        if seed and (chosen & ~seed)==0:
            # Reuse a deletion witness from the first pass for any subset it certifies.
            missing=self.rules[next(ones(seed & ~chosen))]
            y=set(results[0]['after_removing'][missing])
        else:
            y=self.solve(chosen)
        if not chosen and not seed:
            require(y is not None,'Inconsistent background: repair facts before checking rules')
            if self.solve(available) is not None:
                return 0  # All rules have a common witness, so every subset does.
        if y is not None:
            # Every conflicting extension must invalidate this particular treatment.
            return sum(1<<i for i in ones(available) if any(not holds(c,y) for c in self.blocks[i]))
        deletion={}
        for i in ones(chosen):
            witness=self.solve(chosen ^ (1<<i))
            if witness is None:
                stats['redundant']+=1
                return None
            deletion[self.rules[i]]=sorted(witness)
        results.append(dict(core=sorted(deletion),after_removing=deletion))
        return None


def chain(n):
    require(n>=2,'Need at least two rules')
    rows={'r0000001':[[1]]}
    for i in range(1,n-1):
        rows[f'r{i+1:07}']=[[-i,i+1]]
    rows[f'r{n:07}']=[[-(n-1)]]
    return dict(scope='Synthetic implication chain',variables=n-1,background=[],rules=rows)


def duplicate_chain(n):
    case=chain(n)
    case['scope']='Synthetic chain with two separate rules per step'
    case['rules']={key+suffix:row for key,row in case['rules'].items() for suffix in 'ab'}
    return case


def triage_benchmark(n):
    result=BooleanSearch(duplicate_chain(n)).first()
    require(result['status']=='one_core' and len(result['core'])==n,'Expected one explanation')
    return dict(synthetic=True,rules=2*n,cores_by_construction=2**n,enumerated=1,
                calls=result['calls'],core_size=n,all_cores_enumerated=False)


def benchmark(n):
    result=BooleanSearch(chain(n)).run()
    require(result['complete'] and len(result['results'])==1 and len(result['results'][0]['core'])==n,
            'Unexpected synthetic result')
    return dict(synthetic=True,rules=n,implicit_assignments=f'2^{n-1}',nodes=result['stats']['nodes'],
                core_size=n,deletion_witnesses=len(result['results'][0]['after_removing']))


def main():
    p=argparse.ArgumentParser()
    source=p.add_mutually_exclusive_group(required=True)
    source.add_argument('--case',type=Path)
    source.add_argument('--chain',type=int)
    source.add_argument('--duplicate-chain',type=int)
    p.add_argument('--first',action='store_true',help='Only ask for existence and one explanation')
    p.add_argument('--budget',type=int,default=100000)
    p.add_argument('--solver-limit',type=int,default=10000)
    p.add_argument('--resume',type=Path)
    args=p.parse_args()
    if args.chain is not None:
        case=chain(args.chain)
    elif args.duplicate_chain is not None:
        case=duplicate_chain(args.duplicate_chain)
    else:
        case=read_json(args.case)
    if args.first and (args.resume or args.budget!=100000):
        p.error('--first only supports a per-call solver budget')
    state=read_json(args.resume)['checkpoint'] if args.resume else None
    engine=BooleanSearch(case,args.solver_limit)
    result=engine.first() if args.first else engine.run(args.budget,state)
    print(json.dumps(result,ensure_ascii=False,indent=2))


if __name__=='__main__':
    main()
