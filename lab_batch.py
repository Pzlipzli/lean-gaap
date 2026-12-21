"""Repeat all inference and proof attempts. Run with python3 lab_batch.py."""
import json,subprocess
from pathlib import Path
import run,lab_build,lab_proof,findings,sys

ROOT=Path(__file__).parent.resolve()
def discover():
    # Rebuild the artifact from Lean and compare it to the page before using it.
    lab_build.check()
    js="""
const fs=require('node:fs'),{survey}=require('./lab/scan.js');
const d=JSON.parse(fs.readFileSync('lab.html','utf8').split('id="dataset">')[1].split('</script>')[0]);
const shape=d.rules.map(r=>r.fields.map(f=>f.type==='Bool'?2:d.top));
const list=survey(d.tables,shape,d.top).flatMap((item,rule)=>item.axes.map(a=>({
 rule,axis:a.axis,pairs:a.pairs,changes:a.changes,turns:a.turns,fit:a.fit
})));
console.log(JSON.stringify(list))
"""
    return json.loads(subprocess.check_output(['node','-e',js],cwd=ROOT,text=True))

if __name__=='__main__':
    report=ROOT/'.build'/'discovery'
    report.mkdir(exist_ok=True,parents=True)
    rules,_=lab_build.schema()
    rows=discover()
    version=run.lean('--version')
    counts={}
    for item in rows:
        i,a,f=item['rule'],item['axis'],item['fit']
        rule=rules[i]
        tag=rule['id']+'_'+rule['fields'][a]['name']
        status='无变化' if not f['positives'] else '归纳有反例'
        if f['positives'] and not f['exceptions']:
            result=lab_proof.prove(dict(rule=i,axis=a,terms=f['terms']),run.lean,version)
            status='已证明' if result['verified'] else '未证明'
            if result['verified']:item['proof']=result['code']
            (report/(tag+'.lean')).write_text(result['code'],encoding='utf-8')
        item.update(label=tag,status=status)
        counts[status]=counts.get(status,0)+1
        print(tag,item['changes'],status,flush=True)
    (report/'result.json').write_text(json.dumps(dict(lean=version,rows=rows),ensure_ascii=False,indent=2),encoding='utf-8')
    model=findings.data(lab_build.read('lab.html'))
    catalog=findings.report(model,rows,version)
    findings.install(model['model'],catalog,replace=True)
    if '--snapshot' in sys.argv:
        findings.SNAPSHOT.write_text(findings.dump(dict(model=model['model'],rows=catalog))+'\n',encoding='utf-8')
    print(counts,sum(i['pairs'] for i in rows),'comparisons')
