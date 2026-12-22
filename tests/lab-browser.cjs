const {chromium}=require('playwright');
const assert=require('node:assert/strict');
const root=__dirname+'/..',origin=process.env.APP_URL||'http://127.0.0.1:8796';
const fs=require('node:fs'),{pathToFileURL}=require('node:url');
const {execFileSync}=require('node:child_process');
(async()=>{
 const browser=await chromium.launch({headless:true,executablePath:process.env.CHROMIUM_PATH||undefined});
 try{
  const p=await browser.newPage({viewport:{width:1300,height:950}});p.setDefaultTimeout(5000);
  const err=[];p.on('pageerror',e=>{console.log(e.message);err.push(e.message)});
  p.on('request',r=>{if(!r.url().startsWith(origin+'/')&&!r.url().startsWith('file:'))err.push(r.url())});
  const expect=async(s,t)=>assert((await p.innerText(s)).includes(t),'missing '+t+' in '+s);
  const check=async()=>assert(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'page overflow');
  const shot=async name=>p.screenshot({path:root+'/.build/'+name+'.png',fullPage:true});
  const btn=async t=>p.getByRole('button',{name:t,exact:true}).click();
  await p.goto(origin);await p.click('nav a[href="lab.html"]');await p.waitForSelector('.rule');
  await check();await expect('#totals','374,782');await shot('lab');
  await p.click('#batch');
  await p.waitForFunction(()=>document.getElementById('progress').position===1,undefined,{timeout:60000});
  await expect('#counts','28 个已证明');await expect('#counts','3 个未证明');await expect('#counts','9 个有反例');
  await p.click('#close');
  await p.click('[data-rule="9"]');await p.selectOption('#axis','1');
  await expect('#terms','+ 1');await p.locator('#terms button').first().click();await expect('#message','反例');
  await btn('用 Lean 试证一般规律');await p.waitForSelector('#copyCode');await expect('#sheetB','已通过 Lean');await p.click('#close');
  await p.click('[data-rule="7"]');await expect('#terms','12');
  await btn('用 Lean 试证一般规律');await p.waitForSelector('#copyCode');await expect('#sheetB','已通过 Lean');await p.click('#close');
  await p.selectOption('#cap','8');await expect('#finding','没有命中');await p.selectOption('#cap','40');
  await p.click('#highest');await expect('#edge','12 → 13');await p.selectOption('#f0','0');await expect('#message','相同');
  await btn('假设需核实');await p.click('#reviewTab');await expect('#reviewList','假设需核实');await btn('复现');await expect('#message','相同');
  for(let i=0;i<13;i++){
   await p.click('[data-rule="'+i+'"]');
   await p.click('#evidence');
   const code=await p.locator('#sheetB pre').innerText();
   execFileSync(process.env.LEAN||'lean',['--stdin'],{cwd:root,input:code,encoding:'utf8'});
   await p.click('#close')
  }
  await p.click('[data-rule="9"]');await p.setViewportSize({width:390,height:850});await check();await shot('labMobile');
  await p.selectOption('#target','bend');await expect('#finding','满足目标');
  await btn('我来出题');await check();
  await p.fill('#cut','26');await p.click('#blindRun');await expect('#blindResult','26 → 27');
  await p.fill('#cut','40');await p.click('#blindRun');await expect('#blindResult','无法区分');
  await p.click('#blindAll');await expect('#blindResult','39 / 39');await expect('#blindResult','正确保留未知');
  await p.fill('#series','5,6,7,8,31,32,33,34');await p.click('#testSeries');await expect('#answer','4→5');
  await p.click('#flat');await expect('#answer','全部输出相同');
  await p.click('#linear');await expect('#answer','每步增量相同');
  await p.fill('#series','3,2,abc,1');await p.click('#testSeries');await expect('#invalid','请输入');
  await p.goto(pathToFileURL(root+'/lab.html').href);await check();await expect('#totals','374,782');
  assert.deepEqual(err,[]);console.log('PASS explorer, mutations, pattern challenge, browser-local reviews, 13 Lean slice compilations, two general proofs, offline & mobile');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
