"""Independent tiny powerset and truth-table controls, never used to dispatch work."""
from copy import deepcopy
from itertools import combinations, product
from random import Random
import unittest

from cores import Search
from routing import invalidated, route
from symbolic import BooleanSearch, chain, duplicate_chain, triage_benchmark


def brute(ids, options, allows, mutex=()):
    """By definition, every strict subset of a minimal conflict is feasible."""
    cores=set()
    for n in range(1,len(ids)+1):
        for group in combinations(sorted(ids),n):
            if any(set(pair)<=set(group) for pair in mutex):
                continue
            if any(set(c)<=set(group) for c in cores):
                continue
            if not any(all(allows(i,y) for i in group) for y in options):
                cores.add(group)
    return cores


def valid(formula, y):
    # Convert a complete assignment into its set of signed literals.
    return all(set(clause).intersection(y) for clause in formula)


def card(name,reads=(),effects=(),constraints=()):
    return dict(id=name,revision='1',status='draft',reads=list(reads),
                effects=list(effects),constraints=list(constraints))


class Checks(unittest.TestCase):
    def check_cores(self,result,ids,options,allows,mutex=(),decode=lambda y:y):
        self.assertTrue(result['complete'])
        keys=[tuple(c['core']) for c in result['results']]
        self.assertEqual(len(keys),len(set(keys)))
        self.assertEqual(set(keys),brute(ids,options,allows,mutex))
        for entry in result['results']:
            self.assertEqual(set(entry['core']),set(entry['after_removing']))
            for removed,w in entry['after_removing'].items():
                y=decode(w)
                self.assertIn(y,options)
                self.assertEqual([i for i in entry['core'] if not allows(i,y)],[removed])

    def test_all_4096_relations(self):
        ys=list('abc')
        for matrix in product(range(8),repeat=4):
            rows={str(i):[y for j,y in enumerate(ys) if m & (1<<j)] for i,m in enumerate(matrix)}
            result=Search(dict(scope='test',treatments=ys,rejects=rows)).run()
            self.check_cores(result,rows,ys,lambda i,y:y not in rows[i])

    def test_multiple_and_mutex(self):
        rows={'A':['a'],'B':['a'],'C':['b'],'D':['a','b']}
        for pairs in ([],[['A','C']],[['A','C'],['C','B']]):
            result=Search(dict(scope='mutex',treatments=['a','b'],rejects=rows,mutex=pairs)).run()
            self.check_cores(result,rows,['a','b'],lambda i,y:y not in rows[i],pairs)

    def test_random_cnf(self):
        rng=Random(606)
        for _ in range(250):
            n=rng.randint(2,5)
            variables=range(1,n+1)
            space=list(product(*[(-i,i) for i in variables]))
            def clause():
                return [rng.choice([-1,1])*rng.choice(variables) for _ in range(rng.randint(1,3))]
            bg=[clause() for _ in range(rng.randrange(4))]
            options=[y for y in space if valid(bg,y)]
            if not options:
                bg,options=[],space
            rows={str(i):[clause() for _ in range(rng.randrange(4))] for i in range(rng.randint(3,7))}
            case=dict(scope='test',variables=n,background=bg,rules=rows)
            result=BooleanSearch(case).run()
            self.check_cores(result,rows,options,lambda i,y:valid(rows[i],y),
                             decode=lambda w:tuple(i if i in w else -i for i in variables))

            first=BooleanSearch(case).first()
            self.assertLessEqual(first['calls'],len(rows)+2)
            if result['results']:
                self.assertEqual(first['status'],'one_core')
                self.assertIn(first['core'],[entry['core'] for entry in result['results']])
                if first['all_cores_enumerated']:
                    self.assertEqual(len(result['results']),1)
                else:
                    continued=BooleanSearch(case).run(checkpoint=first['checkpoint'])
                    self.assertTrue(continued['complete'])
                    self.assertEqual(sorted(c['core'] for c in continued['results']),
                                     sorted(c['core'] for c in result['results']))
                for removed,w in first['after_removing'].items():
                    y=tuple(i if i in w else -i for i in variables)
                    self.assertIn(y,options)
                    self.assertEqual([i for i in first['core'] if not valid(rows[i],y)],[removed])
            else:
                self.assertEqual(first['status'],'feasible')
                self.assertEqual(first['calls'],1)
                y=tuple(i if i in first['witness'] else -i for i in variables)
                self.assertIn(y,options)
                self.assertTrue(all(valid(row,y) for row in rows.values()))

    def test_combinatorial_output(self):
        for n in range(2,9):
            result=BooleanSearch(duplicate_chain(n)).run()
            self.assertTrue(result['complete'])
            self.assertEqual(len(result['results']),2**n)
        engine=BooleanSearch(duplicate_chain(4))
        first=engine.first()
        step=engine.run(3,first['checkpoint'])
        result=engine.run(checkpoint=step['checkpoint'])
        self.assertEqual(result['results'][0]['core'],first['core'])
        self.assertEqual(len({tuple(c['core']) for c in result['results']}),16)
        self.assertEqual(len(result['results']),16)
        self.assertEqual(triage_benchmark(20)['calls'],42)
        self.assertEqual(BooleanSearch(chain(7),1).first()['status'],'unknown')

    def test_mixed_orders(self):
        case=chain(4)
        case['rules'].update(always_false=[[]],positive=[[2]],negative=[[-2]])
        result=BooleanSearch(case).run()
        self.assertEqual(sorted(len(x['core']) for x in result['results']),[1,2,3,3,4])

    def test_resume(self):
        case=dict(scope='t',treatments=list('ab'),rejects={'a':['a'],'b':['b'],'c':['b']})
        for engine in (Search(case),BooleanSearch(chain(5))):
            result=engine.run(0)
            self.assertFalse(result['complete'])
            for _ in range(20):
                result=engine.run(1,result['checkpoint'])
                if result['complete']:
                    break
            self.assertEqual(result,engine.run())
        state=Search(case).run(1)['checkpoint']
        with self.assertRaises(ValueError):
            Search(dict(case,scope='new edition')).run(checkpoint=state)
        state['state']['stack'].clear()
        with self.assertRaises(ValueError):
            Search(case).run(checkpoint=state)

    def test_unknown(self):
        engine=BooleanSearch(chain(7),1)
        result=engine.run()
        self.assertFalse(result['complete'])
        self.assertIn('solver budget',result['reason'])
        retry=BooleanSearch(chain(7))
        self.assertEqual(retry.run(checkpoint=result['checkpoint']),retry.run())

    def test_bad_inputs(self):
        with self.assertRaises(ValueError):
            Search(dict(scope='t',treatments=[],rejects={}))
        with self.assertRaises(ValueError):
            BooleanSearch(dict(chain(2),background=[[1],[-1]])).run()
        with self.assertRaises(ValueError):
            BooleanSearch(dict(chain(3),background=[[3]]))

    def test_routing(self):
        rows=[card('A',effects=['x']),card('B',['x'],['y'],['sum']),
              card('C',constraints=['sum']),card('D',['u','v'])]
        ids=list('ABCD')
        a=route(rows,ids)
        self.assertFalse(a['ready_for_separation_review'])
        self.assertEqual([g['members'] for g in a['groups']],[list('ABC'),['D']])
        edited=deepcopy(rows)
        edited[-1]['reads'].reverse()
        self.assertEqual(route(edited[::-1],ids),a)
        edited[0]['revision']='2'
        b=route(edited,ids)
        self.assertEqual(len(invalidated(a,b)['reusable']),1)
        edited[-1]['reads'].append('y')
        c=route(edited,ids)
        self.assertEqual(len(invalidated(b,c)['retired']),2)
        self.assertEqual(len(invalidated(c,b)['reroute']),2)
        with self.assertRaises(ValueError):
            route(rows[:3],ids)
        with self.assertRaises(ValueError):
            route(rows+[rows[0]],ids)
        with self.assertRaises(ValueError):
            route([dict(rows[0],status='reviewed')],['A'])


if __name__=='__main__':
    unittest.main()
