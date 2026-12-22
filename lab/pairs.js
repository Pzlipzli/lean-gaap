(()=>{
 const $=id=>document.getElementById(id),D=JSON.parse($('dataset').textContent);
 const {pairs,skipped}=Cross.inventory(D);
 let active=0,split=false,run,index=0,all=[],revision=0;
 const key=document.querySelector('meta[name=engine]').content;
 const local=key!=='standalone'&&location.hostname==='127.0.0.1';
 const word=x=>x?'是':'否';
 function totals(){
  all=pairs.map(p=>Cross.scan(D,p));
  const risks=pairs.filter((p,i)=>p.kind==='exclusive'&&all[i].hits.length).length;
  $('pairStats').textContent=`${pairs.length+skipped.length} 对规则中 · 已检验 ${pairs.length} 对 · ${risks} 对有冲突候选`;
  $('skipInfo').textContent=`另有 ${skipped.length} 对未检验。${skipped.filter(row=>row[2].includes('数值')).length} 对需处理数值，其余缺少已登记的共同事实或结论关系。`;
  $('pairList').innerHTML=pairs.map((p,i)=>`<button class="rule" aria-pressed="${active===i}" data-pair="${i}"><span><small>${p.a.id} / ${p.b.id}　·　${p.kind==='exclusive'?'互斥检验':'并存检验'}</small><b>${p.title}</b></span><span>›</span></button>`).join('');
  [...$('pairList').children].forEach((b,i)=>b.onclick=()=>{active=i;split=false;show()});
  split=false;show()
 }
 function show(){
  revision++;
  const p=pairs[active];
  const experiment=Cross.scan(D,p,true);
  run=split?experiment:all[active];
  [...$('pairList').children].forEach((b,i)=>b.setAttribute('aria-pressed',String(active===i)));
  $('pairKind').textContent=split?'错误映射对照实验':p.kind==='exclusive'?'假设两项结论互斥':'检查两项能否合理并存';
  $('pairTitle').textContent=p.title;
  $('pairScope').textContent=p.note;
  $('pairShared').textContent='同一主体、同一合同与截止日。共享字段为 '+p.keys.map(f=>f.label).join('、')+'。'+(p.a.id==='R04'?'已限定为单项时点履约。':'');
  $('pairRules').innerHTML=[p.a,p.b].map(r=>`<a href="rules.html#${r.id}">${r.id}　${r.asc} ↗</a>`).join('');
  $('splitFact').checked=split;
  $('splitLabel').textContent='模拟把「'+experiment.broken.label+'」错写成两个变量';
  const n=run.hits.length;
  $('pairResult').textContent=split?'故意拆开共享事实，仅用于检验映射错误。':p.kind==='exclusive'?(n?'发现冲突候选，请复核共同前提和规则翻译。':'在这些共享前提下，两条规则不会同时成立。'):(n?'有可以同时成立的组合，符合并存假设。':'未找到满足并存假设的组合，需要复核。');
  $('pairNumbers').textContent=`${run.data.length} 组输入　·　${n} 组同时成立`;
  $('pairCase').innerHTML=run.data.map((row,i)=>`<option value="${i}">组合 ${i+1}　·　${word(row.l)} / ${word(row.r)}</option>`).join('');
  index=n?run.data.indexOf(run.hits[0]):Math.max(0,run.data.findIndex(row=>row.l));
  $('pairCase').value=index;example();
  $('pairCode').textContent=Cross.proof(p,run);$('pairStatus').textContent='';
  $('pairProof').open=false;$('verifyPair').hidden=!local;$('verifyPair').disabled=false
 }
 function example(){
  const p=pairs[active],row=run.data[index];
  $('pairFacts').innerHTML=run.facts.map((f,k)=>`<label>${f.rule?f.rule+' · ':''}${f.label}<select aria-label="${f.rule} ${f.label}"><option value="0">否</option><option value="1">是</option></select></label>`).join('');
  [...$('pairFacts').querySelectorAll('select')].forEach((s,k)=>{
   s.value=row.values[k];s.onchange=()=>{index^=1<<k;$('pairCase').value=index;example();$('pairFacts').querySelectorAll('select')[k].focus()}
  });
  $('pairOut').innerHTML=[p.a,p.b].map((r,i)=>`<div><small>${r.id}　${r.short}</small><h3>${(i?row.r:row.l)?'成立':'不成立'}</h3></div>`).join('');
  $('pairMessage').textContent=split?'这里故意破坏字段一致性。出现重叠不能据此判定准则矛盾。':row.l&&row.r?(p.kind==='exclusive'?'两项同时成立，违反了设定的互斥假设。':'两项同时成立，含义不同，可以并存。'):'这组输入没有同时触发两项结论。'
 }
 $('pairCase').onchange=e=>{index=+e.target.value;example()};
 $('splitFact').onchange=e=>{split=e.target.checked;show()};
 $('scanPairs').onclick=()=>{totals();$('pairStatus').textContent='已重新检验全部登记组合，恢复共享字段。'};
 $('verifyPair').onclick=async()=>{
  const n=revision;
  $('verifyPair').disabled=true;$('pairStatus').textContent='本机 Lean 正在核验…';
  try{
   const res=await fetch('/api/pair',{method:'POST',headers:{'Content-Type':'application/json','X-Workbench':key},body:JSON.stringify({pair:active,split})});
   const data=await res.json();if(n!==revision)return;
   if(!res.ok||data.code!==$('pairCode').textContent)throw Error();
   $('pairStatus').textContent='Lean 已验证'+(run.hits.length?'同时成立的示例':'互斥命题')+(split?' · 仅限模拟对照':'')+'。'
  }catch{if(n===revision)$('pairStatus').textContent='未完成核验，请检查本机 Lean、Node.js 与服务。'}
  finally{if(n===revision)$('verifyPair').disabled=false}
 };
 $('pairDownload').onclick=()=>{
  const a=document.createElement('a');
  a.href=URL.createObjectURL(new Blob([$('pairCode').textContent],{type:'text/plain'}));a.download='RulePair.lean';
  a.click();setTimeout(()=>URL.revokeObjectURL(a.href),1000)
 };
 function entry(){
  const id=location.hash.slice('#pairs='.length);
  const a=pairs.findIndex(p=>p.a.id+'-'+p.b.id===id);
  if(a>=0){active=a;split=false;show()}
 }
 totals();entry();
 window.addEventListener('hashchange',entry)
})();
