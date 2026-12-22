const {chromium}=require('playwright'),assert=require('node:assert/strict');
const base=process.env.APP_URL||'http://127.0.0.1:8796',root=__dirname+'/..';
(async()=>{
 const browser=await chromium.launch({headless:true,executablePath:process.env.CHROMIUM_PATH||undefined});
 try{
  const p=await browser.newPage({viewport:{width:1366,height:910}});
  const errors=[];p.setDefaultTimeout(7500);
  p.on('pageerror',e=>{console.log(e.message);errors.push(e.message)});
  p.on('request',r=>{if(!r.url().startsWith(base+'/'))errors.push(r.url())});
  const has=async(s,t)=>p.locator(s).filter({hasText:t}).first().waitFor({state:'attached'});
  const shot=async name=>p.screenshot({path:root+'/.build/'+name+'.png'});
  const nav=async name=>p.click('.routes a[href="'+name+'.html"]');
  const screen=async name=>{
   await shot(name);
   for(const width of [320,375,390,540,700,820,930,945,1020,1055,1128,1131,1151,1251,1366]){
    await p.setViewportSize({width,height:width<500?850:910});
    if(width===390)await shot(name+'Phone');
    const [w,n,total,overlap]=await p.evaluate(()=>{
     const a=[...document.querySelectorAll('.routes a')];
     return [document.documentElement.scrollWidth,document.querySelectorAll('.routes [aria-current]').length,a.length,a.some(e=>e.scrollWidth>e.clientWidth+1)]
    });
    assert(w<=width&&n===1&&total===4&&!overlap,JSON.stringify({name,width,w,n,total,overlap}))
   }
  };
  await p.goto(base+'/dictionary.html');
  await has('#entry','合同负债');await screen('dictionary');
  await p.fill('#lookup','S26');await has('#entry','非增量合同取得成本');
  const file=p.waitForEvent('download');await p.click('#exportList');
  const exported=JSON.parse(require('node:fs').readFileSync(await (await file).path(),'utf-8'));
  assert(exported.rows.some(r=>r.id==='S26'&&r.rules.includes('R13')));
  await p.fill('#lookup','service cost');await has('#entry','同一检索词');await has('#entry','G169');
  await p.selectOption('#filter','variant');await p.fill('#lookup','');await has('#resultCount','10 项');
  await p.click('#resetList');await p.fill('#lookup','deferred revenue');await has('#entry','G023');
  await p.click('#entry a[href="rules.html#R06"]');await has('#entry','def liability');
  await has('#overview','23,898 个索引段落');await screen('rules');
  await p.selectOption('#filter','pending');await has('#entry','待转写段落');await p.fill('#lookup','606-10-32-3');await has('#entry','606-10-32-3');
  await p.click('#resetList');await p.selectOption('#filter','research');await has('#resultCount','100 项');
  await p.fill('#lookup','606-10-25-18B');await has('#entry','def shippingAccrual');
  await p.click('#resetList');
  await p.fill('#lookup','606-10-25-30');await has('#entry','def pointOK');
  await p.fill('#lookup','R11');await has('#entry','def contractAsset');
  await p.click('#entry a[href="lab.html#rule=R11"]');await has('#ref','R11');await screen('boundaries');
  await p.click('#pairsTab');await has('#pairStats','6 对');await screen('cross');
  await has('#pairResult','不会同时成立');
  await p.click('#verifyPair');await has('#pairStatus','已验证互斥命题');
  await p.check('#splitFact');await has('#pairNumbers','5 组同时成立');
  await p.click('#verifyPair');await has('#pairStatus','已验证同时成立的示例');
  await p.click('#scanPairs');await has('#pairNumbers','0 组同时成立');
  await p.click('[data-pair="3"]');await has('#pairResult','符合并存假设');await has('#pairOut','应收款项');
  await nav('rules');await p.fill('#lookup','R10');await p.click('#entry a[href="index.html#scene=impairment"]');
  await has('#code','impairment');await screen('operation');
  await p.click('[data-act="run"]');await has('#proofTag','Lean 已验证');
  await nav('rules');await p.fill('#lookup','R11');
  await p.click('#entry a[href="lab.html#pairs=R11-R12"]');await has('#pairTitle','合同资产与应收款项');await has('#splitLabel','无条件收款权');
  await p.check('#splitFact');await has('#pairNumbers','1 组同时成立');
  await p.click('#verifyPair');await has('#pairStatus','已验证同时成立的示例');
  await nav('rules');await p.fill('#lookup','R12');await p.click('#entry a[href="index.html#scene=classifyRight"]');
  await has('#code','classifyRight');await has('#outcome','与模型冲突');
  await p.click('[data-act="run"]');await has('#proofTag','Lean 已验证');
  await p.selectOption('#f-unconditional','true');await has('#outcome','与模型一致');
  await p.click('[data-act="run"]');await has('#proofTag','Lean 已验证');
  await nav('dictionary');await p.click('#why');await has('#sheetB','446');
  assert.deepEqual(errors,[]);console.log('PASS four modules, responsive widths, glossary disambiguation, ASC index, links, transactions, overlap, mutation, Lean')
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
