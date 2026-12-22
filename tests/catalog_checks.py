"""Local corpus checks and negative controls. Run from repository root."""
import sys, unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import catalog, lab_proof, findings, run

class CatalogTests(unittest.TestCase):
    def setUp(self):
        self.args=[catalog.load(n) for n in ('terms','bindings','rules','schema')]

    def test_dictionary(self):
        audit=catalog.check(*self.args)
        self.assertEqual(audit['occurrences'],446)
        self.assertEqual(audit['collisions']['servicecost'],['G168','G169'])
        self.assertEqual(audit['shared'],5)

    def test_lost_source(self):
        self.args[0]['G023']['refs']=[]
        with self.assertRaises(ValueError):catalog.check(*self.args)

    def test_wrong_version(self):
        self.args[0]['G023']['refs'][0]['variant']=2
        with self.assertRaises(ValueError):catalog.check(*self.args)

    def test_broken_control(self):
        next(b for b in self.args[1] if b['pos']=='R06.transferred')['key']='other'
        with self.assertRaises(ValueError):catalog.check(*self.args)

    def test_merged_rights(self):
        next(b for b in self.args[1] if b['pos']=='R03.rightToDate')['key']='unconditionalRight'
        with self.assertRaises(ValueError):catalog.check(*self.args)

    def test_no_untrusted_code(self):
        table=findings.data(catalog.read('lab.html'))
        for req in ({'pair':0,'split':False,'code':'arbitrary'}, {'pair':-1,'split':True}, {'pair':0,'split':1}):
            with self.assertRaises(ValueError):lab_proof.pair(req,table,run.lean)

    def test_pair_proofs(self):
        table=findings.data(catalog.read('lab.html'))
        for i in range(len(table['relations'])):
            for split in [False,True]:
                result=lab_proof.pair(dict(pair=i,split=split),table,run.lean)
                self.assertIn('does not depend on any axioms',result['log'])
                if not split:
                    self.assertIn('overlapExample' if i in (1,3) else 'noOverlap',result['log'])

if __name__=='__main__':unittest.main()
