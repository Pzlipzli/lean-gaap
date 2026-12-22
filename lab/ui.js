(()=>{
'use strict';
const $=id=>document.getElementById(id);
const D=JSON.parse($('dataset').textContent);
const shapes=D.rules.map(r=>r.fields.map(f=>f.type==='Bool'?2:D.top));
const key=document.querySelector('meta[name=engine]').content;
const local=location.hostname==='127.0.0.1'&&key!=='standalone';
const esc=x=>String(x).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;');
const fmt=x=>x.toLocaleString('zh-CN');
const total=(xs,f)=>xs.reduce((n,x)=>n+f(x),0);
const names=D.rules.map(r=>r.short);
const short={book:'账面金额',flows:'未折现现金流',fair:'公允价值',c:'资本化成本',n:'期限（月）',m:'已过月数',elected:'采用简化政策'};
const field=f=>short[f.name]||f.label;
const outputs=r=>r.out==='Bool'?['不成立','成立']:null;
const out=(r,x)=>outputs(r)?.[x]??fmt(x);
const arg=(f,n)=>f.type==='Bool'?['否','是'][n]:String(n+1);
const literal=(f,n)=>f.type==='Bool'?String(!!n):String(n+1);
const display=(r,i,n)=>arg(r.fields[i],n);
let db,ri=0,ax=0,pt=[],cap=D.top,mode='change',fit,removed=-1,marker='',tab=0,timer;
const votes=[...$('votes').children];
const savedKey='lean-gaap/lab/reviews-v1';
const records=[];
let disk=true;
function toast(s){$('toast').hidden=false;$('toast').textContent=s;clearTimeout(timer);timer=setTimeout(()=>$('toast').hidden=true,3100)}
function modal(title,body){$('sheetT').textContent=title;$('sheetB').innerHTML=body;if(!$('sheet').open)$('sheet').showModal();$('sheet').scrollTop=0}
$('close').onclick=()=>$('sheet').close();
function download(file,text){
 const a=document.createElement('a'),url=URL.createObjectURL(new Blob([text],{type:'text/plain;charset=utf-8'}));
 a.download=file;a.href=url;a.click();setTimeout(()=>URL.revokeObjectURL(url),3000)
}
async function copy(s){try{await navigator.clipboard.writeText(s);toast('已复制')}catch{modal('复制内容','<textarea rows="7" readonly>'+esc(s)+'</textarea>');$('sheetB').querySelector('textarea').select()}}
function setTab(t){
 tab=t;
 [...$('tabs').children].forEach((b,i)=>b.setAttribute('aria-pressed',String(t===i)));
 ['explorer','challenge','reviews','pairView'].forEach((id,i)=>$(id).hidden=i!==t);
 if(tab===1)gamePlot();
 if(tab===2)showRecords();
 if(tab===0){plot();scrollRule()}
}
[...$('tabs').children].forEach((b,i)=>b.onclick=()=>setTab(i));
function chart(id,ys,idx,boolIn=false,boolOut=false,highlight=[]){
 const el=$(id),W=Math.max(el.clientWidth,272),H=W<540?177:199;
 const L=boolIn?W*.24:Math.max(38,Math.min(W*.24,Math.max(...ys.map(y=>fmt(y).length))*7+9)),R=boolIn?W*.24:24;
 const low=Math.min(...ys,0),high=Math.max(...ys,1),dx=(W-L-R)/(ys.length-1);
 const X=i=>L+i*dx,Y=y=>17+(H-50)*(high-y)/(high-low);
 const xx=i=>boolIn?['否','是'][i]:i+1,yy=n=>boolOut?['否','是'][n]:fmt(n);
 const ticks=boolOut||high-low<2?[low,high]:[low,Math.round((high+low)/2),high];
 const focus=idx>=0?`<rect x="${X(idx)-3}" y="7" width="${dx+6}" height="${H-30}" fill="#ffeddd" rx="4"/>`:'';
 const step=Math.max(1,Math.ceil(ys.length/Math.floor(W/54)));
 const labels=ys.map((v,i)=>(i===ys.length-1||(i%step===0&&(ys.length-1-i)*dx>24))?
   `<text x="${X(i)}" y="${H-5}" text-anchor="middle">${xx(i)}</text>`:'').join('');
 const points=ys.map((y,i)=>[X(i),Y(y)].join(',')).join(' ');
 el.innerHTML=`<svg width="100%" height="${H}" viewBox="0 0 ${W} ${H}" role="img" aria-label="${ys.length} 个离散输出，横轴为输入，纵轴为输出。">
  ${focus}${ticks.map(y=>`<line x1="${L}" y1="${Y(y)}" x2="${W-R}" y2="${Y(y)}" stroke="#dfd1c4" stroke-dasharray="4 4"/><text x="${L-9}" y="${Y(y)+4}" text-anchor="end">${yy(y)}</text>`).join('')}
  <polyline points="${points}" fill="none" stroke="#a24723" stroke-width="2.3" stroke-linejoin="round"/>
  ${highlight.map(i=>`<line x1="${X(i)}" y1="${Y(ys[i])}" x2="${X(i+1)}" y2="${Y(ys[i+1])}" stroke="#e3992d" stroke-width="4"/>`).join('')}
  ${ys.map((v,i)=>`<circle cx="${X(i)}" cy="${Y(v)}" r="${idx>=0&&(i===idx||i===idx+1)?4.5:Math.min(2.9,dx*.26)}" fill="${idx>=0&&(i===idx||i===idx+1)?'#e3992d':'#a24723'}" stroke="white" stroke-width="1"><title>${xx(i)} → ${yy(v)}</title></circle>`).join('')}${labels}</svg>`;
 el.onclick=e=>{
  const i=Math.min(ys.length-2,Math.max(0,Math.floor((e.clientX-el.getBoundingClientRect().left-L)/dx)));
  if(id==='graph'){edge(i)}else{$('guess').value=i;clearGame()}
 }
}
function ready(q){
 return Array.isArray(q)&&q.length===5&&[8,16,24,32,40].includes(q[0])&&Number.isInteger(q[1])&&
  q[1]>=0&&q[1]<shapes.length&&Number.isInteger(q[2])&&q[2]>=0&&q[2]<shapes[q[1]].length&&
  Array.isArray(q[3])&&q[3].length===shapes[q[1]].length&&q[3].every((x,i)=>Number.isInteger(x)&&x>=0&&x<Math.min(q[0],shapes[q[1]][i])-(i===q[2]?1:0))&&
  ['change','bend'].includes(q[4])&&(q[4]!=='bend'||shapes[q[1]][q[2]]>2)
}
const state=()=>[cap,ri,ax,pt.slice(),mode];
const sign=()=>JSON.stringify(state());
const snapshot=()=>D.model.slice(0,12);
function getLink(){return location.href.split('#')[0]+'#state='+snapshot()+'-'+encodeURIComponent(sign())}
function loadLink(){
 if(location.hash.startsWith('#pairs'))return;
 if(/^#rule=R[0-9]+$/.test(location.hash)){
  const idx=D.rules.findIndex(r=>r.id===location.hash.slice(6));
  if(idx>=0)return [D.top,idx,undefined,undefined,'change']
 }
 const m=location.hash.match(/^#state=([a-f0-9]+)-(.+)$/);
 if(m&&m[1]===snapshot())try{const q=JSON.parse(decodeURIComponent(m[2]));if(ready(q))return q}catch{}
 if(location.hash)toast('复现信息或模型版本不匹配，已打开默认扫描。')
}
function rescan(q){
 cap=q?q[0]:+$('cap').value;$('cap').value=cap;
 db=survey(D.tables,shapes,cap);
 const every=db.flatMap((v,r)=>v.axes.map(a=>({r,...a})));
 const pairs=total(every,a=>a.pairs),size=total(db,z=>z.ys.length);
 $('totals').textContent=fmt(size)+' 组输入 · '+fmt(pairs)+' 对比较';
 $('list').innerHTML=db.map(({axes},i)=>`<button class="rule" data-rule="${i}"><span><b>${names[i]||esc(D.rules[i].name)}</b><small>${esc(D.rules[i].asc)}</small></span><span class="count">${fmt(total(axes,a=>a.changes))} / ${fmt(total(axes,a=>a.pairs))}</span></button>`).join('');
 [...$('list').children].forEach((b,i)=>b.onclick=()=>choose(i));
 // Presentation only. Start on the least frequent exactly described numeric-axis change.
 const first=every.filter(a=>a.pairs>a.changes&&a.changes&&a.fit.exceptions===0&&db[a.r].dims[a.axis]>2)
  .sort((a,b)=>a.changes/a.pairs-b.changes/b.pairs)[0]||every[0];
 if(q)choose(q[1],q[2],q[3],q[4]);else choose(first.r,first.axis);
}
function scrollRule(){
 const el=$('list'),item=el.children[ri];
 if(item&&el.scrollWidth>el.clientWidth)el.scrollLeft=item.offsetLeft-el.offsetLeft
}
function choose(i,a,p,m='change'){
 ri=i;const r=D.rules[ri],g=db[ri];
 [...$('list').children].forEach((b,j)=>b.setAttribute('aria-pressed',String(j===ri)));
 scrollRule();
 $('ref').textContent=r.id+'　/　'+r.asc;
 $('title').textContent=r.title;
 $('scope').textContent=r.limit;
 $('axis').innerHTML='';
 r.fields.forEach((f,j)=>$('axis').add(new Option(field(f),j)));
 const first=g.axes.filter(x=>g.dims[x.axis]>2&&x.changes>0)
  .sort((x,y)=>x.fit.exceptions-y.fit.exceptions||x.changes/x.pairs-y.changes/y.pairs)[0];
 chooseAxis(a??first?.axis??0,p,m)
}
function chooseAxis(i,p,m='change'){
 ax=i;mode=m;const r=D.rules[ri],g=db[ri],s=g.axes[ax];
 $('axis').value=ax;
 $('target').options[1].disabled=g.dims[ax]<3;
 $('target').value=mode;
 const fixed=$('fixed');fixed.innerHTML='';
 for(const [j,f] of r.fields.entries())if(j!==ax){
  const label=document.createElement('label');
  label.innerHTML=esc(field(f))+(f.type==='Bool'?`<select id="f${j}"><option value="0">否</option><option value="1">是</option></select>`:
   `<strong id="v${j}"></strong><input type="range" min="0" max="${cap-1}" id="f${j}">`);
  if(f.type==='Int')label.className='numeric';
  fixed.append(label);
  $('f'+j).oninput=e=>{resetTest();pt[j]=+e.target.value;plot()}
 }
 $('focusEdge').max=g.dims[ax]-2;
 learn();
 // Prefer a central example when a peak on the right edge hides the curve.
 let start=s.point;
 if(!p&&g.dims[ax]>2&&s.changes){
  const w=Blind.strides(g.dims);
  let cost=Infinity;
  for(let k=0;k<g.ys.length;k++){
   const pos=Math.floor(k/w[ax])%g.dims[ax];
   if(pos===g.dims[ax]-1||g.ys[k+w[ax]]===g.ys[k])continue;
   const v=Blind.coords(k,w,g.dims);
   const d=Math.abs(pos-(g.dims[ax]-2)/2)*(s.peak+1)-Math.abs(g.ys[k+w[ax]]-g.ys[k]);
   if(d<cost){cost=d;start=v}
  }
 }
 jump(p||start)
}
function resetTest(){
 removed=-1;marker='';
 for(const b of $('terms').children)b.setAttribute('aria-pressed','true')
}
function jump(x,msg='',drop=-1){
 resetTest();pt=x.slice();marker=msg;removed=drop;
 if(drop>=0)$('terms').children[drop].setAttribute('aria-pressed','false');
 plot()
}
function edge(i){resetTest();pt[ax]=i;plot()}
function plot(){
 if(!db||tab!==0)return;
 const r=D.rules[ri],g=db[ri],s=g.axes[ax],f=r.fields[ax];
 const line=Blind.slice(g.dims,g.ys,ax,pt),j=pt[ax],x=line[j],y=line[j+1],delta=y-x;
 for(let k=0;k<pt.length;k++)if(k!==ax){
  $('f'+k).value=pt[k];
  if($('v'+k))$('v'+k).textContent=pt[k]+1
 }
 $('focusEdge').value=j;$('minus').disabled=j===0;$('plus').disabled=j===g.dims[ax]-2;
 $('edge').textContent=display(r,ax,j)+' → '+display(r,ax,j+1);
 $('plotLabel').textContent=(r.out==='Bool'?'规则输出':r.name==='amortNum'?'累计摊销分子，金额须除以期限':'模型输出（模拟金额单位）')+'　·　横轴为'+field(f);
 $('pair').textContent=out(r,x)+' → '+out(r,y);
 $('badge').innerHTML=`<span class="delta ${delta?'':'quiet'}">${!delta?'本步不变':r.out==='Bool'?'判断翻转':'相差 '+fmt(Math.abs(delta))}</span>`;
 chart('graph',line,j,f.type==='Bool',r.out==='Bool',[j]);
 const active=mode==='change'?delta!==0:j>0&&delta!==line[j]-line[j-1];
 let note=mode==='change'?(active?'这一步的输出发生改变。':'这一步的输出相同。'):(j===0?'首点没有前一步。':active?'此处前后两步的增量不同。':'此处前后两步的增量相同。');
 $('message').className=marker?'warn':'';
 $('message').textContent=marker+note+' 该轴共比较 '+fmt(s.pairs)+' 对，'+fmt(s.changes)+' 对改变输出。'+(g.dims[ax]>2?' 另有 '+fmt(s.turns)+' 个位置前后增量不同。':'');
 votes.forEach(b=>b.setAttribute('aria-pressed',String(records.some(v=>v.key===sign()&&v.vote===b.textContent))))
}
$('axis').onchange=()=>chooseAxis(+$('axis').value);
$('highest').onclick=()=>jump(db[ri].axes[ax].point);
$('minus').onclick=()=>edge(Math.max(0,pt[ax]-1));$('plus').onclick=()=>edge(Math.min(db[ri].dims[ax]-2,pt[ax]+1));
$('focusEdge').oninput=e=>edge(+e.target.value);
$('target').onchange=()=>{mode=$('target').value;learn();jump(fit.witness||pt)};
for(const v of [8,16,24,32,D.top])$('cap').add(new Option('1 – '+v,v));
$('cap').value=cap;
$('cap').onchange=()=>rescan([+$('cap').value,ri,ax,undefined,mode]);
$('rescan').onclick=()=>{rescan();toast('全部规则已重新扫描')};


function condition(r,[op,i,j]){
 if(r.fields[i].type==='Bool'&&(op==='next'||op==='less'))
  return field(r.fields[i])+' = 否，'+field(r.fields[j])+' = 是';
 return field(r.fields[i])+({fixed:' = ',same:' = ',next:' + 1 = ',less:' < '})[op]+(op==='fixed'?display(r,i,j):field(r.fields[j]))
}
function learn(){
 const g=db[ri],r=D.rules[ri];
 fit=mode==='change'?g.axes[ax].fit:Blind.infer(g.dims,g.ys,ax,mode);
 const {terms,positives,total:count,exceptions,counter,witness,proofs}=fit;
 let summary=`在 ${fmt(count)} 组比较中，${fmt(positives)} 组满足目标。`;
 if(!positives)summary+='网格内没有命中，可扩大范围或更换目标。';
 else if(terms.length)summary+=exceptions?`以下条件覆盖全部命中，但多包含 ${fmt(exceptions)} 组。`:'下列条件同时成立时恰好命中。点击一项，检验去掉它会怎样。';
 else summary+=exceptions?'暂时无法用现有条件组合精确描述。':'整个网格都命中，无需附加条件。';
 $('finding').textContent=summary;
 $('terms').innerHTML='';
 terms.forEach((t,i)=>{
  const b=document.createElement('button');b.textContent=condition(r,t)+'　×';
  b.title='试着去掉这个条件';b.setAttribute('aria-pressed','true');
  b.onclick=()=>{
   if(removed===i)jump(witness);
   else if(proofs[i])jump(proofs[i],'找到反例。去掉「'+condition(r,t)+'」后，其余条件都满足。',i)
  };$('terms').append(b)
 });
 $('actions').innerHTML='';
 function action(text,fn,primary=false){
  const b=document.createElement('button');b.className='btn'+(primary?' primary':'');b.textContent=text;b.onclick=fn;$('actions').append(b)
 }
 if(witness)action('看命中样本',()=>jump(witness));
 if(counter)action('查看误判',()=>jump(counter,'反例满足候选条件，但未达到目标。'));
 if(mode==='change'&&positives&&!exceptions&&local)action('用 Lean 试证一般规律',prove,true);
 $('methodNote').textContent='条件用左侧输入值表述。只尝试常量、相等、大小与相邻关系的合取。'+
  (local?'只有借助 Lean 验证一般命题后，才可以超出网格讨论。':'本页使用 Lean 预先计算的输出。在本机启动服务后可试证一般规律。')
}
function codeFor(r,axis,values){
 const xs=values.slice(),ys=Blind.slice(db[ri].dims,db[ri].ys,axis,xs);
 const list=ys.map(x=>r.out==='Bool'?String(Boolean(x)):String(x));
 const seq=ys.map((_,i)=>literal(r.fields[axis],i));
 const args=r.fields.map((f,i)=>i===axis?'x':literal(f,xs[i])).join(' ');
 return `import Std

${r.code}

def inputs : List ${r.fields[axis].type} := [${seq.join(', ')}]
def observed := inputs.map fun x => ${r.name} ${args}

#eval observed
example : observed = [${list.join(', ')}] := by decide
`
}
function showProof(code,body){
 modal('Lean 复核',body+`<pre>${esc(code)}</pre><div class="row"><button class="btn primary" id="saveCode">下载独立 .lean</button><button class="btn" id="copyCode">复制代码</button></div>`);
 $('saveCode').onclick=()=>download('Discovery.lean',code);$('copyCode').onclick=()=>copy(code)
}
$('evidence').onclick=()=>{
 const r=D.rules[ri];showProof(codeFor(r,ax,pt),`<p>下方代码复算当前图上的整条曲线。它仅验证这些输入对应的输出。</p><a target="_blank" rel="noopener" href="${esc(r.link)}">${esc(r.asc)} · 参考出处 ↗</a>`)
};
const cache=new Map();
async function requestProof(rule,axis,terms){
 const body=JSON.stringify({rule,axis,terms});
 if(cache.has(body))return cache.get(body);
 const res=await fetch('/api/prove',{method:'POST',headers:{'Content-Type':'application/json','X-Workbench':key},body});
 if(!res.ok)throw Error('无法完成证明，请确认服务仍在运行并刷新重试。');
 const data=await res.json();cache.set(body,data);return data
}
async function prove(){
 const r=ri,a=ax,f=fit;
 const body=`<p>在原模型中，把「${esc(field(D.rules[r].fields[a]))}」从否改为是或增加 1，何时改变输出？对其余所有布尔值和全部正整数尝试证明。</p>`;
 modal('Lean 正在验证',body+'<p>自动生成命题，运行固定证明策略…</p>');
 const wait=$('sheetB').lastElementChild;
 try{
  const result=await requestProof(r,a,f.terms);
  if(!$('sheet').open||!wait.isConnected)return;
  showProof(result.code,body+(result.verified?`<div class="status"><b>一般命题已通过 Lean 验证</b><p>结论覆盖模型的正整数和布尔输入域。它没有核实准则翻译或交易事实。</p><small>${esc(result.version)}<br>${esc(result.log)}</small></div>`:
   '<div class="status missing">未证明。当前策略未能建立一般结论，有限范围内的观察仍然保留。无法据此判定命题为假。</div>'))
 }catch(e){if(wait.isConnected)wait.textContent=e.message}
}
function methods(){
 modal('扫描原理与范围',`<h3>1　先计算，再隐去含义</h3><p>生成页面时，从 USGAAP.lean 取出基础定义。Lean 按声明顺序计算所有输入。布尔值取否、是，整数统一取 1 至 ${D.top}。网页只把各轴长度和输出数组交给扫描器，搜索不读取函数名、条款与预期结论。</p>
 <h3>2　逐对比较</h3><p>每次只增加一个输入，比较输出是否改变，再比较前后两步增量是否不同。曲线连线仅帮助读图，未插值。打开时优先展示能精确描述、变化比例最低的非恒定整数轴。最大变化按绝对值计算，并列时定位首项。</p>
 <h3>3　从命中样本归纳</h3><p>先找命中样本共享的相等、大小、固定值、差一关系，再去掉对排除反例没有帮助的条件。条件用输入的网格顺序比较，金额与月份等不同单位间的关系可能没有经济含义。尝试移除条件，就能找到一组原本被该条件排除的反例。</p>
 <h3>4　检查能否推广</h3><p>有限网格上的精确描述可能过拟合。本机版会将能精确描述的相邻变化写为双向命题，尝试用 Lean 在全体正整数和布尔值上验证。自动证明可能失败。范围不含零和负整数、分数或未建模的规则组合。</p>
 <p>边界扫描按单条规则运行。跨规则检验按语义键连接同一事实，并检查已登记的互斥或并存假设。未检查输入组合在真实合同中是否可能，也未自动发现所有会计操纵。复核记录保存在当前浏览器，自定义数列不会上传。</p>
 <small>模型标识　${snapshot()}　·　生成与扫描代码见项目内 lab/</small>`)
}
$('help').onclick=$('about').onclick=methods;
function statement(q,vote){
 const [,i,j,x,m]=q,r=D.rules[i];
 return [r.id+' '+r.asc+'　'+r.title,'输入范围 1–'+q[0]+'，目标 '+(m==='change'?'相邻输出不同':'前后增量不同'),
  ...r.fields.map((f,k)=>f.label+'　'+arg(f,x[k])+(k===j?' → '+arg(f,x[k]+1):'')),
  '复核意见　'+vote,'模型标识　'+snapshot()].join('\n')
}
function persist(){
 try{localStorage.setItem(savedKey,JSON.stringify(records.map(v=>[JSON.parse(v.key),v.vote,snapshot()])))}catch{disk=false}
 refreshCount()
}
function refreshCount(){$('reviewTab').textContent='我的复核'+(records.length?' '+records.length:'')}
try{
 for(const [q,v,m] of JSON.parse(localStorage.getItem(savedKey)||'[]')){
  if(m===snapshot()&&ready(q)&&votes.some(b=>b.textContent===v))records.push({key:JSON.stringify(q),vote:v})
 }
}catch{disk=false}
refreshCount();
votes.forEach(b=>b.onclick=()=>{
 const k=sign(),i=records.findIndex(v=>v.key===k);
 if(i>=0)records.splice(i,1);
 records.unshift({key:k,vote:b.textContent});persist();plot();
 toast(disk?'已存入「我的复核」':'浏览器禁止保存，本次记录仅在页面中保留')
});
function feedback(v){
 const q=JSON.parse(v.key),[,i,j,x]=q,r=D.rules[i],w=Blind.strides(shapes[i]);
 const k=Blind.at(x,w),y=D.tables[i];
 return statement(q,v.vote)+'\n实际输出　'+out(r,y[k])+' → '+out(r,y[k+w[j]])
}
function showRecords(){
 $('reviewList').innerHTML='';
 if(!records.length)$('reviewList').textContent='还没有记录。去「扫描规则」选择一组输入，再标注你对这次变化的看法。';
 $('export').disabled=!records.length;
 records.forEach((v,i)=>{
  const q=JSON.parse(v.key),el=document.createElement('div');
  el.className='review';
  el.innerHTML=`<b>${esc(v.vote)}　·　${esc(names[q[1]])}</b><p>${esc(feedback(v)).replaceAll('\n','<br>')}</p>
    <div class="row"><button class="btn">复现</button><button class="btn">复制反馈</button><button class="link">移除此条</button></div>`;
  const btn=el.querySelectorAll('button');
  btn[0].onclick=()=>{rescan(q);setTab(0)};btn[1].onclick=()=>copy(feedback(v));
  btn[2].onclick=()=>{records.splice(i,1);persist();showRecords()};
  $('reviewList').append(el)
 })
}
$('export').onclick=()=>download('reviews.txt',records.map(feedback).join('\n\n'));
$('share').onclick=()=>{if(location.protocol==='file:')copy(feedback({key:sign(),vote:'待复核'}));else copy(getLink())};
if(location.protocol==='file:')$('share').textContent='复制复现信息';
else $('share').textContent=local?'复制本机复现链接':'复制复现链接';
window.addEventListener('hashchange',()=>{if(location.hash.startsWith('#pairs')){setTab(3);return}const q=loadLink();if(q){rescan(q);setTab(0)}});


let series=[],guessed=[];
const entropy=(n)=>Math.floor(Math.random()*n);
function gamePlot(){
 if(tab===1)chart('challengeGraph',series,+$('guess').value,false,false,guessed)
}
function clearGame(){
 guessed=[];$('answer').hidden=true;gamePlot()
}
function setGame(xs){
 series=xs;$('series').value=xs.join(', ');$('invalid').textContent='';$('guess').innerHTML='';
 for(let j=0;j<xs.length-1;j++)$('guess').add(new Option((j+1)+' → '+(j+2),j));
 $('guess').value=Math.floor((xs.length-2)/2);clearGame()
}
function shuffle(){
 let y=20+entropy(25);
 setGame(Array.from({length:18},()=>{y+=entropy(15)-7;return y}))
}
function reveal(compare){
 const [a]=Blind.scan([series.length],series);
 const diffs=series.slice(1).map((x,i)=>Math.abs(x-series[i]));
 const guess=+$('guess').value;
 guessed=diffs.map((d,j)=>d===a.peak?j:-1).filter(x=>x>=0);
 const lead=compare&&a.peak?(guessed.includes(guess)?'猜中了。':'你的预测相差 '+fmt(diffs[guess])+'。'):'';
 const detail=!a.peak?'全部输出相同，没有跳变。':
  !a.turns?'每步增量相同，没有独特的变化点。':
  '绝对变化最大为 '+fmt(a.peak)+'，位置为 '+guessed.map(i=>`${i+1}→${i+2}`).join('、')+'。';
 $('answer').hidden=false;$('answer').textContent=lead+detail+' 共比较 '+a.pairs+' 对，前后增量不同的位置有 '+a.turns+' 个。';
 if(!a.peak||!a.turns)guessed=[];
 gamePlot()
}
$('guess').onchange=clearGame;
$('flat').onclick=()=>{setGame(Array(18).fill(20));reveal(false)};
$('linear').onclick=()=>{setGame(Array.from({length:18},(_,i)=>i*2));reveal(false)};
$('shuffle').onclick=shuffle;
$('series').oninput=()=>{$('invalid').textContent='请点「扫描我的数列」以更新曲线。'};
$('reveal').onclick=()=>reveal(true);
$('testSeries').onclick=()=>{
 const nums=$('series').value.trim().split(/[,，;；\s]+/);
 if(nums.length<4||nums.length>80||nums.some(n=>!/^[-+]?\d+$/.test(n)||Math.abs(+n)>1000000)){
  $('invalid').textContent='请输入 4 至 80 个整数，用逗号或空格分开，绝对值不超过 1,000,000。';return
 }
 setGame(nums.map(Number));reveal(false)
};
window.addEventListener('resize',()=>{if(tab===0){plot();scrollRule()};if(tab===1)gamePlot()});
$('batch').textContent=local?'批量试证':'全部归纳';
$('batch').onclick=async()=>{
 const jobs=db.flatMap((g,r)=>g.axes.map(s=>({r,s})));
 const pending=jobs.filter(j=>j.s.changes&&!j.s.fit.exceptions);
 modal(local?'自动归纳与 Lean 试证':'自动归纳清单',`<div class="batchInfo"><p id="counts"></p><progress value="0" max="${pending.length}" id="progress"></progress></div><small>${local?'按输入方向逐个验证。关闭弹窗会停止后续请求。':'此页显示网格内的归纳结果。要运行一般证明，请使用本机服务。'} 点击任一行返回图表，选择证据或检查反例。</small><div id="resultsTable"></div>`);
 const table=$('resultsTable'),cached=$('counts'),prog=$('progress');
 prog.hidden=!local;
 let yes=0,no=0,fail=0,done=0;
 const show=()=>{cached.textContent=`${jobs.length} 个输入方向 · ${jobs.filter(x=>x.s.fit.exceptions).length} 个有反例 · ${jobs.filter(x=>!x.s.changes).length} 个无变化${local?' · '+yes+' 个已证明 · '+no+' 个未证明'+(fail?' · '+fail+' 个运行失败':'')+'　('+done+'/'+pending.length+')':' · '+pending.length+' 个网格内吻合'}`;prog.value=done};
 for(const job of jobs){
  const {r,s}=job,item=document.createElement('button');
  item.className='batchRow wide';
  item.innerHTML=`<div><b>${esc(names[r])}　/　${esc(field(D.rules[r].fields[s.axis]))}</b><br><small>输出改变 ${fmt(s.changes)} / ${fmt(s.pairs)} 对</small></div><span></span>`;
  const label=item.lastChild;
  label.textContent=!s.changes?'无变化':s.fit.exceptions?'归纳有反例':local?'等待中':'网格内吻合';
  label.className=s.fit.exceptions?'warn':'';
  job.label=label;
  item.onclick=()=>{$('sheet').close();choose(r,s.axis);if(s.fit.counter)jump(s.fit.counter,'这个反例未被候选条件排除。');$('detail').scrollIntoView({block:'start'})};
  table.append(item)
 }
 show();if(!local)return;
 for(const {r,s,label} of pending){
  if(!$('sheet').open||!table.isConnected)return;
  label.textContent='Lean 验证中…';
  try{
   const p=await requestProof(r,s.axis,s.fit.terms);
   label.textContent=p.verified?'已证明':'未证明';label.className=p.verified?'ok':'warn';if(p.verified)yes++;else no++
  }catch{label.textContent='运行失败';fail++}
  done++;show()
 }
};
// Experimental fixtures, separate from the detector. The last possible cutoff is censored.
function blindTrial(cut){
 const seq=Array.from({length:D.top},(_,i)=>+(i+1<=cut));
 const table=[...seq.map(()=>0),...seq];
 const [{axes}]=survey([table],[[2,D.top]],D.top);
 const a=axes.find(x=>x.pairs===2*(D.top-1));
 const matches=a.fit.terms.filter(p=>p[0]==='fixed'&&p[1]===a.axis);
 const found=a.changes===0?null:matches.length===1?matches[0][2]+1:NaN;
 return {found,ok:cut===D.top?found===null:found===cut,positives:a.changes}
}
$('blindRun').onclick=()=>{
 const cut=+$('cut').value,box=$('blindResult');box.hidden=false;
 if(!Number.isInteger(cut)||cut<1||cut>D.top){box.textContent='请输入 1 到 40 之间的整数。';return}
 const {found,positives}=blindTrial(cut);
 box.textContent=found===null?'未发现期限轴上的变化。在 1 到 40 个月的范围内，无法区分门槛为 40 或更高。':
  `算法定位到 ${found} → ${found+1} 个月。两组政策合计 78 对相邻期限中，有 ${positives} 对输出改变。你设定的门槛为 ${cut} 个月。`
};
$('cut').oninput=()=>$('blindResult').hidden=true;
$('blindAll').onclick=()=>{
 const res=Array.from({length:D.top},(_,i)=>blindTrial(i+1));
 $('blindResult').hidden=false;
 $('blindResult').textContent=`${res.slice(0,-1).filter(x=>x.ok).length} / 39 个可见门槛定位正确。最后一题没有跨过门槛，算法${res.at(-1).ok?'正确保留未知':'未能保留未知'}。这是同一类合成规则的对照测试，不能代表未知准则的准确率。`
};
window.labSelection=()=>{
 const r=D.rules[ri],label=field(r.fields[ax]);
 const offset=mode==='bend'&&pt[ax]>0?[-1,0,1]:[0,1];
 const facts=r.fields.map((f,k)=>field(f)+' '+(k===ax?offset:[0]).map(d=>arg(f,pt[k]+d)).join(' → '));
 const line=Blind.slice(db[ri].dims,db[ri].ys,ax,pt);
 const output=offset.map(d=>out(r,line[pt[ax]+d])).join(' → ');
 return {q:state(),title:names[ri]+' · '+label,subject:names[ri],ref:r.asc,rule:r.id,
         facts,output,axis:facts[ax]};
};
window.labReplay=q=>{
 if(!ready(q))return;
 rescan(q);setTab(0);
 history.replaceState(null,'',getLink());
 $('detail').scrollIntoView({block:'start'});
};
shuffle();rescan(loadLink());if(location.hash.startsWith('#pairs'))setTab(3);

})();
