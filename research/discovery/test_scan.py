"""Offline controls. The synthetic fixtures below are not rules of US GAAP."""
from itertools import combinations
import json
import unittest
import scan as s

RESULTS = json.loads((s.HERE / 'snapshot.json').read_text(encoding='utf8'))


class Controls(unittest.TestCase):
    def test_every_small_boolean_function(self):
        # 2^(2^3) truth tables, each with twelve undirected cube edges.
        for table in s.bits(8):
            r = s.certificate(dict(asc='sim',fn='sim',params=list(zip('abc',['Bool']*3))),table,[])
            self.assertEqual(sum(x['tested'] for x in r['axes']),12)
            direct = sum(table[i] != table[j] and bin(i ^ j).count('1') == 1
                         for i,j in combinations(range(8), 2))
            self.assertEqual(sum(x['changed'] for x in r['axes']),direct)

    def test_all_partial_assignments(self):
        # A three-way impossible pattern whose two-way projections are all feasible.
        possible, impossible, mins = s.cores({s.word(row) for row in s.bits(3)} - {'111'})
        self.assertEqual((len(possible),impossible,mins), (25,['111'],['111']))
        # Every nonempty set of three-bit outputs has exactly the correct minimal exclusions.
        for code in range(1,256):
            vs = {format(i,'03b') for i in range(8) if (code >> i) & 1}
            allowed, blocked, mins = s.cores(vs)
            self.assertEqual(len(allowed)+len(blocked),26)
            for p in blocked:
                self.assertEqual(p in mins,not any(s.matches(m,p) for m in blocked if m!=p))

    def test_true_three_way_norm_conflict(self):
        universe = {'a','b','c'}
        active = {'R1':{'a','b'},'R2':{'b','c'},'R3':{'a','c'},'R4':universe}
        self.assertTrue(all(a & b for a,b in combinations(active.values(), 2)))
        self.assertEqual(s.minimal_conflicts(universe,active),[('R1','R2','R3')])
        with self.assertRaises(ValueError):
            s.minimal_conflicts(set(),{})

    def test_disconnected_fact(self):
        group = RESULTS['cross']['components'][0]
        ids = group['ids']
        rows = group['rows']
        rel = {tuple(x['ids']):x['claim'] for x in group['checks']}
        self.assertFalse(s.classify_conflicts(ids,rel,rows))
        # Split only the transferred fact for R11, preserving all other inputs.
        broken = {}
        for facts, out in rows.items():
            for extra in '01':
                other = rows[extra+facts[1:]]
                broken[facts+extra] = out[:2]+other[2]+out[3:]
        self.assertEqual(set(s.classify_conflicts(ids,rel,broken)), set())
        self.assertNotIn('0*1*', s.cores(set(broken.values()))[-1])

    def test_split_unconditional(self):
        group = RESULTS['cross']['components'][0]
        ids,rows = group['ids'],group['rows']
        rel = {tuple(x['ids']):x['claim'] for x in group['checks']}
        broken = {}
        for facts,out in rows.items():
            for extra in '01':
                other = rows[facts[:2]+extra+facts[3:]]
                broken[facts+extra] = out[:3]+other[3]
        self.assertEqual(set(s.classify_conflicts(ids,rel,broken)),{'R11+R12'})

    def test_scalar_cuts_and_unresolved(self):
        self.assertEqual(len(RESULTS['rules']),100)
        self.assertEqual(RESULTS['classes']['unresolved'],33)
        self.assertEqual(RESULTS['rules']['606-10-32-18']['runs'][1]['changes'], [[13,1,0]])
        self.assertEqual(RESULTS['rules']['340-40-25-4']['runs'][-1]['changes'], [[1,2,1],[13,1,0]])
        self.assertEqual(RESULTS['rules']['606-10-25-24']['outputs'], [2,1,0])

    def test_no_missing_files_or_proofs(self):
        for path, h in RESULTS['sha256'].items():
            self.assertEqual(s.sha((s.ROOT / path).read_bytes()),h)
        self.assertEqual(s.sha((s.HERE / 'Certificates.lean').read_bytes()),RESULTS['proof_sha256'])
        for group in RESULTS['cross']['components']:
            self.assertEqual(group['conflicts'],{})
        self.assertEqual(len(RESULTS['cross']['pairs']),78)


if __name__ == '__main__':
    unittest.main()
