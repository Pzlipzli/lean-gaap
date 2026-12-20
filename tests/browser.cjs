const {chromium}=require('playwright');
const {pathToFileURL}=require('node:url'),fs=require('node:fs'),assert=require('node:assert/strict');
const root=__dirname+'/..',data=require('../data/schema.json');
const base=process.env.APP_URL||'http://127.0.0.1:8796';
(async()=>{
const browser=await chromium.launch({headless:true,executablePath:process.env.CHROMIUM_PATH||undefined});
try{
 const page=await browser.newPage({viewport:{width:1420,height:1040}});
 page.setDefaultTimeout(6000);
 const errors=[];page.on('pageerror',e=>{errors.push(e.message);console.error(e.message)});
 page.on('request',r=>{if(!r.url().startsWith(base)&&!r.url().startsWith('file:'))errors.push(r.url())});
 const act=a=>page.locator('[data-act="'+a+'"]:visible').first().click();
 const expected=async(s,t)=>{assert((await page.locator(s).innerText()).includes(t),'missing '+t+' in '+s)};
 const shot=n=>page.screenshot({path:root+'/docs/'+n+'.png',fullPage:true});
 const check=async()=>assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'page overflow');
 const run=async(save=false)=>{
   const done=page.waitForResponse(res=>res.url()===base+'/api/check');
   await act(save?'commit':'run');const response=await done;
   if(!response.ok())throw Error(await response.text());
   await page.locator('#runlog pre').waitFor();await expected('#proofTag','Lean 已验证');
   return await response.json()
 };
 await page.goto(base+'/');
 await expected('#env','本地 Lean');await check();await expected('#outcome','模型冲突');await run();await shot('preview');
 await page.fill('#search','deferred revenue');await page.keyboard.press('Enter');await expected('#term','合同负债');
 await act('rule:6');await expected('#sheetB','def liability');await act('close');
 await page.fill('#search','经营现金流');await page.keyboard.press('Enter');await expected('#term','暂未关联');
 await page.fill('#search','service cost');await expected('#results','多个同名');await act('cancel');
 await page.fill('#search','606-10-55-83');await expected('#results','代管');await act('cancel');
 for(const [n,c] of Object.entries(data.scenes)){
  await act('load:'+n);await expected('#code',n);const r=await run();
  assert(r.log.includes(n==='impairment'?'consistent':'conflict'),r.log);
 }
 await page.fill('#text','收到客户预付款56万元，尚未发货，拟确认收入56万元。');assert(!await page.locator('#code').count());await act('parse');await expected('#outcome','不足');await run();
 await page.selectOption('#f-control','true');await expected('#proofTag','尚未编译');await expected('#outcome','与模型一致');
 const r=await run(true);assert.equal(fs.readFileSync(root+'/'+r.saved,'utf8'),r.code);
 await page.fill('#text','控制权已转移，但控制权未转移。客户预付100万元，拟确认收入100万元。');await act('parse');await expected('#work','冲突');assert(!await page.locator('#code').count());
 await page.fill('#text','想用期权对冲风险');await act('parse');await expected('#work','未识别');
 await act('load:advance');await act('explain');await expected('#sheetB','by decide');await act('close');
 await page.goto(pathToFileURL(root+'/index.html').href);await expected('#env','离线预览');await act('online');await expected('#sheetB','live.lean-lang.org');await act('close');
 for(const width of [390,768,1152]){await page.setViewportSize({width,height:855});await check();for(const k of Object.keys(data.scenes)){await act('load:'+k);await check()}}
 assert.deepEqual(errors,[]);console.log('PASS desktop, mobile, search, five compiled scenarios, edits, unknowns, conflicts, export modes, project save')
}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
