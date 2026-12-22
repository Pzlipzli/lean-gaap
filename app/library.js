(()=>{
'use strict';
const el=id=>document.getElementById(id);
const key=document.querySelector('meta[name=engine]').content;
const local=location.hostname==='127.0.0.1'&&key!=='standalone';
const base=JSON.parse(el('baseCatalog').textContent);
const web=!local&&['https:','http:'].includes(location.protocol);
const prefix='lean-gaap/findings-v1/'+base.model+'/';
// Keep private notes separate from the public proof catalogue and from one another.
function browserNotes(){
 const notes=[];
 for(let i=0;i<localStorage.length;i++){
  const k=localStorage.key(i);
  if(!k?.startsWith(prefix))continue;
  try{
   const {title,note,q,facts,output,axis,updated}=JSON.parse(localStorage.getItem(k));
   const template=base.rows.find(row=>row.q[1]===q[1]&&row.q[2]===q[2]);
   if(!template||!Array.isArray(q)||q.length!==5||![8,16,24,32,40].includes(q[0])||
      !Array.isArray(q[3])||q[3].length!==template.facts.length||!q[3].every(Number.isInteger)||
      !['change','bend'].includes(q[4])||!Array.isArray(facts)||facts.length!==template.facts.length||
      ![title,note,output,axis,updated,...facts].every(x=>typeof x==='string'))continue;
   const {subject,ref,rule}=template;
   notes.push({id:k.slice(prefix.length),kind:'note',status:'手动记录',
               subject,ref,rule,title,note,q,facts,output,axis,updated});
  }catch{ /* An unreadable note must not hide the rest of the archive. */ }
 }
 return notes.sort((a,b)=>b.updated.localeCompare(a.updated))
}
function saveBrowser(r,title,note){
 const id=r.id||'note-'+crypto.getRandomValues(new Uint32Array(4)).join('-');
 const {q,facts,axis,output}=r;
 localStorage.setItem(prefix+id,JSON.stringify({title,note,q,facts,axis,output,updated:new Date().toISOString()}));
 return {id}
}
const escape=s=>String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;');
const count=n=>n.toLocaleString('zh-CN');
const preview=document.querySelector('.libraryPreview');
const drawer=document.createElement('dialog');
drawer.id='archiveDrawer';
drawer.setAttribute('aria-labelledby','archiveTitle');
drawer.innerHTML=`<div class="between shelfHead"><div><h2 id="archiveTitle">发现库</h2><small id="archiveSource"></small></div>
<button class="shelfClose" aria-label="关闭发现库">×</button></div><div id="shelfBody"></div>`;
document.body.append(drawer);
const body=el('shelfBody');
drawer.querySelector('.shelfClose').onclick=()=>drawer.close();
drawer.addEventListener('click',e=>{
 if(e.target===drawer&&e.clientX<drawer.getBoundingClientRect().left)drawer.close()
});
let rows=base.rows,online=false,filter='',query='',seq=0;
const styles={'已证明':'ok','归纳有反例':'counter','未证明':'open','手动记录':'manual'};
const tag=r=>`<span class="shelfTag ${styles[r.status]}">${escape(r.status)}</span>`;
const entry=(r,compact)=>`<button type="button" class="shelfEntry" data-entry="${escape(r.id)}">
 <span class="shelfMeta">${tag(r)} ${escape(compact?r.subject:r.ref)}</span>
 <strong>${escape(r.title)}</strong>${compact?'':'<small>'+escape(r.axis)+'　·　输出 '+escape(r.output)+'</small>'}
 </button>`;
function wire(container){
 container.querySelectorAll('[data-entry]').forEach(b=>b.onclick=()=>detail(rows.find(r=>r.id===b.dataset.entry)))
}
function renderRail(){
 document.querySelector('.foundCount').textContent=rows.length;
 if(preview){
 preview.innerHTML=`<div class="between"><h2>发现库</h2><button type="button" class="allFindings">查看全部 ${rows.length} ›</button></div>`+
  rows.slice(0,3).map(r=>entry(r,true)).join('');
 preview.querySelector('button').onclick=openList;
 wire(preview);
 }
 el('archiveSource').textContent=(web?'公开扫描结果与本浏览器记录':online?'本机数据库':local?'暂未连接数据库 · 离线快照':'离线快照')+'  ·  '+rows.length+' 条记录';
}
async function api(data){
 const opts={headers:{'X-Workbench':key},cache:'no-store'};
 if(data){opts.method='POST';opts.headers['Content-Type']='application/json';opts.body=JSON.stringify(data)}
 const res=await fetch('/api/findings',opts);
 if(!res.ok)throw Error('request failed');
 return res.json()
}
async function refresh(){
 if(web){
  try{rows=browserNotes().concat(base.rows)}catch{rows=base.rows}
  renderRail();
  if(drawer.open&&el('shelfResults'))results();
  return
 }
 if(!local)return;
 const n=++seq;
 try{
  const result=await api();
  if(n!==seq)return;
  if(result.model!==base.model)throw Error('model mismatch');
  rows=result.rows;online=true;
 }catch{
  if(n!==seq)return;
  rows=base.rows;online=false;
 }
 renderRail();
 if(drawer.open&&el('shelfResults'))results()
}
function show(content,focus){
 body.innerHTML=content;
 if(!drawer.open)drawer.showModal();
 body.scrollTop=0;
 (body.querySelector(focus)||drawer.querySelector('.shelfClose')).focus({preventScroll:true})
}
function results(){
 const term=query.trim().toLowerCase();
 const list=rows.filter(r=>(!filter||r.status===filter)&&
  [r.title,r.ref,r.rule,r.subject,r.axis,r.note,...r.facts].join(' ').toLowerCase().includes(term));
 const target=el('shelfResults');
 el('shelfTotal').textContent='共 '+list.length+' 条';
 target.innerHTML=list.map(r=>entry(r,false)).join('')||
  '<p class="shelfEmpty">'+(filter==='手动记录'&&!term?'在发现实验室选择一组输入，点「保存发现」即可在这里查看。':'没有匹配的记录，试试其他词或状态。')+'</p>';
 wire(target)
}
function openList(){query='';filter='';listView();refresh()}
function listView(){
 const states=['','手动记录','已证明','未证明','归纳有反例'];
 show(`<div class="shelfTools"><input type="search" id="shelfSearch" aria-label="搜索发现" placeholder="搜索术语、ASC 或笔记" value="${escape(query)}">
  <select id="shelfFilter" aria-label="筛选发现状态">${states.map(s=>`<option value="${s}" ${filter===s?'selected':''}>${s||'全部状态'}</option>`).join('')}</select></div>
  <div class="between shelfSummary"><small id="shelfTotal" aria-live="polite"></small><small>证明状态仅针对模型内的归纳条件</small></div>
  <div id="shelfResults"></div>`,'#shelfSearch');
 el('shelfSearch').oninput=e=>{query=e.target.value;results()};
 el('shelfFilter').onchange=e=>{filter=e.target.value;results()};
 results()
}
function detail(r,saved=false){
 const scan=r.kind==='scan';
 const hypothesis=r.conditions?.length?
  '当且仅当以下条件在变化前同时成立，输出才会改变。<ul>'+r.conditions.map(s=>'<li>'+escape(s)+'</li>').join('')+'</ul>':
  '每次改变这个输入，输出都会改变。';
 const info=scan?`<section class="shelfStats"><h3>自动归纳的假设</h3>
 <div class="shelfHypothesis">${hypothesis}</div>
 <p>沿此变量比较了 ${count(r.pairs)} 对相邻输入，${count(r.changes)} 对的输出有变化。</p>
 <p>${r.exceptions?'在本次范围内，归纳条件有 '+count(r.exceptions)+' 个反例。上方这组输入就满足假设的条件，但输出没有改变。':r.proof?'Lean 已证明这条变化规律。证明针对代码中的规则，实际交易仍需核实事实和准则适用范围。':'在扫描范围内未发现反例。Lean 尚未证明这个归纳条件。'}</p></section>`:'';
 show(`<button class="shelfBack">‹ 全部记录</button>${saved?'<p class="savedNotice" role="status">已保存到'+(web?'此浏览器':'本机数据库')+'</p>':''}
 <div class="shelfMeta">${tag(r)} ${escape(r.rule)} · ${escape(r.ref)}</div>
 <h2>${escape(r.title)}</h2>${r.note?`<p class="shelfText">${escape(r.note)}</p>`:''}
 <div class="shelfFacts"><h3>${escape(r.subject)}</h3>
 ${r.facts.map((s,i)=>i===r.q[2]?'<strong>'+escape(s)+'</strong>':'<div>'+escape(s)+'</div>').join('')}
 <div class="shelfOutput">模型输出　<b>${escape(r.output)}</b></div></div>
 <small>${r.q[4]==='bend'?'比较前后增量':'比较相邻输出'} · 整数范围 1–${r.q[0]}</small>
 <div class="row shelfActions"><button class="btn primary" id="shelfReplay">在实验室复现 →</button>
 ${!scan&&(local||web)?'<button class="btn" id="editFinding">编辑记录</button>':''}</div>
 ${info}${r.proof?`<details><summary>查看 Lean 定理与证明</summary><pre>${escape(r.proof)}</pre>
 <button class="btn" id="shelfDownload">下载 ${escape(r.id)}.lean</button></details>`:''}
 ${!scan&&r.updated?'<small>最后保存于 '+new Date(r.updated).toLocaleString('zh-CN')+'</small>':''}`,'.shelfBack');
 body.querySelector('.shelfBack').onclick=listView;
 el('shelfReplay').onclick=()=>{
  drawer.close();
  if(window.labReplay)window.labReplay(r.q);
  else location.href='lab.html#state='+base.model.slice(0,12)+'-'+encodeURIComponent(JSON.stringify(r.q))
 };
 if(el('editFinding'))el('editFinding').onclick=()=>edit(r);
 if(r.proof)el('shelfDownload').onclick=()=>{
  const link=document.createElement('a');
  link.href=URL.createObjectURL(new Blob([r.proof],{type:'text/plain;charset=utf-8'}));
  link.download=r.id+'.lean';link.click();setTimeout(()=>URL.revokeObjectURL(link.href),3000)
 }
}
function edit(r){
 if(!local&&!web){
  show('<h2>保存到本机数据库</h2><p class="shelfText">当前为离线快照。在项目目录运行 <code>python3 run.py --lab</code> 启动发现实验室，打开本机网页后即可保存记录。</p>','.shelfClose');
  return
 }
 show(`<h2>${r.id?'编辑记录':'保存发现'}</h2>
 <p class="shelfText">${escape(r.axis)}　·　模型输出 ${escape(r.output||r.pair)}</p>
 <form id="findingForm">
 <label>标题<input id="findingTitle" maxlength="70" required value="${escape(r.title)}"></label>
 <label>笔记（选填）<textarea rows="6" id="findingNote" maxlength="600" placeholder="这次变化有什么值得复核的地方？">${escape(r.note||'')}</textarea></label>
 <small>${web?'记录只保存在此浏览器，清除站点数据会丢失。请使用模拟数据，避免填写敏感信息。':'本机数据库会一并保存当前规则、输入、输出和扫描范围，以便复现。'}手动记录不代表已通过 Lean 证明。</small>
 <p id="shelfError" role="alert"></p><div class="row"><button type="submit" class="btn primary">保存到发现库</button>
 <button type="button" class="btn" id="cancelFinding">取消</button></div></form>`,'#findingTitle');
 el('cancelFinding').onclick=()=>r.id?detail(r):drawer.close();
 const form=el('findingForm');
 form.onsubmit=async e=>{
  e.preventDefault();
  const title=el('findingTitle').value.trim(),note=el('findingNote').value;
  if(!title){el('shelfError').textContent='请填写标题。';return}
  const btn=form.querySelector('button');
  btn.disabled=true;
  try{
   const saved=web?saveBrowser(r,title,note):await api({model:base.model,q:r.q,id:r.id||'',title,note});
   await refresh();
   if(drawer.open&&form.isConnected)detail(rows.find(item=>item.id===saved.id)||saved,true)
  }catch{
   btn.disabled=false;
   form.querySelector('#shelfError').textContent=web?'保存失败，请检查浏览器是否允许站点存储或存储空间是否已满。':'保存失败，请确认本机服务仍在运行，刷新后重试。'
  }
 }
}
document.querySelector('.shelfOpen').onclick=openList;
if(el('saveFinding'))el('saveFinding').onclick=()=>edit(window.labSelection());
renderRail();
window.addEventListener('pageshow',refresh);
window.addEventListener('focus',refresh);
if(web)window.addEventListener('storage',refresh);
})();
