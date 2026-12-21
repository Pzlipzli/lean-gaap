"""Local discovery archive. Only model rows belong in the portable snapshot."""
from contextlib import contextmanager
from datetime import datetime, timezone
import json, os, re, sqlite3, uuid
from pathlib import Path

ROOT=Path(__file__).resolve().parent
DB=ROOT/'.local'/'findings.sqlite3'
SNAPSHOT=ROOT/'lab'/'catalog.json'
TITLES=['合同合并','可明确区分','时段履约','时点履约','开票后代管','合同负债','合同取得成本','佣金简化选择','累计摊销分子','长期资产减值']
LABELS={'flows':'未折现现金流','book':'账面金额','fair':'公允价值','c':'资本化成本','m':'经过月数','n':'原摊销月数','elected':'选用简化政策'}
FEATURED={
 'R10_flows':('现金流跨过账面金额，减值如何变化？','公允价值低于账面金额时，预计未折现现金流从略低于账面金额变为恰好相等，模型中的减值损失降至零。'),
 'R08_n':('佣金费用化的 12 个月门槛','同一简化政策下，原摊销期从 12 个月延至 13 个月，立即费用化的判断发生翻转。原摊销期要依据履约事实判断。'),
 'R05_canRedirect':('能否改供给其他客户？','其他代管条件成立且卖方不能自用时，保留改供权会使代管附加条件不再成立。'),
 'R06_due':('未收款时，付款到期有何影响？','商品尚未转移、客户未付款、企业有无条件收款权时，付款是否到期会影响合同负债判断。')
}
def dump(obj):
    return json.dumps(obj,ensure_ascii=False,separators=(',',':'))
def data(html):
    raw=re.search(r'<script type="application/json" id="dataset">(.*?)</script>',html)
    return json.loads(raw[1])

def local_path():
    return Path(os.environ.get('LEAN_GAAP_DB',str(DB)))

def snapshot(model):
    if SNAPSHOT.exists():
        saved=json.loads(SNAPSHOT.read_text(encoding='utf-8'))
        if saved['model']==model:return saved['rows']
    return []

def require(ok):
    if not ok:raise ValueError('invalid finding')

def describe(d,q):
    require(type(q)==list and len(q)==5)
    cap,i,axis,x,mode=q
    require(type(cap)==int and cap in (8,16,24,32,d['top']) and type(i)==int and 0<=i<len(d['rules']))
    r=d['rules'][i]
    fs=r['fields']
    require(type(axis)==int and 0<=axis<len(fs) and type(x)==list and len(x)==len(fs))
    require(mode in ('change','bend') and (mode=='change' or fs[axis]['type']=='Int'))
    index=0
    step=1
    facts=[]
    def fmt(f,v):
        return ('否','是')[v] if f['type']=='Bool' else str(v+1)
    for k,(f,v) in enumerate(zip(fs,x)):
        n=2 if f['type']=='Bool' else d['top']
        require(type(v)==int and 0<=v<min(n,cap)-int(k==axis))
        index=index*n+v
        if k>axis:step*=n
        title=LABELS.get(f['name'],f['zh'] if 'zh' in f else f['label'])
        start=v-1 if k==axis and mode=='bend' and v>0 else v
        last=v+1 if k==axis else v
        facts.append(title+' '+' → '.join(fmt(f,j) for j in range(start,last+1)))
    first=index-step if mode=='bend' and x[axis]>0 else index
    outputs=[d['tables'][i][k] for k in range(first,index+step+1,step)]
    output=' → '.join(('不成立','成立')[v] if r['out']=='Bool' else str(v) for v in outputs)
    return dict(q=q,subject=TITLES[i],ref=r['asc'],rule=r['id'],axis=facts[axis],facts=facts,
                output=output,label=LABELS.get(fs[axis]['name'],fs[axis]['label']))

