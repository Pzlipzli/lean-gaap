// Verify the local archive without ever writing to the user's database.
const {chromium}=require('playwright');
const assert=require('node:assert/strict');
const path=require('node:path'),fs=require('node:fs'),os=require('node:os');
const {spawn}=require('node:child_process'),{pathToFileURL}=require('node:url');
const root=path.resolve(__dirname,'..');
const scratch=fs.mkdtempSync(path.join(os.tmpdir(),'gaap-test-'));
const env={...process.env,LEAN_GAAP_DB:path.join(scratch,'test.sqlite3')};
(async()=>{
 const server=spawn('python3',['-u','run.py','--port','0'],{env,cwd:root,stdio:['ignore','pipe','inherit']});
 let browser;
 try{
  const origin=await new Promise((resolve,reject)=>{
   let log='';
   const timer=setTimeout(()=>reject(Error('server timeout')),45000);
   server.once('exit',()=>{clearTimeout(timer);reject(Error('server stopped'))});
   server.stdout.on('data',chunk=>{
    log+=chunk;
    const url=log.match(/http:\/\/127\.0\.0\.1:\d+\//);
    if(url){clearTimeout(timer);resolve(url[0])}
   })
  });
  browser=await chromium.launch({headless:true,executablePath:process.env.CHROMIUM_PATH||undefined});
  const p=await browser.newPage({viewport:{width:1300,height:900}});p.setDefaultTimeout(6000);
  const errors=[];p.on('pageerror',e=>{console.error(e);errors.push(e.message)});
  const check=async widths=>{
   for(const width of widths){
    await p.setViewportSize({width,height:900});
    assert(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth&&
     [...document.querySelectorAll('.routes a')].every(a=>a.getBoundingClientRect().right<=innerWidth)&&
     [...document.querySelectorAll('.routes a')].length===4),'overflow at '+width+' '+p.url());
   }
  };
  const has=async(sel,s)=>assert((await p.innerText(sel)).includes(s),sel+' should contain '+s);
  const shot=async name=>p.screenshot({path:path.join(root,'.build',name+'.png')});
  const home=async()=>{
   await p.goto(origin);await p.waitForFunction(()=>document.querySelector('#archiveSource').textContent.includes('本机数据库'))
  };
  await home();
  assert.equal((await p.request.get(origin+'api/findings')).status(),403);
  await check([320,360,390,768,926,941,1011,1151,1300]);
  await p.click('.shelfOpen');await has('#shelfTotal','40 条');
  await p.selectOption('#shelfFilter','归纳有反例');await has('#shelfTotal','9 条');
  await p.click('#shelfResults [data-entry="R01_near"]');await has('.shelfStats','但输出没有改变');
  await p.click('.shelfBack');await has('#shelfTotal','9 条');
  await p.selectOption('#shelfFilter','已证明');await has('#shelfTotal','28 条');
  await p.fill('#shelfSearch','ASC 360');await p.click('#shelfResults [data-entry="R10_flows"]');
  await has('.shelfOutput','10 → 0');await has('.shelfStats','公允价值 < 账面金额');
  await shot('archive');await p.click('#shelfBody summary');await has('#shelfBody pre','theorem');
  await p.click('#shelfReplay');await p.waitForSelector('#pair');
  await has('#edge','29 → 30');await has('#pair','10 → 0');
  await p.click('#saveFinding');
  await p.fill('#findingTitle','现金流 <test> & "Q"');
  await p.fill('#findingNote','测试笔记 </textarea><img src=abc> 复核');
  await p.click('#findingForm [type=submit]');await p.waitForSelector('.savedNotice');
  await has('#shelfBody','手动记录');assert.equal(await p.locator('#shelfBody img').count(),0);
  await p.click('#editFinding');await p.fill('#findingTitle','重读减值阈值');
  await p.click('#findingForm [type=submit]');await p.waitForSelector('.savedNotice');
  await p.reload();await p.waitForSelector('.libraryPreview .manual');
  await p.click('.libraryPreview [data-entry="R08_n"]');await p.click('#shelfReplay');await has('#edge','12 → 13');
  await p.locator('.libraryPreview button[data-entry]').first().click();
  await has('#shelfBody','重读减值阈值');await p.click('#shelfReplay');await has('#edge','29 → 30');
  await check([320,360,390,768,926,941,1011,1151,1300]);
  await home();await has('.foundCount','41');
  await p.setViewportSize({width:390,height:850});await p.click('.shelfOpen');await p.selectOption('#shelfFilter','手动记录');
  await has('#shelfTotal','1 条');await p.fill('#shelfSearch','测试笔记');await p.click('#shelfResults button');
  await has('#shelfBody','重读减值阈值');await p.click('#shelfReplay');await p.waitForSelector('#edge');await has('#edge','29 → 30');
  await p.click('.shelfOpen');await shot('archiveMobile');await p.keyboard.press('Escape');
  await p.goto(pathToFileURL(path.join(root,'lab.html')).href);await p.click('.shelfOpen');
  await has('#archiveSource','离线快照');await has('#shelfTotal','40 条');await p.keyboard.press('Escape');
  await p.click('#saveFinding');await has('#shelfBody','启动发现实验室');
  assert(!fs.readFileSync(path.join(root,'index.html'),'utf8').includes('重读减值阈值'));
  assert.deepEqual(errors,[]);console.log('PASS SQLite save/edit/reload, escaped notes, filters, cross-page replay, offline privacy, mobile & desktop');
 }finally{
  if(browser)await browser.close();
  if(server.exitCode===null){server.kill('SIGINT');await new Promise(resolve=>server.once('exit',resolve))}
  fs.rmSync(scratch,{recursive:true,force:true})
 }
})().catch(e=>{console.error(e);process.exitCode=1});
