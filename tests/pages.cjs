// Test the actual static paths in an isolated browser. Set PAGES_URL for a live check.
const {chromium}=require('playwright');
const assert=require('node:assert/strict'),path=require('node:path');
const root=path.resolve(__dirname,'..');
const base=process.env.PAGES_URL||'https://example.test/lean-gaap/';
(async()=>{
 const browser=await chromium.launch({headless:true,executablePath:process.env.CHROMIUM_PATH||undefined});
 try{
  const p=await browser.newPage({viewport:{width:1300,height:900}});
  const errors=[];p.setDefaultTimeout(9000);p.setDefaultNavigationTimeout(30000);
  p.on('pageerror',e=>errors.push(e.message));
  await p.route('**/*',route=>{
   const url=route.request().url().split('#')[0];
   const file=url.slice(base.length)||'index.html';
   if(!url.startsWith(base)||!['index.html','lab.html','docs/review.html'].includes(file)){
    if(!url.endsWith('/favicon.ico'))errors.push('unexpected request '+url);
    return route.abort()
   }
   if(process.env.PAGES_URL)return route.continue();
   return route.fulfill({path:path.join(root,file),contentType:'text/html; charset=utf-8'})
  });
  // On the live site the DOM can appear before the embedded Lean tables finish loading.
  const has=async(sel,txt)=>{
   await p.locator(sel).filter({hasText:txt}).first().waitFor({state:'attached'});
   assert((await p.innerText(sel)).includes(txt),sel+' missing '+txt)
  };
  const page=await p.goto(base);
  assert.equal(page.status(),200);await has('.routes','发现实验室');
  assert.equal(await p.getAttribute('meta[name=engine]','content'),'standalone');
  await p.click('nav a[href="lab.html"]');await has('#totals','374,762');
  await p.click('.shelfOpen');await has('#shelfTotal','33 条');await has('#archiveSource','公开扫描');
  await p.click('#shelfResults [data-entry="R10_flows"]');await has('.shelfStats','公允价值 < 账面金额');
  await p.click('#shelfReplay');await has('#pair','10 → 0');
  await p.click('#saveFinding');await p.fill('#findingTitle','访客试验 <em>检查</em>');
  await p.fill('#findingNote','只在当前浏览器保存');
  await p.click('#findingForm [type=submit]');await p.waitForSelector('.savedNotice');await has('.savedNotice','此浏览器');
  await p.reload();await p.waitForSelector('.libraryPreview .manual');await has('.foundCount','34');
  await p.click('nav a[href="index.html"]');await p.waitForSelector('.libraryPreview .manual');
  await p.setViewportSize({width:390,height:850});await p.click('.shelfOpen');await p.selectOption('#shelfFilter','手动记录');
  await has('#shelfTotal','1 条');await p.click('#shelfResults button');await has('#shelfBody','<em>检查</em>');
  await p.click('#editFinding');await p.fill('#findingTitle','访客复核');
  await p.click('#findingForm [type=submit]');await p.waitForSelector('.savedNotice');
  await p.click('#shelfReplay');await has('#edge','29 → 30');
  await p.click('.shelfOpen');await has('#shelfResults','访客复核');await has('#shelfTotal','34 条');
  assert.deepEqual(errors,[]);
  console.log('PASS static demo, both routes, proof archive, private browser notes, cross-page replay, no API calls',base)
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
