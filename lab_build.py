"""Generate the lab without importing any earlier examples, proofs or threshold searches."""
import hashlib, json, os, re, shutil, subprocess
import findings
from pathlib import Path

ROOT=Path(__file__).resolve().parent
TOP=40
def read(path):
    return (ROOT/path).read_text(encoding='utf-8')
def packed(x):
    return json.dumps(x,ensure_ascii=False,separators=(',',':')).replace('<',r'\u003c')

def schema():
    core=read('USGAAP.lean').split('-- 每条至少')[0]
    bindings={z['pos']:z for z in json.loads(read('data/bindings.json'))}
    info={r['name']:r for r in json.loads(read('data/rules.json'))}
    defs=re.findall(r'^(def \w+ .*?)(?=\n\n|\Z)',core,re.M|re.S)
    items=[]
    for block in defs:
        header=block.split(':=')[0].strip()
        name,params,out=re.fullmatch(r'def (\w+) ((?:\([^()]+\) *)+) : (Bool|Int)', header).groups()
        meta=info[name]
        rid=f"R{meta['i']:02d}"
        fields=[]
        size=1
        for names,typ in re.findall(r'\(([\w ]+) : (Bool|Int)\)',params):
            for key in names.split():
                size*=2 if typ=='Bool' else TOP
                b=bindings[rid+'.'+key]
                fields.append(dict(name=key,label=b['zh'],key=b['key'],scope=b['scope'],type=typ))
        if not fields or size>500000:raise ValueError('Unsupported table size for '+name)
        items.append(dict(id=rid,name=name,short=meta['short'],asc=meta['asc'],title=meta['title'],link=meta['link'],
                          limit=meta['limit'],fields=fields,out=out,code=block.strip(),size=size))
    if len(items)!=len(info) or len(set(x['id'] for x in items))!=len(items):
        raise ValueError('Source and rule catalog differ')
    program='import Lean\n'+core+'end USGAAP\n'+read('lab/walk.lean')+'\n'
    program+=''.join(f"#eval Walk.emit {TOP} USGAAP.{x['name']}\n" for x in items)
    return items,program

def evaluate(program):
    exe=os.environ.get('LEAN') or shutil.which('lean')
    if not exe:raise RuntimeError('请设置 LEAN 或安装 Lean 4.19.0 后重建。')
    r=subprocess.run([exe,'-DwarningAsError=true','--stdin'],cwd=ROOT,input=program,
                     capture_output=True,text=True,timeout=90)
    if r.returncode:raise RuntimeError(r.stdout[:1200]+r.stderr[:250])
    return [json.loads(row) for row in r.stdout.splitlines() if row.strip()]

def page(refresh=False):
    items,program=schema()
    model=hashlib.sha256(program.encode()).hexdigest()
    target=ROOT/'lab.html'
    tables=None
    if not refresh and target.exists():
        hit=re.search(r'<script type="application/json" id="dataset">(.*?)</script>',read('lab.html'))
        if hit:
            last=json.loads(hit[1])
            if last['model']==model and last['stamp']==hashlib.sha256(packed(last['tables']).encode()).hexdigest():
                tables=last['tables']
    if tables is None:tables=evaluate(program)
    if len(tables)!=len(items):raise RuntimeError('Missing outputs')
    for a,ys in zip(items,tables):
        if len(ys)!=a['size'] or any(type(y)!=int or abs(y)>2**40 or
                                     (a['out']=='Bool' and y not in [0,1]) for y in ys):
            raise RuntimeError('Invalid outputs for '+a['name'])
    stamp=hashlib.sha256(packed(tables).encode()).hexdigest()
    bundle=dict(model=model,stamp=stamp,top=TOP,rules=items,tables=tables,
                relations=json.loads(read('data/relations.json')))
    html=(read('lab/template.html').replace('@@STYLE@@',read('app/style.css')+'\n'+read('lab/style.css'))
         .replace('@@PAIRS@@',read('lab/pairs.html')).replace('@@CROSS@@',read('lab/cross.js')+'\n'+read('lab/pairs.js'))
        .replace('@@DATA@@',packed(bundle)).replace('@@SCAN@@',read('lab/scan.js')).replace('@@UI@@',read('lab/ui.js')))

    return layout(html,model,'lab')

def layout(html,model,page):
    header=read('app/header.html')
    for key in ('dictionary','rules','index','lab'):
        header=header.replace('@@'+key.upper()+'@@','aria-current="page" class="on"' if key==page else '')
    helpBtn={'lab':'扫描原理','index':'使用说明','rules':'覆盖说明','dictionary':'收录说明'}
    header=header.replace('@@HELP@@','data-act="guide"' if page=='index' else 'id="help"').replace('@@LABEL@@',helpBtn[page])
    # Personal SQLite rows never go into the static HTML.
    catalog=packed(dict(model=model,rows=findings.snapshot(model)))
    shelf=('<script type="application/json" id="baseCatalog">'+catalog+'</script>'
           '<script>'+read('app/library.js')+'</script>')
    return (html.replace('@@HEADER@@',header).replace('@@SHELF@@',shelf)
            .replace('</style>',read('app/library.css')+'</style>',1))

def build():
    (ROOT/'lab.html').write_text(page(),encoding='utf-8')

def check():
    if read('lab.html')!=page(refresh=True):
        raise ValueError('lab.html 和 Lean 新计算的结果或页面源文件不同。请先重建。')
    print('Lab tables agree with a fresh run of the Lean definitions.')

if __name__=='__main__':build()
