"""Lean GAAP. Python 3.9+ stdlib, localhost only. No free-form Lean evaluation endpoint."""
import argparse, hashlib, json, os, re, secrets, shutil, subprocess, sys, time, webbrowser
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
import lab_build, lab_proof, findings, sqlite3, catalog

ROOT=Path(__file__).resolve().parent
BUILD=ROOT/'.build'
def read(path): return (ROOT/path).read_text(encoding='utf-8')
def data(name): return json.loads(read('data/'+name+'.json'))
S=data('schema')
def compact(x):return json.dumps(x,ensure_ascii=False,separators=(',',':'))
def compiler():
    exe=os.environ.get('LEAN') or shutil.which('lean')
    if not exe:raise SystemExit('需要 Lean 4.19.0。直接打开 index.html 也能预览并导出案例。')
    return exe
def lean(*args,stdin=None):
    job=subprocess.run([compiler(),'-DwarningAsError=true',*args],input=stdin,capture_output=True,
        env={**os.environ,'LEAN_PATH':str(BUILD)},cwd=ROOT,text=True,timeout=65)
    output=job.stdout+job.stderr
    if job.returncode or 'sorryAx' in output:raise RuntimeError(output[:1600])
    return output.strip()
def prepare(full=False):
    BUILD.mkdir(exist_ok=True)
    version=lean('--version')
    files=['USGAAP','Workbench']+(['Gaap/Semantics','Gaap/Findings','Gaap/Export'] if full else [])
    for f in files:
        path=BUILD/(f+'.olean')
        path.parent.mkdir(parents=True,exist_ok=True)
        lean('-o',str(path),f+'.lean')
    return version

def build():
    terms,bindings,rules=data('terms'),data('bindings'),data('rules')
    core=read('USGAAP.lean').split('-- 每条至少')[0]
    assert 'namespace USGAAP' in core and 'def loss' in core
    portable=core+'end USGAAP\n\n'+read('Workbench.lean').removeprefix('import USGAAP')+'\n'
    defs={}
    for r in rules:
        found=re.search('^def '+r['name']+r'\b.*?(?=\n\n|\Z)',core,re.M|re.S)
        if not found:raise ValueError(r['name'])
        defs[r['name']]=found[0]
    assert all(k in terms for b in bindings for k in b['links'])
    assert len(bindings)==sum(len(r['fields']) for r in lab_build.schema()[0])
    for k,v in S['scenes'].items():
        assert 'def '+k+' ' in portable and v['term'] in terms
        assert all(t in S['fields'] for t in v['keys'])
    bundle=compact(dict(schema=S,terms=terms,bindings=bindings,rules=rules,defs=defs,portable=portable))
    scripts=read('app/logic.js')+'\n'+read('app/ui.js')
    html=read('app/template.html').replace('@@CSS@@',read('app/style.css')).replace('@@BUNDLE@@',bundle.replace('<',r'\u003c')).replace('@@JS@@',scripts)
    lab_build.build()
    model=findings.data(read('lab.html'))['model']
    catalog.build(model,terms,bindings,rules,S,defs)
    html=lab_build.layout(html,model,'index')
    (ROOT/'index.html').write_text(html,encoding='utf-8')
    return html

def validate(payload):
    if type(payload)!=dict or set(payload)!={'scene','values','status','amount','save'}:raise ValueError('请求字段无效')
    scene=payload['scene']
    if type(scene)!=str or scene not in S['scenes']:raise ValueError('未知场景')
    keys=S['scenes'][scene]['keys']
    obj=payload['values']
    if type(obj)!=dict or set(obj)!=set(keys):raise ValueError('字段与场景不符')
    def integer(n,low,high):
        if type(n)!=int or not low<=n<=high:raise ValueError('数值不在范围内')
    for k in keys:
        v=obj[k]
        if v is None:continue
        typ=S['fields'][k][1]
        if typ=='bool':
            if type(v)!=bool:raise ValueError('需要布尔值')
        else:integer(v,-10**12 if k=='flows' else 0,1200 if typ=='months' else 10**12)
    if payload['status'] not in ['consistent','missing','conflict','outside'] or type(payload['save'])!=bool:
        raise ValueError('状态无效')
    if payload['amount'] is not None:integer(payload['amount'],0,3*10**12)

def render(payload):
    validate(payload)
    opt=lambda v:'none' if v is None else '(some '+('('+str(v)+')' if v<0 else str(v).lower())+')'
    scene=payload['scene']
    return '\n'.join(['import Workbench','open Workbench','','def transaction : Report :=','  '+scene]+
        ['    '+opt(payload['values'][k])+'  -- '+k+' · '+S['fields'][k][0] for k in S['scenes'][scene]['keys']]+
        ['','#eval transaction','example : transaction = ⟨.'+payload['status']+', '+opt(payload['amount'])+'⟩ := by decide',''])

