"""Render Lean from a closed set of typed tokens. No user-supplied source."""
import lab_build

def require(ok):
    if not ok:raise ValueError('invalid lab data')

def specimen(request):
    require(type(request)==dict and set(request)=={'rule','axis','terms'})
    r,a,terms=request['rule'],request['axis'],request['terms']
    specs,_=lab_build.schema()
    require(type(r)==int and 0<=r<len(specs))
    rule=specs[r]
    fs=rule['fields']
    require(type(a)==int and 0<=a<len(fs))
    require(type(terms)==list and len(terms)<=16)
    fields=list(range(len(fs)))
    typ=[f['type'] for f in fs]
    prior=['x'+str(i) for i in fields]
    if typ[a]=='Bool':prior[a]='false'
    after=prior.copy()
    after[a]='true' if typ[a]=='Bool' else f'(x{a}+1)'
    bind=[i for i in fields if prior[i]!='false']
    params=[f'(x{i} : {typ[i]})' for i in bind]
    params += [f'(_h{i} : 1 ≤ x{i})' for i in bind if typ[i]=='Int']
    def rank(i):
        return prior[i] if typ[i]=='Int' else f'({prior[i]}.toNat)'
    predicates=[]
    for term in terms:
        require(type(term)==list and len(term)==3)
        op,i,j=term
        require(type(i)==type(j)==int and i in fields and type(op)==str)
        if op=='fixed':
            require(0<=j<(2 if typ[i]=='Bool' else lab_build.TOP))
            val=('false','true')[j] if typ[i]=='Bool' else str(j+1)
            predicates.append(f'({prior[i]} = {val})')
        else:
            require(j in fields and i!=j and typ[i]==typ[j] and op in ('less','next','same'))
            sign={'less':' < ','same':' = ','next':' + 1 = '}[op]
            predicates.append(f'({rank(i)}{sign}{rank(j)})')
    name=rule['name']
    beforeCall=name+' '+' '.join(prior)
    afterCall=name+' '+' '.join(after)
    rhs=' ∧ '.join(predicates) or 'True'
    text=['import Std','',rule['code'],'']
    note='-- '+'，'.join(f"x{i} 为 {fs[i]['name']}" for i in bind)
    text += [note,'theorem discovered '+' '.join(params)+' :',
             f'    ({beforeCall} ≠ {afterCall}) ↔ ({rhs}) := by']
    text += [f'  all_goals cases x{i}' for i in bind if typ[i]=='Bool']
    text += [f'  all_goals simp [{name}]',"  all_goals repeat' split",
             '  all_goals omega','','#print axioms discovered','']
    return '\n'.join(text)

def prove(request,lean,version):
    src=specimen(request)
    try:out=lean('--stdin',stdin=src)
    except RuntimeError:
        return dict(code=src,verified=False,version=version)
    return dict(code=src,verified=True,log=out,version=version)

def pair(request,table,lean):
    """The client selects a pair and an experiment. Code is built from the server's table only."""
    import json, subprocess
    require(type(request)==dict and set(request)=={'pair','split'})
    require(type(request['pair'])==int and 0<=request['pair']<len(table['relations']))
    require(type(request['split'])==bool)
    result=subprocess.run(['node','lab/cross.js'],cwd=lab_build.ROOT,text=True,
                          input=json.dumps(dict(table=table,**request)),capture_output=True,timeout=8)
    if result.returncode:raise RuntimeError('无法生成跨规则证明')
    return dict(code=result.stdout,log=lean('--stdin',stdin=result.stdout))
