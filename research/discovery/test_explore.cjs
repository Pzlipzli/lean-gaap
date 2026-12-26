// Optional offline browser check. Use a local installation of Playwright.
const {chromium}=require('playwright'),assert=require('node:assert/strict')
const {pathToFileURL}=require('node:url')
;(async()=>{
  const browser=await chromium.launch({headless:true,executablePath:process.env.TEST_CHROMIUM || undefined})
  try{
    const page=await browser.newPage({viewport:{width:1160,height:840}})
    const errors=[]
    page.on('pageerror',error=>errors.push(error.message))
    page.setDefaultTimeout(4000)
    await page.goto(pathToFileURL(__dirname+'/explore.html').href)
    assert.deepEqual(errors,[])
    const $=s=>page.locator(s)
    assert.deepEqual(await $('#results').evaluate(x=>JSON.parse(x.textContent)),require('./snapshot.json'))
    assert.equal(await $('.result').innerText(),'false')
    if(process.env.PREVIEW)await page.screenshot({path:process.env.PREVIEW})
    await $('[data-to="0011"]').click()
    assert.equal(await $('.result').innerText(),'true')
    for (const k of await $('#pick option').evaluateAll(nodes=>nodes.map(n=>n.value))){
      await $('#pick').selectOption(k)
      assert.ok(await $('button[data-to]').count())
    }
    await $('[data-tab="1"]').click()
    assert.match(await $('.result').innerText(),/^0 \//)
    await $('[data-req="*1*1"]').click()
    assert.match(await $('.result').innerText(),/^1 \//)
    await $('#group').selectOption('1')
    assert.match(await $('.result').innerText(),/^0 \//)
    await $('[data-tab="2"]').click()
    assert.match(await $('#num').innerText(),/300 → 0/)
    await $('[data-tab="3"]').click()
    assert.equal(await $('#rows tr').count(),100)
    await $('#filter').selectOption('unresolved')
    assert.equal(await $('#rows tr').count(),33)
    await page.setViewportSize({width:375,height:790})
    for(const tab of [0,1,2,3]){
      await $('[data-tab="'+tab+'"]').click()
      assert.equal(await page.evaluate(()=>document.documentElement.scrollWidth),375)
    }
    assert.deepEqual(errors,[])
    console.log('PASS 59 selectors, joint move, compatibility, scalar view, coverage and mobile layout.')
  }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
