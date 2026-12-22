'use strict';
const assert=require('node:assert/strict');
const fs=require('node:fs'),path=require('node:path');
const {spawnSync}=require('node:child_process');
const schema=require('../data/schema.json');
const engine=require('../app/logic.js')(schema);
const root=path.join(__dirname,'..');
const html=fs.readFileSync(path.join(root,'index.html'),'utf8');
const bundle=JSON.parse(html.split('id="bundle">')[1].split('</script>')[0]);
const {advance,hold,splitSale,commission,impairment}=schema.scenes;
let count=0;
const check=(text,status,amount=null)=>{
 const x=engine.parse(text);
 if(status==='reject')assert(x.errors.length,text);
 else{
  assert.deepEqual(x.errors,[],text);
  assert.deepEqual(engine.evaluate(x.scene,x.values),{status,amount},text);
 }
 count++;return x
};
const defaults={classifyRight:['conflict',0],advance:['conflict',0],hold:['conflict',0],splitSale:['conflict',1000000],commission:['conflict',0],impairment:['consistent',3000000]};
function lean(code,expected){
 const r=spawnSync(process.env.LEAN||'lean',['-DwarningAsError=true','--stdin'],{input:code,encoding:'utf8',cwd:root});
 if(r.error)throw r.error;
 if(expected)assert.equal(r.status,0,r.stdout+r.stderr);
 else assert(r.status!==0&&r.stdout.includes('decide'),r.stdout+r.stderr)
}
for(const [id,s] of Object.entries(schema.scenes)){
 const x=check(s.sample,...defaults[id]);
 assert.equal(x.scene,id);
 const code=engine.render(id,x.values);
 assert.equal(code,fs.readFileSync(path.join(root,'Cases',id+'.lean'),'utf8'));
 if(process.argv.includes('--lean')){
  const portable=bundle.portable+code.replace('import Workbench\n','');
  lean(portable,true);
  if(id==='advance')lean(portable.replace('⟨.conflict,','⟨.consistent,'),false);
 }
}
check(advance.alts[0],'consistent',1200000);
check(advance.alts[1],'missing');
check(advance.sample.replace('尚未转移','预计转移'),'missing');
check(advance.sample.replace('尚未转移','是否已转移尚不确定'),'missing');
check('客户全额预付1,200,000元\n控制权已转移\n拟确认收入120万元','consistent',1200000);
check('客户全额预付1.2亿元，控制权尚未转移，拟暂不确认收入。','consistent',0);
check(advance.sample+'控制权已经转移。','reject');
check(advance.sample+'另有退款。','reject');
check(advance.sample.replace('120万','-120万'),'reject');
check(advance.sample.replace('120万元','0.32元'),'reject');
check(advance.sample.replace('120万元','120万美元').replace('120万元','120万人民币'),'reject');
check('客户部分预付20万，拟确认收入20万。','reject');
check('净利润大幅上升，经营现金流为负。','reject');
check(hold.sample.replace('可以改供','不能改供'),'consistent',900000);
check(hold.sample.replace('可以改供其他客户','能否改供未知'),'missing');
check(hold.sample.replace('货物已单独标识','是否单独标识不明确'),'conflict',0);
check(splitSale.sample.replace('保管尚未开始','保管已完成30万元'),'outside');
check(commission.sample.replace('13个月','12个月'),'consistent',1);
check(commission.sample.replace('13个月','12个月').replace('采用简化处理','是否采用简化处理未知'),'missing');
check(commission.sample.replace('预计可收回','不可收回'),'outside');
check(impairment.sample.replace('999万','1000万'),'conflict',0);
check(impairment.sample.replace('999万','-5万'),'consistent',3000000);
const right=schema.scenes.classifyRight;
check(right.alts[0],'consistent',1);
check(right.alts[1],'missing');
check(right.sample.replace('尚未收款','已全额收款'),'outside');
check(right.sample.replace('应收账款','合同资产'),'consistent',0);
check(right.sample.replace('尚未收款','部分收款'),'reject');
check(right.sample.replace('尚未收款','收款状态未知'),'missing');
console.log('PASS', count, 'Chinese inputs and 6 matching Lean fixtures',process.argv.includes('--lean')?'including 6 portable compilations and a rejected false assertion':'');
