"""Inspect paths locally or claim one atomically on the shared research branch."""
import argparse
from collections import Counter
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import uuid

from plan import BASE, BRANCH, DISC, HERE, ROOT, TARGETS, TERMINAL, digest, groups, need, plan, prior, read

DIR=DISC+'tracker/'
LOG=DIR+'events.jsonl'
BOARD=DIR+'PROGRESS.md'
CODE=[DIR+'plan.py',DIR+'work.py']
ACTIONS=('claim','save','release','block','resume','recover','submit','accept','return','reopen')
FIELDS=['scope','method','observed','reproduce','remaining','references']
TITLES={'A':'单变量','B':'联合变量','C':'条款关系审查','D':'关联组审计'}


def encode(value):
    return json.dumps(value,ensure_ascii=False,sort_keys=True,separators=(',',':'))


def git(*args,data=None,env=None):
    p=subprocess.run(['git',*args],input=data,stdout=subprocess.PIPE,stderr=subprocess.PIPE,
                     cwd=ROOT,env=env,timeout=90,text=True)
    need(p.returncode==0,p.stderr.strip() or 'Git failed: '+args[0])
    return p.stdout


def first(tasks):
    return next((t for t in tasks.values() if t['status']=='todo'),None)


def check_proof(t,artifact,outcome):
    need(isinstance(artifact,dict) and artifact.get('path')==t['id'] and artifact.get('key')==t['key'],
         'Mismatched evidence or scope')
    need(set(artifact)==set(FIELDS+['path','key']),'Unexpected evidence fields')
    for f in FIELDS:
        v=artifact[f]
        need(isinstance(v,str) and v.strip() and v.strip().lower() not in ('todo','tbd','待填'),
             'Missing evidence field: '+f)
    need(artifact['remaining']=='none','Save or block incomplete work. Use none only when complete.')
    allowed=('linked','independent') if t['stage']=='C' else ('clear','finding')
    need(outcome in allowed,'Expected '+' / '.join(allowed))
    need(len(encode(artifact).encode())<=65536,'Use a public reference for long files')


def apply(tasks,e):
    action,actor=e['op'],e['actor']
    need(re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9-]{0,38}',actor),'Use a public GitHub login')
    need(len(e.get('note',''))<4096,'Keep public checkpoint notes under 4096 characters')
    need(action in ACTIONS and e['id'] in tasks,'Unknown task or action')
    t=tasks[e['id']]
    need(t['key']==e['key'],'Different scope')
    status=t['status']
    ticket=e['ticket']
    if action=='claim':
        need(status=='todo' and first(tasks)==t,'Not next or already covered')
        need(not any(v['status']=='claimed' and v.get('owner')==actor for v in tasks.values()),
             'Already assigned. Run mine --actor YOUR_LOGIN --live to resume.')
        need(re.fullmatch('[a-f0-9]{32}',ticket),'Invalid ticket')
        t.update(status='claimed',owner=actor,ticket=ticket)
        for k in ('proof','result','reviewer'):
            t.pop(k,None)
    else:
        need(e.get('note','').strip(),'A public checkpoint or reason is required')
        need(ticket and ticket==t.get('ticket'),'Stale or missing ticket')
        if action in ('save','release','block','submit'):
            need(status=='claimed' and actor==t['owner'],'Not the current owner')
        if action=='save':
            t['checkpoint']=e['note']
        elif action in ('release','block'):
            t.update(status='todo' if action=='release' else 'blocked',checkpoint=e['note'],owner='')
        elif action=='recover':
            need(status=='claimed' and actor!=t['owner'],'Only recover a stopped, abandoned claim')
            t.update(status='todo',owner='',checkpoint=e['note'])
        elif action=='resume':
            need(status=='blocked','Only blocked tasks can be resumed')
            t.update(status='todo',checkpoint=e['note'])
        elif action=='submit':
            check_proof(t,e['artifact'],e['result'])
            t.update(status='review',result=e['result'],proof=e['artifact'])
        elif action in ('accept','return'):
            need(status=='review' and actor!=t['owner'],'Requires a submitted result and another reviewer')
            t.update(status=t['result'] if action=='accept' else 'todo',reviewer=actor)
            if action=='return':
                t.update(owner='',checkpoint=e['note'])
        elif action=='reopen':
            need(status in ('clear','finding','linked','independent'),'Only reviewed work can be reopened')
            if t['stage']=='C':
                need(not any(i['stage']=='D' for i in tasks.values()),
                     'Freeze this run and start a new scope for changed group dependencies')
            t.update(status='todo',owner='',checkpoint=e['note'])
    t['last']=e['when']
    t['lastNote']=e.get('note','')
    t.setdefault('events',[]).append(e['seq'])
    if t['stage']=='C' and action=='accept':
        for item in groups(tasks) or []:
            tasks[item['id']]=item
    return t