def run_case(payload,version):
    code=render(payload)
    tic=time.monotonic()
    log=lean('--stdin',stdin=code)
    key=hashlib.sha256(code.encode()).hexdigest()[:16]
    saved=None
    if payload['save']:
        saved='Cases/generated/Tx_'+key+'.lean'
        folder=ROOT/'Cases/generated'
        if folder.is_symlink():raise ValueError('请使用普通案例目录')
        folder.mkdir(exist_ok=True,parents=True)
        path=ROOT/saved
        if path.exists():
            if path.is_symlink() or read(saved)!=code:raise ValueError('已有同名文件，未覆盖。')
        else:
            with path.open('x',encoding='utf-8') as f:f.write(code)
    return dict(ok=True,code=code,log=log,version=version,ms=round((time.monotonic()-tic)*1000),key=key,saved=saved)

class Local(BaseHTTPRequestHandler):
    def log_message(self,*args):pass
    def reply(self,status,body,mime='application/json'):
        payload=(body if type(body)==str else compact(body)).encode()
        self.send_response(status)
        self.send_header('Cache-Control','no-store')
        self.send_header('Content-Type',mime+'; charset=utf-8')
        self.send_header('X-Content-Type-Options','nosniff')
        self.send_header('X-Frame-Options','DENY')
        self.send_header('Content-Length',str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)
    def do_GET(self):
        if self.headers.get('Host')!=self.server.host:return self.reply(403,{})
        if self.path=='/api/findings':
            if self.headers.get('X-Workbench')!=self.server.key:return self.reply(403,{})
            try:return self.reply(200,dict(model=self.server.table['model'],rows=findings.fetch(self.server.table['model'])))
            except sqlite3.Error:return self.reply(503,dict(error='读取发现库失败'))
        if self.path in ['/','/index.html']:return self.reply(200,read('index.html').replace('content="standalone"','content="'+self.server.key+'"'),'text/html')
        if self.path=='/api/references':
            if self.headers.get('X-Workbench')!=self.server.key:return self.reply(403,{})
            return self.reply(200,self.server.refs)
        if self.path in ('/lab.html','/dictionary.html','/rules.html'):return self.reply(200,read(self.path[1:]).replace('content="standalone"','content="'+self.server.key+'"'),'text/html')
        if self.path=='/docs/review.html':return self.reply(200,read('docs/review.html'),'text/html')
        self.reply(404,{})
    def do_POST(self):
        if (self.path not in ('/api/check','/api/prove','/api/findings','/api/pair') or self.headers.get('Host')!=self.server.host or
            self.headers.get('Origin')!='http://'+self.server.host or
            self.headers.get('Content-Type')!='application/json' or
            self.headers.get('X-Workbench')!=self.server.key):return self.reply(403,{})
        try:
            n=int(self.headers.get('Content-Length','0'))
            if not 0<n<=(12288 if self.path=='/api/findings' else 4096):raise ValueError('请求大小无效')
            payload=json.loads(self.rfile.read(n))
            if self.path=='/api/pair':
                return self.reply(200,lab_proof.pair(payload,self.server.table,lean))
            if self.path=='/api/findings':
                return self.reply(200,findings.save(self.server.table,payload))
            result=(lab_proof.prove(payload,lean,self.server.version) if self.path=='/api/prove'
                    else run_case(payload,self.server.version))
            self.reply(200,result)
        except sqlite3.Error:self.reply(503,dict(error='写入发现库失败'))
        except (ValueError,RecursionError):self.reply(400,dict(error='字段、取值范围或案例目录无效'))
        except (RuntimeError,subprocess.TimeoutExpired,OSError) as e:
            self.reply(422,dict(error='Lean 未验证此断言，未写入项目。',log=str(e)[:950]))

def serve(port,launch,lab=False):
    build()
    version=prepare()
    try:http=HTTPServer(('127.0.0.1',port),Local)
    except OSError:http=HTTPServer(('127.0.0.1',0),Local)
    http.refs=catalog.references()
    http.table=findings.data(read('lab.html'))
    model=http.table['model']
    findings.install(model,findings.snapshot(model))
    http.key=secrets.token_hex(20)
    http.version=version
    http.host='127.0.0.1:'+str(http.server_port)
    url='http://'+http.host+'/'
    print(version+'\n'+url,flush=True)
    if launch or lab:webbrowser.open(url+('lab.html' if lab else ''))
    try:http.serve_forever()
    except KeyboardInterrupt:pass
    finally:http.server_close()

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--port',type=int,default=8796)
    parser.add_argument('--open',action='store_true')
    parser.add_argument('--lab',action='store_true',help='Open the discovery lab on localhost')
    parser.add_argument('--build',action='store_true')
    parser.add_argument('--check',action='store_true')
    opt=parser.parse_args()
    if opt.check:
        print(prepare(True))
        lab_build.check()
        catalog.check(data('terms'),data('bindings'),data('rules'),S)
        for test in ['Gaap/Audit.lean','Gaap/FieldTest.lean','Gaap/Semantic.lean','tests/Properties.lean']:
            print(lean(test))
        for f in sorted((ROOT/'Cases').rglob('*.lean')):
            if f.is_symlink():continue
            print(f.name,lean(str(f)))
        subprocess.run([sys.executable, str(ROOT/'coverage/progress.py'), 'check'], cwd=ROOT, check=True)
        print('All project checks passed.')
    elif opt.build:build()
    else:serve(opt.port,opt.open,opt.lab)
