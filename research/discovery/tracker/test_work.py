"""Offline, including an actual two-writer collision against a throwaway bare Git repo."""
import copy
from itertools import combinations, product
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch
import work as w
from plan import plan, prior, groups, scalar_patterns, signature, natural


class Checks(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog,cls.s,_=plan()

    def setUp(self):
        self.t={k:t.copy() for k,t in self.catalog.items()}
        self.log=[]

    def step(self,op,actor='alice',task=None,ticket=None,note='checkpoint',**kwargs):
        e=w.transition(self.t,self.log,op,actor,task,ticket,note,**kwargs)
        self.log.append(e)
        return e

    def test_inventory(self):
        self.assertEqual(w.stats(self.t),{'A':{'covered':215,'todo':85},'B':{'covered':656,'todo':118},
                                          'C':{'todo':4950},'D':{}})
        self.assertEqual(len({v['key'] for v in self.t.values()}),6024)
        self.assertEqual(w.first(self.t)['id'],'A/340-40-35-1/cost')
        self.assertEqual(len(prior(self.s)),88)
        self.assertEqual(sum(t['evidence'] is not None and t['evidence'].get('hits')==0
                             for t in self.t.values()),148)
        self.assertEqual(sum(t['evidence']['hits'] for t in self.t.values()
                             if (t['evidence'] or {}).get('method')=='finite-minimal'),580)
        self.assertEqual([t['order'] for t in self.t.values()], list(range(1,6025)))
        self.assertTrue(all(natural(a)<natural(b) for a,b in
                            [t['asc'] for t in self.t.values() if t['stage']=='C']))
        self.assertIsNone(groups(self.t))

    def test_lifecycle_and_checkpoint(self):
        a=self.step('claim')
        k,u=a['id'],a['ticket']
        with self.assertRaises(ValueError):
            self.step('claim')
        self.step('save','alice',k,u,'finished until 7')
        self.step('release','alice',k,u,'resume from 8')
        b=self.step('claim','bob')
        self.assertEqual(b['id'],k)
        self.assertEqual(self.t[k]['checkpoint'],'resume from 8')
        with self.assertRaises(ValueError):
            self.step('release','alice',k,u)
        self.step('block','bob',k,b['ticket'])
        self.assertNotEqual(w.first(self.t)['id'],k)
        self.step('resume','bob',k,b['ticket'])
        self.assertEqual(w.first(self.t)['id'],k)
        c=self.step('claim','bob')
        self.step('recover','carol',k,c['ticket'])
        with self.assertRaises(ValueError):
            self.step('save','bob',k,c['ticket'])

    def test_review_gate_and_tamper(self):
        a=self.step('claim')
        k,u=a['id'],a['ticket']
        proof={'path':k,'key':self.t[k]['key'],**{f:'test only' for f in w.FIELDS}}
        with self.assertRaises(ValueError):
            self.step('submit','alice',k,u,artifact=proof,result='clear')
        proof['remaining']='none'
        self.step('submit','alice',k,u,artifact=proof,result='clear')
        with self.assertRaises(ValueError):
            self.step('accept','alice',k,u)
        self.step('accept','bob',k,u)
        dest={i:x.copy() for i,x in self.catalog.items()}
        raw=''.join(w.encode(e)+'\n' for e in self.log)
        self.assertEqual(w.replay(dest,raw),self.log)
        self.assertEqual(dest[k]['status'],'clear')
        self.assertNotEqual(w.first(dest)['id'],k)
        with self.assertRaises(ValueError):
            w.replay({},raw.replace('alice','mallory'))
        self.step('reopen','bob',k,u)
        self.assertEqual(w.first(self.t)['id'],k)

    def test_group_closure(self):
        paths={}
        for x,y in combinations(['1','2','3','4'],2):
            paths[x+y]=dict(stage='C',key=x+y,asc=[x,y],status='linked' if x+y in ('12','23') else 'independent')
        self.assertEqual([g['asc'] for g in groups(paths)],[['1','2','3']])
        paths['34']['status']='blocked'
        self.assertIsNone(groups(paths))

    def test_scalar_origins(self):
        # Independent direct evaluation of every Boolean mask at each integer in a test window.
        checked=0
        for t in self.t.values():
            if (t['evidence'] or {}).get('method') not in ('interval','interval-derived'):
                continue
            rec=self.s['rules'][t['asc'][0]]
            args=signature(rec['sig'])
            j=next(i for i,(_,typ) in enumerate(args) if typ!='Bool')
            start=0 if args[j][1]=='Nat' else -18
            flags=[i for i,(_,typ) in enumerate(args) if typ=='Bool']
            axes=[i for i,(x,_) in enumerate(args) if x in t['axes']]
            runs={r['fixed']:r for r in rec['runs']}
            def eval_row(row):
                r=runs[''.join(str(row[i]) for i in flags)]
                return ([r['initial']]+[d for n,_,d in r['changes'] if row[j]>=n])[-1]
            for n in range(start,20):
                for b in product('01',repeat=len(flags)):
                    x=list(map(int,b))
                    x.insert(j,n)
                    if j not in axes and x[axes[0]]:
                        continue
                    y=[z if i not in axes else z+1 if i==j else 1-z for i,z in enumerate(x)]
                    want=[]
                    if eval_row(x)!=eval_row(y):
                        inside=[v for v in product(*(sorted({a,b}) for a,b in zip(x,y))) if list(v) not in (x,y)]
                        for base,sign in [(x,1),(y,-1)]:
                            if all(eval_row(z)==eval_row(base) for z in inside):
                                want.append(sign)
                    matches=[r[-1] for r in t['evidence']['patterns'] if r[2]==''.join(b) and
                             (r[0] is None or r[0]<=n) and (r[1] is None or n<r[1])]
                    self.assertEqual(matches,[want] if want else [],t['id'])
            checked+=1
        self.assertEqual(checked,62)

    def test_concurrent_publish(self):
        def git(where,*args):
            subprocess.run(['git',*args],cwd=where,check=True,capture_output=True)
        with tempfile.TemporaryDirectory() as folder:
            root=Path(folder)
            remote=root/'shared.git'
            git(root,'init','--bare',str(remote))
            a,b=root/'a',root/'b'
            git(root,'init','-b',w.BRANCH,str(a))
            (a/w.DIR).mkdir(parents=True)
            (a/w.LOG).write_text('')
            (a/w.BOARD).write_text(w.board(self.t,[]))
            for path in w.CODE:
                (a/path).write_text('local test fixture')
            def identity(repo):
                git(repo,'config','user.name','Test')
                git(repo,'config','user.email','test@example.invalid')
            identity(a)
            git(a,'add','.')
            git(a,'commit','-m','baseline')
            git(a,'remote','add','origin',str(remote))
            git(a,'push','origin',w.BRANCH)
            git(root,'clone','--branch',w.BRANCH,str(remote),str(b))
            identity(b)
            with patch.object(w,'ROOT',a):
                head,raw=w.remote_read('origin',[])
                e=self.step('claim')
                w.publish('origin',head,w.encode(e)+'\n',w.board(self.t,[e]))
                self.assertEqual(w.git('status','--porcelain'),'')
            with patch.object(w,'ROOT',b):
                t={k:v.copy() for k,v in self.catalog.items()}
                other=w.transition(t,[],'claim','bob')
                self.assertEqual(e['id'],other['id'])
                with self.assertRaises(ValueError):
                    w.publish('origin',head,w.encode(other)+'\n',w.board(t,[other]))
                latest,raw=w.remote_read('origin',[])
                fresh={k:v.copy() for k,v in self.catalog.items()}
                events=w.replay(fresh,raw)
                retry=w.transition(fresh,events,'claim','bob')
                self.assertNotEqual(e['id'],retry['id'])
                w.publish('origin',latest,raw+w.encode(retry)+'\n',w.board(fresh,events+[retry]))
                _,log=w.remote_read('origin',[])
                self.assertEqual(log.count('\n'),2)
                self.assertEqual(w.git('status','--porcelain'),'')


if __name__=='__main__':
    unittest.main()