def conditions(fields,terms):
    """Readable form of the detector's predicates, evaluated before changing the input."""
    names=[LABELS.get(f['name'],f['label']) for f in fields]
    clauses=[]
    for op,i,j in terms:
        boolean=fields[i]['type']=='Bool'
        if op=='fixed':
            rhs=('否','是')[j] if boolean else str(j+1)
            clauses.append(names[i]+' = '+rhs)
        elif boolean and op in ('next','less'):
            clauses.extend([names[i]+' = 否',names[j]+' = 是'])
        else:
            clauses.append(names[i]+{'same':' = ','less':' < ','next':' + 1 = '}[op]+names[j])
    return list(dict.fromkeys(clauses))

def report(d,rows,version):
    result=[]
    for row in rows:
        i,a,f=row['rule'],row['axis'],row['fit']
        key=row['label']
        point=f['counter'] or f['witness'] or [0]*len(d['rules'][i]['fields'])
        if key=='R10_flows' and d['top']>=30:point=[29,28,19]
        detail=describe(d,[d['top'],i,a,point,'change'])
        title,note=FEATURED.get(key,(detail['subject']+' · '+detail['label'],''))
        result.append(dict(**detail,id=key,title=title,note=note,status=row['status'],
                           pairs=row['pairs'],changes=row['changes'],exceptions=f['exceptions'],
                           conditions=conditions(d['rules'][i]['fields'],f['terms']),
                           proof=row.get('proof',''),lean=version.split(',')[0].replace(' (version ', ' '),kind='scan'))
    priority=list(FEATURED)
    return sorted(result,key=lambda r:priority.index(r['id']) if r['id'] in FEATURED else len(priority))

@contextmanager
def connect():
    path=local_path()
    path.parent.mkdir(parents=True,exist_ok=True)
    con=sqlite3.connect(path,timeout=5)
    try:
        with con:
            con.execute("""CREATE TABLE IF NOT EXISTS findings (
              model TEXT NOT NULL, id TEXT NOT NULL, kind TEXT NOT NULL,
              status TEXT NOT NULL, position INTEGER NOT NULL, updated TEXT NOT NULL,
              payload TEXT NOT NULL, PRIMARY KEY(model,id))""")
            yield con
    finally:con.close()

def put(con,model,row,position=0):
    now=datetime.now(timezone.utc).isoformat()
    con.execute("""INSERT INTO findings VALUES(?,?,?,?,?,?,?)
     ON CONFLICT(model,id) DO UPDATE SET status=excluded.status,position=excluded.position,
      updated=excluded.updated,payload=excluded.payload""",
      (model,row['id'],row['kind'],row['status'],position,now,dump(row)))

def install(model,rows,replace=False):
    with connect() as c:
        if not replace and c.execute("SELECT 1 FROM findings WHERE model=? AND kind='scan'",(model,)).fetchone():
            return
        for j,row in enumerate(rows):
            require(row['kind']=='scan')
            put(c,model,row,j)

def fetch(model):
    with connect() as c:
        raw=c.execute("""SELECT payload,updated FROM findings WHERE model=?
         ORDER BY kind='note' DESC,position,updated DESC""",(model,)).fetchall()
    return [dict(json.loads(rawrow),updated=t) for rawrow,t in raw]

def save(d,request):
    require(type(request)==dict and set(request)=={'model','q','title','note','id'})
    model=d['model']
    require(request['model']==model)
    title,note,key=request['title'],request['note'],request['id']
    require(type(title)==type(note)==type(key)==str and 0<len(title.strip())<=70 and len(note)<=600)
    (title+note+key).encode('utf-8')
    detail=describe(d,request['q'])
    with connect() as c:
        if key:
            old=c.execute("SELECT payload FROM findings WHERE model=? AND id=? AND kind='note'",(model,key)).fetchone()
            require(old and json.loads(old[0])['q']==detail['q'])
        row=dict(**detail,id=key or uuid.uuid4().hex,kind='note',status='手动记录',title=title.strip(),note=note.strip())
        put(c,model,row)
    return row
