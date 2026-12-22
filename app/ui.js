(()=>{
'use strict';
const $=k=>document.getElementById(k), D=JSON.parse($('bundle').textContent), {scenes,fields}=D.schema;
const engine=createEngine(D.schema), session=document.querySelector('meta[name=engine]').content;
const local=session!=='standalone'&&location.hostname==='127.0.0.1';
let term='G023',current=null,checked=null,rev=0,busy=false,timer;
const esc=s=>String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;').replaceAll("'","&#39;");
const btn=(act,t,cls='link')=>`<button class="${cls}" data-act="${act}">${t}</button>`;
const tag=(t,k='')=>`<span class="tag ${k}">${esc(t)}</span>`;
const ext=(url,t)=>`<a href="${esc(url)}" rel="noreferrer noopener" target="_blank">${esc(t)} ↗</a>`;
const statement=(t,s)=>`<div class="stack"><h3>${t}</h3>${s}</div>`;
const format=n=>n.toLocaleString('zh-CN',{maximumFractionDigits:4});
const rule=i=>D.rules.find(x=>x.i===+i);
const labels=D.rules.map(r=>r.short);
const ruleList=ids=>ids.map(i=>btn('rule:'+i,`<div class="between"><span class="mono">${rule(i).asc}</span><span class="hint">›</span></div><strong>${labels[i-1]}</strong>`,'rbtn')).join('');
const source=(ref)=>ext(ref.url,'ASC '+ref.cite)+(ref.asu?' · ASU '+ref.asu:'');
const related=z=>[...new Set([...(D.schema.context[z.id]||[]),...D.bindings.filter(b=>b.links.includes(z.id)).map(b=>+b.pos.slice(1,3))])];
const title=(i,t)=>`<h2><i>${i}</i>${t}</h2>`;
function toast(t){$('toast').textContent=t;$('toast').hidden=false;clearTimeout(timer);timer=setTimeout(()=>$('toast').hidden=true,3200)}
function sheet(t,html){$('sheetT').textContent=t;$('sheetB').innerHTML=html;if(!$('sheet').open)$('sheet').showModal();$('sheet').scrollTop=0}
function close(){if($('sheet').open)$('sheet').close()}
function saveFile(name,s){const u=URL.createObjectURL(new Blob([s],{type:'text/plain;charset=utf-8'}));const a=document.createElement('a');a.href=u;a.download=name;document.body.append(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(u),4500)}
function codeStyle(code){
 return code.split('\n').map(line=>{
  const [src,comment]=line.split('--');
  return esc(src).replace(/\b(import|open|def|example|by|decide|eval|if|then|else|theorem)\b/g,'<span class="kw">$1</span>').replace(/\b(true|false|some|none|[0-9]+)\b/g,'<span class="lit">$1</span>')+(comment?'<span class="com">--'+esc(comment)+'</span>':'')
 }).join('\n')
}
function showRule(k){
 const r=rule(k), bindings=D.bindings.filter(b=>+b.pos.slice(1,3)===r.i);
 sheet(r.asc,`<h3>${r.title}</h3><p>${esc(r.summary)}</p><div class="explain">${esc(r.limit)}</div><pre>${codeStyle(D.defs[r.name])}</pre>
 ${statement('字段映射',bindings.map(b=>`<div class="divider stack"><div><b>${b.zh}</b>　<code>${b.pos}</code></div><small>${esc(b.note)}</small><div class="row">${b.links.map(t=>btn('term:'+t,esc(D.terms[t].zh),'minor')).join('')}</div></div>`).join(''))}
 <div class="row"><a class="btn" href="rules.html#R${String(r.i).padStart(2,'0')}">打开准则库 →</a>${ext(r.link,'历史段落出处')} ${r.extra?ext(r.extra,'补充材料'):''}</div>
 <div class="row">${Object.entries(scenes).filter(([n,v])=>v.rules.includes(r.i)).map(([n,v])=>btn('load:'+n,'试用 · '+v.label,'btn')).join('')}</div>`)
}
function normal(s){return String(s).normalize('NFKC').trim().toLowerCase().replace(/^asc\s*/,'').replace(/[\s‐‑–—-]/g,'')}
function search(){
 const q=normal($('search').value);
 let matches=Object.values(D.terms).map(z=>{
  const primary=[z.zh,z.en,z.id].map(normal),hints=[...z.hints,...(D.schema.hints[z.id]||[])].map(normal);
  const rank=primary.includes(q)?0:hints.includes(q)?1:primary.some(a=>a.includes(q))?2:hints.some(a=>a.includes(q))?3:z.refs.some(r=>normal(r.cite).includes(q))?4:normal(z.note).includes(q)?5:9;
  return {z,rank}
 }).filter(t=>t.rank<9).sort((a,b)=>a.rank-b.rank);
 let matchedRules=q?D.rules.filter(r=>normal(r.asc).includes(q)||normal('R'+String(r.i).padStart(2,'0'))===q).map(r=>r.i):[];
 $('results').hidden=false;$('term').hidden=true;
 $('results').innerHTML=`<div class="between"><small>${matches.length} 个词条${matchedRules.length?' · '+matchedRules.length+' 条规则':''}</small>${btn('cancel','收起')}</div>${ruleList(matchedRules)}
 ${matches.filter(x=>x.rank<2).length>1?'<small class="warn">有多个同名候选，请核对适用范围。</small>':''}
 ${matches.map(({z,rank})=>btn('term:'+z.id,`<b>${esc(z.zh)} ${rank===1?' · 近义提示':''}</b><small>${esc(z.en)} · ${esc(z.refs[0].cite)}</small>`,'suggest')).join('')||(!matchedRules.length?'<p class="hint">本词库暂无匹配。可尝试更短的关键词或段落号。</p>':'')}`;
 $('results').scrollTop=0
}
function chooseTerm(k){
 close();term=k;const z=D.terms[term],rs=related(z),opts=Object.entries(scenes).filter(([name,s])=>s.term===k||s.rules.some(n=>rs.includes(n))).sort((a,b)=>+(b[1].term===k)-+(a[1].term===k));
 $('search').value=z.zh;$('results').hidden=true;$('term').hidden=false;
 for(const el of document.querySelectorAll('.quick button'))el.classList.toggle('selected',el.dataset.act==='term:'+k);
 $('term').innerHTML=`<div class="entry stack"><div><div class="between"><h3 class="termname">${esc(z.zh)}</h3><span class="mono">${k}</span></div><small>${esc(z.en)}</small></div><p>${esc(z.note)}</p>
 <div class="between small">${ext(z.refs[0].url,'ASC '+z.refs[0].cite)}<a href="dictionary.html#${k}">进入词典 ›</a>${btn('termDetail','查看出处 · '+z.refs.length)}</div>${z.variant?tag('不同版本的定义有差异','warn'):''}</div>
 <div><div class="between"><h4>相关准则</h4><small>${rs.length} 条已建模</small></div>${rs.length?ruleList(rs):'<p class="hint small">此词已登记出处，暂未关联可执行模型。</p>'}</div>
 ${opts.length?btn('load:'+opts[0][0],'载入「'+opts[0][1].label+'」示例 →','btn wide'):''}
 <p class="compact">出处来自历史更新文件与研究资料。检索命中只提供候选，请确认适用范围和有效版本。</p>`
}
function showTerm(){
 const z=D.terms[term];
 sheet(z.zh,`<div>${tag(z.en)} ${tag(z.id.startsWith('S')?'研究补充':'历史术语','good')}</div><p>${esc(z.note)}</p><small>提示词　${esc([...z.hints,...(D.schema.hints[term]||[])].join('、')||'无')}。需逐一核实，不能直接替换。</small>${z.refs.map(r=>`<div class="divider">${source(r)}<p class="hint">${esc(r.flag||'需核对适用期')}</p></div>`).join('')}${ruleList(related(z))}`)
}
function loadCase(n,alt){
 const item=scenes[n];chooseTerm(item.term);
 $('scene').value='';$('text').value=alt==null?item.sample:item.alts[alt];
 parse();if(matchMedia('(max-width:890px)').matches&&document.activeElement!==document.body)document.querySelector('.editor').scrollIntoView({block:'start'})
}
function counter(){$('count').textContent=$('text').value.length+' / 1200　·　原文仅在浏览器中解析'}
function invalidate(){
 counter();current=null;checked=null;rev++;
 $('work').innerHTML=title('02','核对事实与代码')+'<p class="hint">描述已修改，请点击「转写为 Lean」。未识别的条件会保留为未知。</p>';
 document.querySelectorAll('.samples button').forEach(b=>b.classList.remove('selected'))
}
function parse(){
 counter();rev++;checked=null;current=engine.parse($('text').value,$('scene').value);
 const s=scenes[current.scene];current.original={...current.values};
 document.querySelectorAll('.samples button').forEach(b=>b.classList.toggle('selected',b.dataset.act==='load:'+current.scene));
 if(!s||current.errors.length){
  $('work').innerHTML=title('02','未生成断言')+`<div class="status outside">${current.errors.map(e=>'<p>'+esc(e)+'</p>').join('')}</div><p>目前支持六类中文操作。每句尽量表达一个事实，金额需注明单位。多笔业务请分别检验。</p>`;current=null;return
 }
 if(!related(D.terms[term]).some(i=>s.rules.includes(i)))chooseTerm(s.term);
 $('work').innerHTML=`<div class="between">${title('02','核对事实与代码')}<div class="row">${tag(s.label,'good')}${btn('parse','还原提取值')}</div></div>
 <div class="scope">适用假设　${s.scope}</div>
 <div class="split"><div class="stack"><div class="between"><h4>提取的事实</h4><small>可修正 · ${current.scene==='classifyRight'?'款项列报':current.scene==='commission'?'月数与选择':current.usd?'美元':'元'}</small></div><div>
 ${s.keys.map(k=>{
  const [label,kind]=fields[k],x=current.values[k];
  return `<div class="evidence"><div><label for="f-${k}">${label}</label><small id="why-${k}">${esc(current.reason[k]||'没有识别到依据')}</small></div>
  ${kind==='bool'?`<select data-field="${k}" id="f-${k}">${[[null,'未知'],[true,'是'],[false,'否']].map(([v,t])=>`<option value="${v??''}" ${v===x?'selected':''}>${t}</option>`).join('')}</select>`:`<input data-field="${k}" id="f-${k}" value="${x??''}" type="number" step="1" min="${k==='flows'?-1e12:0}" max="${kind==='months'?1200:1e12}" placeholder="未知">`}</div>`
 }).join('')}</div>
 ${current.unmatched.length?`<div class="compact warn">未转写的语句　${esc(current.unmatched.join('，'))}</div>`:''}
 <div class="row">${s.rules.map(i=>btn('rule:'+i,rule(i).asc.split('、')[0],'minor')).join('')}${current.scene==='splitSale'?ext('https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=142','例 63'):''}</div></div>
 <div class="stack"><div class="panel"><div class="barcode"><span>Cases / Transaction.lean</span>${btn('copy','复制代码','')}</div><pre id="code"></pre></div><div class="row">${btn('explain','逐行解释')}${btn('download','下载独立 .lean')}${btn('online','在线编译 ↗')}</div></div></div>
 <div id="outcome" class="stack" aria-live="polite"></div>
 <div id="actions" class="between runrow"></div><div id="runlog" hidden></div>`;
 update()
}


function monetary(n){if(n==null)return '未知';return (Math.abs(n)>=10000?format(n/10000)+'万':format(n))+(current.usd?'美元':'元')}
function update(){
 const {values:x,scene:n}=current,sc=scenes[n];let valid=true;
 for(const k of sc.keys){
  const el=$('f-'+k),why=$('why-'+k);
  valid&&=el.validity.valid;
  el.classList.toggle('empty',x[k]==null);
  const changed=x[k]!==current.original[k];why.textContent=changed?'手动修改 · '+(current.reason[k]||'原文没有此项'):current.reason[k]||'没有识别到依据';
  why.classList.toggle('raw',changed)
 }
 current.valid=valid;
 $('runlog').hidden=true;
 if(!valid){
  $('code').textContent='-- 请先检查输入';$('outcome').innerHTML='<span class="warn">数值须为有效整数，请检查范围。</span>';$('actions').innerHTML='';return
 }
 current.code=engine.render(n,x);$('code').innerHTML=codeStyle(current.code);
 const result=engine.evaluate(n,x),amount=result.amount,status=result.status;
 const right=n==='classifyRight',isFee=n==='commission',planned=x[sc.keys.at(-1)],what=right?'对价权列报':isFee?'成本处理':n==='impairment'?'减值损失':'累计收入';
 let outcome={consistent:'与模型一致',conflict:'与模型冲突',missing:'证据或方案不足',outside:'超出适用范围'}[status];
 let msg='',clue='';
 const show=b=>right?(b==null?'未知':b?'应收款项':'合同资产'):isFee?(b==null?'未知':b?'立即费用化':'先资本化'):monetary(b);
 if(amount!=null){
  msg=`${what}　拟处理 ${show(planned)}　·　模型要求 ${show(amount)}`;
  if(planned!=null&&!isFee&&!right&&amount!==planned)msg+=`　·　${planned>amount?'多计':'少计'} ${monetary(Math.abs(amount-planned))}`;
  if(n==='advance'||n==='hold')clue='应保留合同负债 '+monetary(x.paid-amount)+'。'+(n==='hold'?'代管的额外条件和一般控制条件必须同时满足。':'收款本身不足以证明控制权转移。');
  if(n==='splitSale')clue='尚未履行的保管部分为 '+monetary(x.service-x.earned)+'，应列合同负债。';
  if(right)clue=amount?'该笔对价权已无条件，只需等待时间。':'该笔对价权仍附有时间以外的条件。';
  if(isFee)clue='只有原受益期不超过 12 个月且同类合同已选简化时，才按本路径立即费用化。';
  if(n==='impairment')clue=x.book>x.flows?'未通过可收回性测试，再用账面额与公允价值的差额计量，损失最低为零。':'预计未折现现金流达到或超过账面金额。'
 }else if(status==='outside')msg='该组事实不满足当前模型的范围要求，需另查其他条款。';
 if(status==='missing')clue='待核对　'+sc.keys.filter(k=>x[k]==null).map(k=>fields[k][0]).join('、')+'。请补充原文或手动更正。';
 $('outcome').innerHTML=`<div class="status ${status}"><div class="between"><h3>${outcome}</h3><span class="mono" id="proofTag">${checked?'Lean 已验证断言':'JS 预览 · 尚未编译'}</span></div><p>${msg}</p><p>${clue}</p></div>`;
 $('actions').innerHTML=local?`<div class="row">${btn('run',busy?'正在检验…':'运行 Lean　▶','btn primary')}${btn('commit','检验并存入项目','btn')}</div><small>仅发送字段值至本机，不传原文</small>`:`<div class="row">${btn('online','在 Lean 网页运行 ↗','btn primary')}${btn('guide','启动本地检验','btn')}</div><small>静态页面不执行 Lean</small>`;
 if(busy)for(const b of $('actions').querySelectorAll('button'))b.disabled=true;
 if(checked){
  $('runlog').hidden=false;$('runlog').innerHTML=`<div class="stack"><div class="row">${tag('编译通过','good')}<small>${esc(checked.version.split(',')[0])} · ${checked.ms} ms</small></div><pre>${esc(checked.log)}</pre>${checked.saved?'<code>已存入 '+esc(checked.saved)+'</code>':''}<small>编译通过表示 Lean 复算支持上方的模型结果。即使拟议处理与模型冲突，证明这一冲突的断言也能通过。</small></div>`
 }
}
function portable(){return D.portable+current.code.replace('import Workbench\n','')}
async function run(save){
 if(!local||busy||!current?.valid)return;
 const old=rev, {scene,values,code}=current;
 checked=null;busy=true;update();
 let problem='';
 try{
  const resp=await fetch('/api/check',{method:'POST',headers:{'Content-Type':'application/json','X-Workbench':session},body:JSON.stringify({scene,values,...engine.evaluate(scene,values),save})});
  const r=await resp.json();
  if(!resp.ok||!r.ok)throw Error((r.error||'请重新启动本地服务。')+'\n'+(r.log||''));
  if(r.code!==code)throw Error('本地和页面生成的代码不同，请刷新后重试。');
  if(old===rev)checked=r;else if(r.saved)toast('上一份案例已保存至 '+r.saved)
 }catch(e){problem=e.message}
 finally{
  busy=false;if(current){update();if(old===rev&&problem){$('runlog').hidden=false;$('runlog').innerHTML=`<div class="explain warn">未通过编译。${esc(problem)}</div>`}}
 }
}
function guide(){
 sheet('如何试用 Lean GAAP',`<p>先搜索术语并查看来源，载入示例或输入一笔业务。点击「转写为 Lean」后，逐项对照白话依据、数字和真假值。修正任一字段会撤销上一次的验证状态。</p>
 ${statement('1　当前覆盖','<p>已登记 '+Object.keys(D.terms).length+' 个词条，包含历史词头和补充概念。可搜索中英文、提示词和段落号。'+D.rules.length+' 条基础规则中部分用于六种交易模板。术语命中不代表确认条件成立。</p>')}
 ${statement('2　描述方式','<p>使用中文短句，每句话一个事实。金额注明单位，如 120 万元，整元入模。同一笔交易使用同一币种。不提供规则中需要的事实时，字段保留未知。只识别有限句式，务必核对提取结果。</p>')}
 ${statement('3　在哪里计算','<p>离线网页通过 JavaScript 预览。要执行项目内核验，安装 Lean 4.19.0 与 Python 3.9+，从项目根目录启动。</p><pre>python3 run.py --open</pre><p>本机只接收结构化变量，Lean 运行固定模板。点击「检验并存入项目」可在 Cases/generated 保存去掉原文的案例。保存的数字也可能敏感，请使用模拟数据。</p>')}
 ${statement('4　范围与隐私','<p>「下载独立 .lean」包含基础定义，可用 lean Transaction.lean 复核。在线编译会在另一个网站打开含数值的代码，只有明确点击继续后才会跳转。请勿使用真实机密数据。</p>')}
 <p class="explain">当前是局部转写，基于历史更新文件和研究解读。Lean 不核实合同、估价或专业判断。按报告期核对 ${ext('https://asc.fasb.org/','FASB ASC')} 后再使用。</p>`)
}
function explain(){
 const {scene,values}=current;
 sheet('原文怎样变成证明',`<p>这是受限中文解析器生成的候选输入。每个字段的原文依据见左侧，手动调整优先。</p><pre>${codeStyle(current.code)}</pre>
 ${statement('① 引入项目定义','<p><code>import Workbench</code> 引入检查函数，内部使用 USGAAP.lean 的规则。当前调用 <code>'+scene+'</code>。</p>')}
 ${statement('② 提供参数',scenes[scene].keys.map(k=>`<div class="between divider"><span>${fields[k][0]}</span><code>${k} = ${values[k]==null?'none':'some '+values[k]}</code></div>`).join(''))}
 ${statement('③ 核验预期结果','<p><code>none</code> 表示缺失。<code>#eval</code> 输出结果，<code>by decide</code> 让 Lean 检查具体输入的输出是否等于预览值。consistent 表示与模型一致，conflict 表示冲突，missing 表示缺少信息，outside 表示超出范围。</p>')}
 <details><summary>查看实际运行的模型</summary><pre>${codeStyle(D.portable)}</pre></details>`)
}
$('scene').innerHTML='<option value="">自动识别业务</option>'+Object.entries(scenes).map(([key,s])=>`<option value="${key}">${s.label}</option>`).join('');
$('samples').innerHTML='<small>示例</small>'+Object.entries(scenes).map(([k,s])=>btn('load:'+k,s.label,'')).join('');
$('env').innerHTML=`<span class="light"></span>${local?'本地 Lean 已连接':'离线预览 · 可导出 Lean'}`;$('env').classList.toggle('ok',local);
$('instruction').textContent='每句一个事实，写明单位。未提及的条件保留未知。';
$('text').addEventListener('input',invalidate);$('scene').addEventListener('change',invalidate);
$('search').addEventListener('input',search);$('search').addEventListener('focus',()=>{if($('search').value)$('search').select()});
$('search').addEventListener('keydown',e=>{if(e.key==='Escape')chooseTerm(term);if(e.key==='Enter'){search();$('results').querySelector('.suggest,.rbtn')?.click()}});
$('work').addEventListener('input',e=>{
 const el=e.target,k=el.dataset.field;if(!k||!current)return;
 current.values[k]=el.value===''?null:fields[k][1]==='bool'?el.value==='true':Number(el.value);
 checked=null;rev++;update()
});
document.addEventListener('click',async e=>{
 const el=e.target.closest('[data-act]');if(!el)return;
 const [a,t]=el.dataset.act.split(':');
 if(['copy','download','online','explain'].includes(a)&&!current?.valid){toast('请先更正字段');return}
 switch(a){
 case 'home':close();window.scrollTo(0,0);break;
 case 'close':close();break;
 case 'guide':guide();break;
 case 'catalog':sheet('已建模的 '+D.rules.length+' 条基础规则','<p>覆盖 ASC 606、340 和 360 的局部条件。点击段落可查看输入、代码及历史出处。</p><div>'+ruleList(D.rules.map(r=>r.i))+'</div>');break;
 case 'rule':showRule(t);break;
 case 'term':chooseTerm(t);break;
 case 'termDetail':showTerm();break;
 case 'erase':$('search').value='';search();$('search').focus();break;
 case 'cancel':chooseTerm(term);break;
 case 'clear':$('text').value='';invalidate();$('text').focus();break;
 case 'load':loadCase(t);break;
 case 'parse':parse();$('work').scrollIntoView({block:'start'});break;
 case 'run':await run(false);break;
 case 'commit':await run(true);break;
 case 'copy':try{await navigator.clipboard.writeText(current.code);toast('已复制项目代码')}catch{const r=document.createRange();r.selectNodeContents($('code'));window.getSelection().removeAllRanges();window.getSelection().addRange(r);toast('代码已选中，请使用复制快捷键')}break;
 case 'download':saveFile('Transaction.lean',portable());break;
 case 'explain':explain();break;
 case 'online':sheet('在外部 Lean 编辑器运行',`<p>继续后，Lean 代码及其中的金额和条件会交给 live.lean-lang.org 处理。不会包含原始描述。请只使用可公开的示例。</p><p class="hint">网页版本可能不同。请查看底部的 #eval 输出及是否出现编译错误。也可下载独立文件，在本机执行。</p><div class="row"><a class="btn primary" rel="noreferrer noopener" href="https://live.lean-lang.org/#code=${encodeURIComponent(portable())}" target="_blank">继续打开 Lean ↗</a>${btn('download','下载 .lean','btn')}</div>`);break
 }
});
const sceneLink=()=>{const k=location.hash.slice(7);loadCase(location.hash.startsWith('#scene=')&&Object.hasOwn(scenes,k)?k:'advance')};
sceneLink();window.addEventListener('hashchange',sceneLink)
})();
