(()=>{
'use strict';
const el=id=>document.getElementById(id), txt=x=>String(x).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;');
const norm=x=>String(x).normalize('NFKC').trim().toLowerCase().replace(/^asc\s*/,'').replace(/[\s‐‑–—_-]/g,'');
const {terms,bindings,rules,schema,defs,audit,relations,inventory='',paragraphs={},claims={}}=JSON.parse(el('catalogData').textContent);
const dict=document.body.dataset.page==='dictionary';
const key=document.querySelector('meta[name=engine]').content;
const local=key!=='standalone'&&location.hostname==='127.0.0.1';
const ext=(url,t)=>`<a href="${txt(url)}" target="_blank" rel="noopener noreferrer">${txt(t)} ↗</a>`;
const section=(name,body)=>`<section class="bookPart"><h3>${name}</h3>${body}</section>`;
const chip=(label,css='')=>`<span class="bookChip ${css}">${txt(label)}</span>`;
const note=x=>`<div class="bookNote">${txt(x)}</div>`;
const task=(href,label,main=false)=>`<a class="btn ${main?'primary':''}" href="${txt(href)}">${txt(label)} →</a>`;
const rid=i=>'R'+String(i).padStart(2,'0');
const modelled=new Set(rules.flatMap(r=>r.paragraphs));
const pos=Object.fromEntries(bindings.map(b=>[b.pos,b]));
const termLink=k=>`<a class="termChip" href="dictionary.html#${k}">${txt(terms[k].zh)} <small>${k}</small></a>`;
const ruleLink=(i,why)=>`<a class="ruleLine" href="rules.html#${rid(i)}"><span><strong>${txt(rules[i-1].short)}</strong><small>${txt(rules[i-1].asc)}</small></span><span>${txt(why)}　›</span></a>`;
const aliases=t=>[...new Set([...t.hints,...(schema.hints[t.id]||[])])];
const fieldsFor=k=>bindings.filter(b=>b.links.includes(k));
const direct=k=>[...new Set(fieldsFor(k).map(b=>Number(b.pos.slice(1,3))))];
const linked=k=>[...new Set([...(schema.context[k]||[]),...direct(k)])];
const ambiguity=k=>Object.keys(audit.collisions).filter(a=>audit.collisions[a].includes(k));
const usages=k=>audit.decisions.filter(([a,b])=>a===k||b===k);
const options=items=>items.map(([v,s])=>`<option value="${txt(v)}">${txt(s)}</option>`).join('');
const meaning=t=>t.id.startsWith('G')?'历史词头':'研究补充';
const topics=t=>[...new Set(t.refs.map(r=>r.cite.slice(0,3)).filter(a=>/^\d{3}$/.test(a)))];
const txs=rs=>Object.entries(schema.scenes).filter(([,s])=>s.rules.some(i=>rs.includes(i))).map(([k,s])=>task('index.html#scene='+k,s.label)).join('');
const title=(label,term,sub,tags)=>`<div class="between"><span class="smallCode">${txt(label)}</span><div class="row">${tags}</div></div><h2>${txt(term)}</h2><p class="hint">${txt(sub)}</p>`;
const query=el('lookup'),filter=el('filter'),topic=el('topic');
const ids=Object.keys(terms);
const termOptions=[['','全部词条'],['history','历史词头'],['extra','研究补充'],['variant','多版定义'],['clash','检索词重名'],['review','待核对关系'],['linked','关联规则'],['gap','暂未关联']];
const ruleOptions=[['','全部目录'],['code','可交互模型'],['research','已形式化段落'],['pending','待转写段落'],...(Object.keys(claims).length?[['claimed','已认领段落']]:[]),['scene','可用交易模板']];
const ruleRows=rules.map(r=>({...r,id:rid(r.i),topics:[r.asc.slice(4,7)],kind:'code'}));
const termRows=ids.map(k=>({...terms[k],topics:topics(terms[k]),kind:'term',links:linked(k),aliases:aliases(terms[k])}));
const repo='https://github.com/Pzlipzli/lean-gaap/blob/main/';
const progress=()=>ext(repo+'coverage/README.md','逐段进度与认领');
const indexed=[];
for(const line of inventory.trim().split('\n').filter(Boolean)){
 const [section,...numbers]=line.split(' ');
 for(const n of numbers){
  const id=section+'-'+n.replace(/[*!]/g,'');
  const kind=paragraphs[id]?'research':claims[id]?'claimed':'pending';
  indexed.push({id,kind,topics:[id.slice(0,3)],revision:n.includes('*'),sec:n.includes('!'),tags:[],...paragraphs[id]})
 }
}
const byId=new Map(indexed.map(x=>[x.id,x]));
const labels={research:'已形式化',pending:'待转写',claimed:'已认领'};
const listRows=ruleRows.concat(indexed.filter(x=>x.kind==='research'),indexed.filter(x=>x.kind!=='research'));
let all=dict?termRows:listRows,selected='',pageSize=65,found=[];
const take=(x,f)=>{
 if(!f)return true;
 if(!dict)return f==='scene'?x.kind==='code'&&!!txs([x.i]):x.kind===f;
 return {history:x.id.startsWith('G'),extra:x.id.startsWith('S'),variant:x.variant,clash:ambiguity(x.id).length,review:usages(x.id).some(r=>r[2]==='待核'),linked:x.links.length,gap:!x.links.length}[f]
};
function prepare(){
 for(const x of all){
  let main,hints,more;
  if(dict){
   main=[x.id,x.zh,x.en];hints=x.aliases;
   more=[x.note,...x.refs.map(r=>r.cite),...x.links.flatMap(i=>[rid(i),...rules[i-1].paragraphs]),...fieldsFor(x.id).flatMap(b=>[b.key,b.pos])]
  }else if(x.kind==='code'){
   main=[x.id,x.asc,...x.paragraphs,x.name,x.short];hints=[x.title];
   more=[x.summary,x.limit,...bindings.filter(b=>b.pos.startsWith(x.id+'.')).flatMap(b=>[b.key,b.zh,b.pos,...b.links.flatMap(k=>[k,terms[k].zh,terms[k].en])])]
  }else if(x.kind==='research'){
   main=[x.id,x.title,x.code.split(' ')[1]];hints=[];more=[x.scope,...x.tags]
  }else{main=[x.id];hints=[];more=x.tags}
  x.words=[main.map(norm),hints.map(norm),more.map(norm)]
 }
 const prior=topic.value;
 topic.innerHTML=options([['','全部专题'],...[...new Set(all.flatMap(x=>x.topics))].sort().map(t=>[t,'ASC '+t])]);
 topic.value=prior;
 el('overview').innerHTML=(dict?[ids.length+' 个词条',audit.occurrences+' 条历史用法',termRows.filter(x=>x.variant).length+' 个多版词头']:[rules.length+' 条交互模型',Object.keys(paragraphs).length+' 段已形式化',indexed.length.toLocaleString('zh-CN')+' 个索引段落']).map(x=>chip(x)).join('');
}
function select(id,scroll){
 const x=all.find(x=>x.id===id);if(!x)return;
 selected=id;
 el('choices').querySelectorAll('[data-id]').forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.id===id)));
 el('entry').innerHTML=dict?termDetail(x):x.kind==='code'?ruleDetail(x):x.kind==='research'?researchDetail(x):pendingDetail(x);
 if(el('leanFile'))el('leanFile').onclick=()=>{
  const a=document.createElement('a');
  a.href=URL.createObjectURL(new Blob(['import Std\n\n'+defs[x.name]+'\n\n#check '+x.name+'\n'],{type:'text/plain'}));
  a.download=x.id+'_'+x.name+'.lean';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),1500)
 };
 if(scroll&&matchMedia('(max-width:810px)').matches)el('entry').scrollIntoView({block:'start'});
}
function termDetail(t){
 const k=t.id,fields=fieldsFor(k),linkedIds=direct(k),extra=t.links.filter(i=>!linkedIds.includes(i));
 const pairs=usages(k),clashes=ambiguity(k);
 const nearby=[...new Set(clashes.flatMap(a=>audit.collisions[a]))].filter(a=>a!==k);
 let out=title(k,t.zh,t.en,chip(meaning(t))+(t.variant?chip('多版定义','warn'):'')+(clashes.length?chip('同名候选','warn'):''));
 out+=`<p class="meaning">${txt(t.note)}</p>`;
 if(t.aliases.length)out+=`<div class="row wordBank"><small>检索词</small>${t.aliases.map(a=>chip(a)).join('')}</div><small>这些表述用于检索，需结合专题与交易事实判断能否替换。</small>`;
 if(nearby.length)out+=section('同一检索词还可能指向',`<div class="row">${nearby.map(termLink).join('')}</div>`);
 if(t.variant)out+=note('多个历史来源的定义存在差异。上方为概括性释义，请按下方子专题与版本核对。');
 if(pairs.length)out+=section('容易混淆的概念',pairs.map(([a,b,status,why])=>`<div class="distinction"><div class="row">${termLink(a===k?b:a)}${chip(status,status==='待核'?'warn':'')}</div><p>${txt(why)}</p></div>`).join(''));
 out+=section('相关准则',linkedIds.map(i=>ruleLink(i,'字段关联')).join('')+extra.map(i=>ruleLink(i,'场景相关')).join('')||note('目前未关联可执行规则。可查阅来源，在准则库中核对条款覆盖情况。'));
 if(fields.length)out+=section('Lean 字段与口径',fields.map(b=>`<div class="mapRow"><div><code>${b.pos}</code>${txt(b.zh)}</div><div><b>${txt(b.key)}</b><small>${txt(b.scope)}</small></div></div>`).join(''));
 out+=section('来源与适用范围 · '+t.refs.length,t.refs.map(r=>`<div class="citation"><span>${ext(r.url,'ASC '+r.cite)}${r.asu?'　ASU '+txt(r.asu)+'　·　版本 '+r.variant:''}</span><small>${txt(r.flag)}</small></div>`).join(''));
 return out+`<div class="row nextSteps">${txs(t.links)}${!t.links.length?task('rules.html','查看准则目录'):''}</div>`
}
function ruleDetail(r){
 const fields=bindings.filter(b=>b.pos.startsWith(r.id+'.'));
 const shared=fields.flatMap(b=>bindings.filter(t=>b.key===t.key&&b.pos!==t.pos).map(t=>[b,t]));
 const pairs=audit.decisions.filter(([a,b])=>[a,b].some(pos=>pos.startsWith(r.id+'.')));
 const related=termsFor(r);
 let out=title(r.id+'　/　'+r.asc,r.title,'',chip('局部模型')+chip('待专业复核','warn'));
 out+=`<p class="meaning">${txt(r.summary)}</p>${note('适用前提　'+r.limit)}
 <div class="row refs">${ext(r.link,'历史段落出处')}${r.extra?ext(r.extra,'补充依据'):''}
 ${r.paragraphs.map(code=>paragraphs[code]?`<a href="#${code}" title="查看段落模型">${chip(code+' ↗')}</a>`:chip(code)).join('')}</div>
 <div class="panel"><div class="barcode"><span>USGAAP.lean　/　${r.name}</span><button id="leanFile">下载独立 .lean ↓</button></div><pre>${txt(defs[r.name])}</pre></div>
 <div class="row nextSteps">${task('lab.html#rule='+r.id,'扫描这条规则',true)}${txs([r.i])}</div>`;
 const comparisons=relations.filter(([a,b])=>a===r.id||b===r.id);
 if(comparisons.length)out+=section('跨规则检验',comparisons.map(([a,b,k,label])=>`<a class="ruleLine" href="lab.html#pairs=${a}-${b}"><span>${txt(label)} <small>${a} / ${b}</small></span><span>${k==='exclusive'?'检验互斥':'检验并存'} ›</span></a>`).join(''));
 out+=section('参数与术语逐项对照',fields.map(b=>`<div class="argCard"><div class="between"><strong>${txt(b.zh)}</strong><code>${b.pos} · ${b.type}</code></div>
 <p class="hint">${txt(b.note)}</p><div class="row">${b.links.map(termLink).join('')}</div></div>`).join(''));
 if(shared.length)out+=section('与其他规则共用的字段',shared.map(([b,t])=>`<a class="ruleLine" href="#${t.pos.split('.')[0]}"><span><strong>${txt(b.key)}</strong><small>${txt(b.scope)}</small></span><code>${t.pos} ›</code></a>`).join(''));
 if(pairs.length)out+=section('语义检查',pairs.map(([a,b,status,why])=>`<div class="distinction">${chip(status)} <code>${a} · ${b}</code><p>${txt(why)}</p></div>`).join(''));
 if(related.length)out+=section('更多相关概念',`<div class="row">${related.map(termLink).join('')}</div>`);
 return out
}
function termsFor(r){return ids.filter(k=>(schema.context[k]||[]).includes(r.i)&&!direct(k).includes(r.i))}
function flags(r){
 return (r.revision?chip('待修订 · 核对适用期','warn'):'')+(r.sec?chip('SEC'):'')
}
function researchDetail(r){
 const related=rules.filter(x=>x.paragraphs.includes(r.id));
 return title('ASC '+r.id,r.title,'',chip('已形式化')+flags(r))+
  '<p class="meaning">'+txt(r.scope)+'</p>'+
  '<div class="row refs">'+ext(r.source,'段落出处')+ext(repo+r.path,'GitHub 代码与测试')+'</div>'+
  '<div class="panel"><div class="barcode"><span>'+txt(r.path.split('#')[0])+'</span></div><pre>'+txt(r.code)+'</pre></div>'+
  note('局部模型，尚待专业复核。请在项目环境中运行以上定义和测试。')+
  (related.length?section('相关交互模型',related.map(x=>ruleLink(x.i,'查看字段与实验')).join('')):note('本段尚未接入交互实验。'))
}
function pendingDetail(r){
 const scope=r.id.split('-').slice(0,2).join('-');
 const matches=ids.filter(k=>terms[k].refs.some(f=>f.cite.startsWith(scope+'-')));
 return title('ASC '+r.id,r.kind==='claimed'?'已认领段落':'待转写段落','ASC 研究目录 · 2026 年 9 月快照',chip(labels[r.kind],'warn')+flags(r))+
 note(claims[r.id]?'已由 '+claims[r.id]+' 认领。':'已收录编号。转写前请核对适用期间、正文、例外及 GitHub 最新认领状态。')+
 '<div class="row nextSteps">'+ext(r.url||'https://asc.fasb.org/',r.url?'打开 FASB 原文定位':'打开 FASB 准则库')+progress()+'</div>'+
 (matches.length?section('同子专题的术语候选 · 尚未逐项绑定','<div class="row">'+matches.map(termLink).join('')+'</div>'):'')+
 (r.tags.length?section('引用这一段落的 XBRL 标签 · '+r.tags.length,'<div class="tagList">'+r.tags.map(t=>'<code>'+txt(t)+'</code>').join('')+'</div>'):'')
}
const rLabel=x=>x.tags.length?x.tags.length+' 个报表标签':x.sec?'SEC 段落':x.revision?'待修订 · 核对适用期':'仅收录编号';
function draw(){
 const list=el('choices');
 el('resultCount').textContent=!dict&&!filter.value&&!query.value&&!topic.value?
  rules.length+' 个模型 · '+indexed.length.toLocaleString('zh-CN')+' 段':'共 '+found.length.toLocaleString('zh-CN')+' 项';
 list.innerHTML=found.slice(0,pageSize).map(x=>`<button class="chooseItem" data-id="${x.id}" aria-pressed="${selected===x.id}">
  <span><strong>${txt(dict?x.zh:x.kind==='code'?x.short:x.title||'ASC '+x.id)}</strong>
  <small>${txt(dict?x.en:x.kind==='code'?x.asc:x.kind==='research'?'ASC '+x.id:(rLabel(x)))}</small></span>
  <span>${dict?x.variant?'多版':x.id:x.kind==='code'?x.id:labels[x.kind]}</span></button>`).join('')+
  (found.length>pageSize?'<button class="more btn" id="loadMore">显示更多</button>':'');
 if(el('loadMore'))el('loadMore').onclick=()=>{pageSize+=65;draw()}
}
function apply(prefer){
 const q=norm(query.value);
 let scored=[];
 for(const x of all){
  if(topic.value&&!x.topics.includes(topic.value)||!take(x,filter.value))continue;
  const [main,hints,more]=x.words;
  const score=!q?0:main.includes(q)?0:hints.includes(q)?1:main.some(s=>s.includes(q))?2:hints.some(s=>s.includes(q))?3:more.some(s=>s.includes(q))?4:9;
  if(score<9)scored.push([score,x])
 }
 found=scored.sort((a,b)=>a[0]-b[0]).map(r=>r[1]);
 const chosen=found.find(x=>x.id===prefer)||found[0];
 const ix=found.indexOf(chosen);
 if(ix>=65)found.unshift(...found.splice(ix,1));
 pageSize=65;draw();
 if(!chosen){
  selected='';el('entry').innerHTML='<h2>未找到匹配项</h2><p class="meaning">请尝试其他术语、段落号或放宽筛选范围。未收录的条款不会参与检验。</p>';return
 }
 select(chosen.id,false);
 revealChoice()
}
function revealChoice(){
 const list=el('choices'),active=list.querySelector('[aria-pressed=true]');
 if(active)list.scrollTop=Math.max(0,active.offsetTop-Math.max(0,(list.clientHeight-active.clientHeight)/2))
}
new ResizeObserver(revealChoice).observe(el('choices'));
const home=()=>location.hash.slice(1)||(dict?'G023':'R06');
function reset(){query.value='';filter.value='';topic.value='';apply(home())}
function clearHash(){if(location.hash)history.replaceState(null,'',location.href.split('#')[0])}
function help(){
 el('sheetB').innerHTML=`<h3>能核实的范围</h3><p>已登记 ${ids.length} 个词头及研究概念。${audit.occurrences} 条历史用法来自 ${audit.scopes} 个子专题。每条用法按词头、ASU、子专题、版本和页码核对。相同名称可能有多种定义。</p>
 <p>${Object.keys(audit.collisions).length} 个规范化检索词指向多个词头。${audit.decisions.length} 组概念或字段有显式判别记录。仍需专业复核词义、适用期和例外。${ext('https://asc.fasb.org/layoutComponents/getPdf?fileName=FASB_Codification_Notice_to_Constituents_V5.10_0.pdf&isSitesBucket=true#page=17','FASB 词典编纂说明')}</p>
 <h3>规则覆盖</h3><p>${rules.length} 条局部模型，涉及 ${modelled.size} 个段落。${bindings.length} 个输入参数已逐项登记类型、语义键和词条，${audit.shared} 个键由多条规则有条件共享。不能据此推断已覆盖全部 US GAAP 或语义无遗漏。</p>
 <p>段落进度与网页交互模型分别统计。一条模型可引用多个段落。编号及版本标记取自 2026 年 9 月的研究快照，需按实际报告期复核。${progress()}</p>
 <p>本机可选索引来自 ${ext('https://xbrl.fasb.org/us-gaap/2026/elts/us-gaap-ref-2026.xml','FASB 2026 XBRL 引用文件')}，只使用能充分定位的段落号。子段按所属段落汇总，依据链接核对实际生效版本。索引没有覆盖全部 ASC。</p>
 <small>© 2010–2026 Financial Accounting Foundation. © 2007–2010 XBRL US, Inc. All Rights Reserved. ${ext('https://xbrl.fasb.org/terms/TaxonomiesTermsConditions.html','Notice: Authorized Uses')}</small>`;
 el('sheet').showModal()
}
el('help').onclick=el('why').onclick=help;
el('dismiss').onclick=()=>el('sheet').close();
el('intro').textContent=dict?'按中文、英文或 ASC 编号检索，区分相近概念与适用范围。':'逐条查看适用条件、Lean 定义和参数对应的术语。';
el('coverage').innerHTML=dict?'历史版本与研究补充 · 未覆盖完整主词典':'2026 年 9 月研究快照 · '+progress();
query.placeholder=dict?'合同负债、service cost、G023':'术语、ASC 段落号或模型编号';
filter.innerHTML=options(dict?termOptions:ruleOptions);
el('exportList').onclick=()=>{
 const rows=found.map(r=>dict?{...terms[r.id],searchTerms:r.aliases,relations:usages(r.id),fields:fieldsFor(r.id),rules:r.links.map(rid)}:
  r.kind==='code'?{...rules[r.i-1],id:r.id,paragraphs:r.paragraphs,code:defs[r.name],bindings:bindings.filter(b=>b.pos.startsWith(r.id+'.'))}:
  {paragraph:r.id,url:r.url||r.source,status:labels[r.kind],owner:claims[r.id],pending:r.revision,sec:r.sec,title:r.title,scope:r.scope,code:r.code,path:r.path});
 const payload={scope:dict?'历史词头与研究补充，非完整 ASC 词典':'局部模型与引用定位，非全部 ASC',count:rows.length,rows};
 const a=document.createElement('a');
 a.href=URL.createObjectURL(new Blob([JSON.stringify(payload,null,2)],{type:'application/json'}));
 a.download=(dict?'dictionary':'rules')+'-selection.json';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),1500)
};
el('resetList').onclick=()=>{clearHash();reset()};
query.oninput=filter.onchange=topic.onchange=()=>{clearHash();apply()};
query.onkeydown=e=>{if(e.key==='Enter'&&found.length)select(found[0].id,true)};
el('choices').onclick=e=>{
 const row=e.target.closest('[data-id]');if(!row)return;
 history.replaceState(null,'','#'+row.dataset.id);select(row.dataset.id,true)
};
window.addEventListener('hashchange',reset);
prepare();apply(home());
if(!dict&&local){
 fetch('/api/references',{headers:{'X-Workbench':key}}).then(res=>{if(!res.ok)throw Error();return res.json()}).then(data=>{
  for(const [code,url,tags] of data){
   const row=byId.get(code);
   if(row){row.url=url;row.tags=tags;row.words[2].push(...tags.map(norm))}
  }
  if(data.length)apply(location.hash.slice(1)||selected)
 }).catch(()=>{el('coverage').innerHTML='可选索引未载入 · '+progress()})
}
})();
