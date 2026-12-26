"""Rebuild the baseline tables or export an offline, searchable report."""
import argparse
from collections import Counter
import csv
from io import StringIO
from pathlib import Path
from plan import HERE, ROOT, DISC, plan, prior, read, need, natural, signature
from work import LOG, encode, replay, remote_read


def csv_text(header,rows):
    s=StringIO()
    w=csv.writer(s,lineterminator='\n')
    w.writerow(header)
    w.writerows(rows)
    return s.getvalue()


def tables(tasks,s):
    paths,pairs,paragraphs,old=[],[],[],[]
    for t in tasks.values():
        ev=t['evidence'] or {}
        if t['stage']=='C':
            pairs.append([t['order'],t['id'],' / '.join('-'.join(v) for v in t['info']['prior'])])
        else:
            paths.append([t['order'],t['id'],t['versions'][0],t['status'],ev.get('method',''),
                          ev.get('hits',''),'; '.join(ev.get('refs',[]))])
    for asc in sorted(s['rules'],key=natural):
        r=s['rules'][asc]
        selected=[t for t in tasks.values() if t['asc']==[asc]]
        counts=Counter(t['stage']+t['status'] for t in selected)
        paragraphs.append([asc,r['title'],len(signature(r['sig'])),counts['Acovered'],counts['Atodo'],
                           counts['Bcovered'],counts['Btodo'],next((t['id'] for t in selected if t['status']=='todo'),'')])
    for x in read('lab/catalog.json')['rows']:
        old.append(['网页扫描',x['id'],x['ref'],x['status'],str(x['pairs'])+' 组比较',x['changes']])
    for a,b,tag in s['cross']['pairs']:
        old.append(['交互模型配对',a+'+'+b,'',tag,'见 snapshot.json / cross / pairs',''])
    for p in prior(s):
        old.append(['输出组合',p['group'],p['request'],'可达' if p['examples'] else '不可达',
                    '极小排除' if p['minimal'] else '已枚举',len(p['examples'])])
    return {'paragraphs.csv':csv_text(['ASC','标题','输入数','单项已覆盖','单项待做','联合已覆盖','联合待做','基线第一条待做'],paragraphs),
            'paths.csv':csv_text(['初始顺序','路径','模型修订','基线状态','依据类型','翻转边或条件区间数','证据位置'],paths),
            'pairs.csv':csv_text(['初始顺序','段落关系审查路径','有关联的历史交互模型记录（仅供参考）'],pairs),
            'history.csv':csv_text(['来源','对象','段落或输出要求','历史结论','范围','变化或见证数量'],old)}


def report(tasks,s,raw,source):
    events=replay(tasks,raw)
    rows=[]
    for t in tasks.values():
        ev=t['evidence'] or {}
        rows.append([t['id'],t['status'],ev.get('method',''),ev.get('hits'),ev.get('refs',[]),
                     t.get('owner',''),t.get('checkpoint',''),t.get('events',[])])
    info={k:[r['title'],r['sig']] for k,r in s['rules'].items()}
    hints={t['id']:t['info']['prior'] for t in tasks.values() if t['info'].get('prior')}
    data=encode(dict(rows=rows,info=info,hints=hints,events=events,source=source)).replace('<',r'\u003c')
    return (HERE/'board.template.html').read_text(encoding='utf8').replace('__DATA__',data)


if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--html',type=Path)
    p.add_argument('--live',action='store_true')
    p.add_argument('--write-baseline',action='store_true')
    args=p.parse_args()
    tasks,s,files=plan()
    for path,expected in tables(tasks,s).items():
        if args.write_baseline:
            (HERE/path).write_text(expected,encoding='utf8')
        need((HERE/path).read_text(encoding='utf8')==expected,'Changed baseline: '+path)
    if args.html:
        source,raw=remote_read('origin',files) if args.live else ('本地检出',(ROOT/LOG).read_text(encoding='utf8'))
        args.html.parent.mkdir(parents=True,exist_ok=True)
        args.html.write_text(report(tasks,s,raw,source),encoding='utf8')
    print('Baseline tables verified.')