def replay(tasks,raw):
    events=[]
    used=set()
    need(not raw or raw.endswith('\n'),'Truncated event file')
    for line in raw.split('\n')[:-1]:
        e=json.loads(line)
        need(e['seq']==len(events)+1 and e['previous']==(events[-1]['hash'] if events else BASE),
             'Broken event chain')
        need(digest({k:v for k,v in e.items() if k!='hash'})==e['hash'],'Corrupt event')
        if e['op']=='claim':
            need(e['ticket'] not in used,'Reused ticket')
            used.add(e['ticket'])
        apply(tasks,e)
        events.append(e)
    return events


def transition(tasks,events,op,actor,target=None,ticket=None,note='',artifact=None,result=None):
    if op=='claim':
        nxt=first(tasks)
        need(nxt,'No dispatchable work. Inspect reviews and blockers.')
        target,ticket=nxt['id'],uuid.uuid4().hex
    need(target in tasks,'Unknown path')
    event=dict(seq=len(events)+1,op=op,id=target,actor=actor,ticket=ticket,key=tasks[target]['key'],
               previous=events[-1]['hash'] if events else BASE,note=note,
               when=datetime.now(timezone.utc).isoformat(timespec='seconds'))
    if op=='submit':
        event.update(artifact=artifact,result=result)
    event['hash']=digest(event)
    apply(tasks,event)
    return event


def stats(tasks):
    return {stage:dict(Counter(t['status'] for t in tasks.values() if t['stage']==stage))
            for stage in TITLES}


def board(tasks,events):
    nxt=first(tasks)
    summary=stats(tasks)
    waiting=any(t['stage']=='C' and t['status'] not in TERMINAL for t in tasks.values())
    complete=not waiting and all(t['status'] in TERMINAL for t in tasks.values())
    out=['# 异常搜索进度','', '[使用说明](README.md) · [事件原件](events.jsonl) · [历史证据](history.csv) · [按条款浏览](paragraphs.csv)','',
         '下一条可认领路径　**'+(nxt['id'] if nxt else '暂无')+'**','',
         '当前批次　'+('已闭合' if complete else '尚未闭合')+'　｜　协作事件 '+str(len(events))+' 条','',
         '已覆盖来自旧证据或确定性推导。新结果单列。关系审查只判断关联性。','',
         '| 顺序 | 阶段 | 总计 | 已覆盖 | 新审核通过 | 认领中 | 待审 | 阻塞 | 待领 |',
         '|---|---|---:|---:|---:|---:|---:|---:|---:|']
    for stage,name in TITLES.items():
        if stage=='D' and waiting:
            out.append('| D | 关联组审计 | 待生成 | — | — | — | 等待全部 C | — |')
            continue
        c=Counter(summary[stage])
        row=[sum(c.values()),c['covered'],sum(c[k] for k in TERMINAL if k!='covered'),
             c['claimed'],c['review'],c['blocked'],c['todo']]
        out.append('| '+stage+' | '+name+' | '+' | '.join(map(str,row))+' |')
    out+=['','## 接下来的十条','','| 顺序 | 路径 |','|---|---|']
    for t in [v for v in tasks.values() if v['status']=='todo'][:10]:
        out.append(f"| {t['order']} | {t['id']} |")
    out+=['','## 认领、复核和阻塞','','| 路径 | 状态 | 负责人 | 事件 |','|---|---|---|---|']
    for t in tasks.values():
        if t['status'] in ('claimed','review','blocked'):
            out.append(f"| {t['id']} | {t['status']} | {t['owner'] or '—'} | {t['events'][-1]} |")
    out+=['','## 最近完成的路径','','| 路径 | 结果 | 审核人 | 事件 |','|---|---|---|---|']
    for t in sorted([v for v in tasks.values() if v['status'] in TERMINAL and v['status']!='covered'],
                    key=lambda v:v['events'][-1],reverse=True)[:15]:
        out.append(f"| {t['id']} | {t['status']} | {t['reviewer']} | {t['events'][-1]} |")
    out+=['','按路径查询详情和历史请使用 work.py show，加 --live 读取远端。','']
    return '\n'.join(out)


def view(task,s,events):
    details=[{'asc':x,'title':s['rules'][x]['title'],'sig':s['rules'][x]['sig']} for x in task['asc']]
    return {**task,'models':details,'objective':TARGETS[task['stage']],
            'log':[e for e in events if e['id']==task['id']]}

def remote_read(remote,files):
    # A private temporary ref prevents two fetches from sharing an expected head.
    need(re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9_.-]*',remote),'Invalid remote')
    ref='refs/gaap-queue/'+uuid.uuid4().hex
    git('fetch','--no-tags','--quiet',remote,'refs/heads/'+BRANCH+':'+ref)
    head=git('rev-parse',ref).strip()
    git('update-ref','-d',ref,head)
    need(not git('diff','--name-only',head,'--',*files,*CODE).strip(),
         'Local sources or queue program differ from shared branch. Use a fresh checkout.')
    return head,git('show',head+':'+LOG)


