'use strict';
// Pair rules by semantic keys. The meaning of simultaneous truth comes from
// a separately reviewed hypothesis, never from the sign or name of an output.
const Cross=(()=>{
 function inventory(D){
  const pairs=[],skipped=[];
  for(let i=0;i<D.rules.length;i++)for(let j=i+1;j<D.rules.length;j++){
   const a=D.rules[i],b=D.rules[j];
   const keys=a.fields.filter(f=>b.fields.some(g=>g.key===f.key&&g.type===f.type&&g.scope===f.scope));
   const spec=D.relations.find(([l,r])=>l===a.id&&r===b.id);
   let reason='';
   if(!keys.length)reason='没有已登记的共享事实';
   else if([a,b].some(r=>r.out!=='Bool'||r.fields.some(f=>f.type!=='Bool')))reason='涉及数值，需要另设可比的结论';
   else if(!spec)reason='未登记结论之间的关系';
   if(reason){
    if(spec)throw Error('无法核对 '+a.id+' / '+b.id);
    skipped.push([a.id,b.id,reason]);continue
   }
   pairs.push({i,j,a,b,keys,kind:spec[2],title:spec[3],note:spec[4]})
  }
  if(pairs.length!==D.relations.length)throw Error('存在未覆盖的关系假设');
  return {pairs,skipped}
 }
 function scan(D,p,split=false,broken=null){
  const {a,b,i,j,keys}=p;
  // In the negative control, break one link at a time. Prefer the one which
  // creates the most simultaneous hits. Never use this result as a real finding.
  if(split&&!broken)return keys.map(f=>scan(D,p,true,f)).sort((u,v)=>v.hits.length-u.hits.length)[0];
  const facts=[];
  // For R04 the common scenario is a single performance obligation at a point in time.
  const args=(r,second)=>r.fields.map(f=>{
   if(f.key==='overTime')return -1;
   const separate=split&&second&&broken.key===f.key;
   const k=separate?f.key+'@'+r.id:f.key;
   let idx=facts.findIndex(x=>x.id===k);
   if(idx<0){
    idx=facts.length;
    facts.push({id:k,label:f.label,rule:separate?r.id:split&&broken.key===f.key?a.id:''})
   }
   return idx
  });
  const left=args(a,false),right=args(b,true),data=[];
  for(let k=0;k<2**facts.length;k++){
   const values=facts.map((_,j)=>(k>>j)&1);
   const at=indices=>indices.reduce((acc,n)=>acc*2+(n===-1?0:values[n]),0);
   data.push({values,l:D.tables[i][at(left)],r:D.tables[j][at(right)]})
  }
  const hits=data.filter(x=>x.l&&x.r);
  return {facts,left,right,data,hits,split,broken}
 }
 function proof(p,run){
  const {facts,left,right,hits}=run;
  const vars=facts.map((_,i)=>'x'+i);
  const apply=(fn,ids)=>fn+' '+ids.map(k=>k<0?'false':hits.length?String(!!hits[0].values[k]):vars[k]).join(' ');
  const condition=apply(p.a.name,left)+' = true ∧ '+apply(p.b.name,right)+' = true';
  const name=hits.length?'overlapExample':'noOverlap';
  const proof=hits.length?'theorem overlapExample : '+condition+' := by decide':
   'theorem noOverlap ('+vars.join(' ')+' : Bool) :\n    ¬ ('+condition+') := by\n  '+vars.map(x=>'cases '+x).join(' <;> ')+' <;> decide';
  return ['import Std','',p.a.code,'',p.b.code,'',
   '-- '+p.a.id+' / '+p.b.id+' · '+(run.split?'错误映射对照实验，不能作为准则冲突的证据':'同一笔业务，同一报告日'),
   ...facts.map((f,i)=>'-- '+vars[i]+' '+f.label+' '+f.rule+(hits.length?' = '+!!hits[0].values[i]:'')),proof,'','#print axioms '+name,''].join('\n')
 }
 return {inventory,scan,proof}
})();
if(typeof module!=='undefined')module.exports=Cross;
if(typeof require!=='undefined'&&require.main===module){
 const input=JSON.parse(require('node:fs').readFileSync(0,'utf8'));
 const p=Cross.inventory(input.table).pairs[input.pair];
 process.stdout.write(Cross.proof(p,Cross.scan(input.table,p,input.split)))
}