def publish(remote,head,log,progress):
    # Only these two files change. Keep the checkout, current branch and staging area untouched.
    with tempfile.TemporaryDirectory() as tmp:
        env=dict(os.environ,GIT_INDEX_FILE=str(Path(tmp)/'index'))
        git('read-tree',head,env=env)
        for name,body in [(LOG,log),(BOARD,progress)]:
            blob=git('hash-object','-w','--stdin',data=body).strip()
            git('update-index','--add','--cacheinfo','100644,'+blob+','+name,env=env)
        tree=git('write-tree',env=env).strip()
        commit=git('commit-tree',tree,'-p',head,'-m','Record discovery queue event and refresh progress').strip()
        git('push','--porcelain',remote,commit+':refs/heads/'+BRANCH)
        return commit


def cli():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('op',choices=('next','show','summary','verify','mine','history','template','export','prior')+ACTIONS)
    p.add_argument('path',nargs='?')
    p.add_argument('--actor')
    p.add_argument('--ticket')
    p.add_argument('--note',default='')
    p.add_argument('--result')
    p.add_argument('--artifact',type=Path)
    p.add_argument('--limit',type=int,default=1)
    p.add_argument('--live',action='store_true')
    p.add_argument('--publish',action='store_true')
    p.add_argument('--remote',default='origin')
    args=p.parse_args()
    writing=args.op in ACTIONS
    need(writing==args.publish,'State changes need --publish. Read commands never publish.')
    need(args.limit>0,'Use a positive limit')
    if writing or args.op=='mine':
        need(args.actor,'Set --actor to your public GitHub login')
    if args.op=='claim':
        need(not args.path,'claim always assigns the first available path')
    tasks,s,files=plan()
    if args.live or writing:
        need(re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9_.-]*',args.remote),'Invalid remote')
        for push in ([False,True] if writing else [False]):
            urls=git('remote','get-url','--all',*(['--push'] if push else []),args.remote).splitlines()
            need(len(urls)==1 and re.fullmatch(r'(?:https://github.com/|git@github.com:|ssh://git@github.com/)Pzlipzli/lean-gaap(?:[.]git)?/?',urls[0],re.I),
                 'Select the Pzlipzli/lean-gaap remote with --remote. A fork cannot coordinate workers.')
        head,raw=remote_read(args.remote,files)
    else:
        head,raw='offline',(ROOT/LOG).read_text(encoding='utf8')
    events=replay(tasks,raw)
    if writing or args.op=='verify':
        actual=(ROOT/BOARD).read_text(encoding='utf8') if head=='offline' else git('show',head+':'+BOARD)
        need(board(tasks,events)==actual,'Stale progress board')
    if writing:
        artifact=json.loads(args.artifact.read_text(encoding='utf8')) if args.artifact else None
        e=transition(tasks,events,args.op,args.actor,args.path,args.ticket,args.note,artifact,args.result)
        events.append(e)
        commit=publish(args.remote,head,raw+encode(e)+'\n',board(tasks,events))
        output=dict(confirmed=commit,task=view(tasks[e['id']],s,events))
    elif args.op=='verify':
        prior(s)
        output=dict(verified=head,events=len(events),counts=stats(tasks))
    elif args.op=='next':
        result=[t for t in tasks.values() if t['status']=='todo'][:args.limit]
        output=dict(source=head,reserved=False,next=[view(x,s,events) for x in result])
    elif args.op in ('summary','mine'):
        output=dict(source=head,counts=stats(tasks),active=[t for t in tasks.values()
                     if t['status'] in ('claimed','blocked','review') and
                     (args.op!='mine' or t['owner']==args.actor)])
    elif args.op=='history':
        output=[e for e in events if not args.path or e['id']==args.path]
    elif args.op=='prior':
        output={'website':read('lab/catalog.json')['rows'],'pairs':s['cross']['pairs'],'requests':prior(s)}
    elif args.op=='template':
        t=tasks[args.path]
        output={'path':t['id'],'key':t['key'],**{f:'' for f in FIELDS}}
    elif args.op=='export':
        output=[t for t in tasks.values() if not args.path or args.path in t['asc']]
    else:
        if args.path in tasks:
            output=view(tasks[args.path],s,events)
        else:
            need(args.path in s['rules'],'Enter a path or ASC ID')
            output=[view(t,s,events) for t in tasks.values() if args.path in t['asc'] and t['stage'] in 'AB']
    print(json.dumps(output,ensure_ascii=False,indent=2))


if __name__=='__main__':
    try:
        cli()
    except (ValueError,KeyError,TypeError,OSError,subprocess.SubprocessError) as exc:
        sys.exit(f'Unconfirmed. Check mine --live before retrying. {exc}')
