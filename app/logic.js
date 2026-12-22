'use strict';
// Deterministic Chinese templates. Never turn narrative text into executable syntax.
function createEngine(schema){
 const {fields,scenes}=schema;
 const clean=s=>s.replace(/[\r\n]+/g,'。').normalize('NFKC').replace(/(?<=\d),(?=\d{3}(?!\d))/g,'').replace(/\s+/g,'');
 const amount=/-?\d+(?:\.\d+)?(?:亿|万|千)?(?:美元|人民币|元)?/g;
 function readNum(raw){
  const [,n,unit]=raw.match(/^(-?\d+(?:\.\d+)?)(亿|万|千)?/);
  const x=Number(n)*({亿:100000000,万:10000,千:1000}[unit]||1);
  if(Math.abs(x-Math.round(x))>0.00001||!Number.isSafeInteger(Math.round(x))||Math.abs(x)>1e12)return null;
  return Math.round(x)
 }
 function parse(raw,manual=''){
  const src=clean(raw);
  let errors=[],hits={},unmatched=[],reason={},seen={};
  const hold=/改供|改售|转卖|代管|开票后保管|单独标识|可自用|自用权/.test(src);
  const multiple=/保管.{0,6}(分摊|分配)|机器.{0,6}(分摊|分配)|独立保管服务|备件分摊/.test(src);
  const fee=/佣金|取得合同的增量成本|合同取得成本|受益期|简化处理/.test(src);
  const loss=/减值|未折现|账面价值|公允价值/.test(src);
  const sale=/预付|预收|收[到取款]|收入|合同负债|控制权|递延|发货|交付|履约/.test(src);
  const rights=/合同资产|应收账款|应收款项|收款权|对价权/.test(src);
  let scene=manual||(multiple?'splitSale':hold?'hold':fee?'commission':loss?'impairment':rights?'classifyRight':sale?'advance':'');
  if(!scene||!scenes[scene])return {scene:'',errors:['暂未识别到支持的业务。请使用下方示例，或选择业务类型。'],values:{},reason,unmatched};
  const keys=scenes[scene].keys;
  if(!src)errors.push('请先填写操作描述。');
  if(Number(rights)+Number(fee)+Number(loss)+Number(multiple||hold||/合同负债|预收款|确认收入/.test(src))>1)errors.push('识别到多类交易，请分开检验。');
  if(rights&&scene!=='classifyRight')errors.push('请单独核对应收款与合同资产。');
  if(scene==='classifyRight'&&/部分(?:收款|结算|支付)|未收齐|收取部分|尚未全额|未形成对价权|没有对价权/.test(src))errors.push('当前只处理整笔未收款且已产生对价权的情形。');
  if(/分期|部分履约|尚未完成履约|已履约部分|部分交付|已完成部分|按进度|跨期分摊|多项履约|按时段|时段履约|随时间|按月确认|退款|退货权|部分预[收付]|仅付|首付款|部分收款|分次交付|多笔|以旧换新|合同变更|可变对价|有融资成分|商誉|持有待售|待售资产/.test(src))errors.push('含有当前简化模型未覆盖的条件，请转人工复核。');
  if((hold&&scene!=='hold'&&!multiple)||(multiple&&scene!=='splitSale')||(fee&&scene!=='commission')||(loss&&scene!=='impairment'))errors.push('类型与描述不一致，建议使用自动识别或分开录入。');
  if(/欧元|港元|英镑|日元|人民币/.test(src)&&/美元/.test(src)||/欧元|英镑|日元|港元/.test(src))errors.push('暂不处理混合币种及其他货币。');
  if(scene==='splitSale'&&/(?:机器|备件|商品).{0,7}未.{0,3}(转移|交付)|未全额收|不构成独立|无独立保管/.test(src))errors.push('三项分摊样例的转移或保管前提不成立。');
  const set=(k,value,s)=>{
   if(!keys.includes(k))return;
   if(Object.hasOwn(seen,k)&&seen[k]!==value){
    errors.push(fields[k][0]+'出现相互冲突的表述，请修改原文。');value=null
   }
   seen[k]=value;hits[k]=value;reason[k]=s;
  };
  const usd=/美元/.test(src);
  const parts=src.split(/[，,。；;！!？?\n]|但是|不过/).filter(Boolean);
  let whole='',prepaid='';
  for(let phrase of parts){
   let q=phrase.replace(/^(?:我们|本公司|公司|企业)?(?:今年|本年|本期|当期|年末|年底)?/,'');
   const unknown=/可能|明年|下期|下月|尚待|计划于|拟于|未知|不清楚|不确定|尚不明确|不明|没有证据|未说明|未确定|资料不足|证据不足|待核|是否|无法确定|未提供|无法判断|尚不清楚/;
   let touched=false;
   function fact(k,positive,negative,topic){
    if(!keys.includes(k))return;
    if((unknown.test(q)||(k==='control'&&/预计|计划|将于|将会|假如|假设|如果|若/.test(q)))&&topic.test(q)){set(k,null,phrase);touched=true;return}
    const neg=negative.test(q),pos=positive.test(q.replace(negative,''));
    if(neg||pos){
     if(neg&&pos)errors.push(fields[k][0]+'存在矛盾，请拆分条件。');
     set(k,neg?false:true,phrase);touched=true
    }
   }
   const money=(k,context=q)=>{
    let nums=(context.replace(/\d{4}年|\d{1,2}月|\d{1,2}日/g,'').match(amount)||[]);
    if(nums.length>1){errors.push('一句里有多个金额，请用逗号分开。');return}
    if(!nums.length)return;
    if(/%|成$|约为|大约|至少|不超过|至多|以上|以下|负\s*\d|\(\d|[0-9]多万|[0-9]百|[0-9]亿万|[−–—]\d/.test(context)){errors.push('当前只接受确定的金额。');return}
    let n=readNum(nums[0]);
    if(n==null||n<0&&k!=='flows')errors.push('请用可换算成整元的非负金额，限一万亿元以内。');
    else set(k,n,phrase);
    touched=true
   };
   if(scene==='classifyRight'){
    fact('control',/控制权(?:已|已经)?转移|客户已取得.{0,6}控制权/,/控制权(?:未|尚未|没有)转移|客户尚未取得.{0,6}控制权/,/控制权/);
    fact('settled',/已(?:经)?(?:全额)?收款(?!权)|客户已(?:全额)?付款|款项已结清/,/(?:尚未|未|没有|尚无)(?:收到货款|收款(?!权)|付款)|款项未结清/,/收款(?!权)|付款|结清/);
    fact('unconditional',/(?:收款权|对价权)(?:已|已经|为)?无条件|仅需等待时间|只需等待时间|无条件收款权/,/(?:收款权|对价权)(?:仍然|仍|尚|还)?(?:附有条件|附条件|有条件|不是无条件|并非无条件)/,/收款权|对价权|条件/);
    fact('planReceivable',/(?:拟|计划|准备|打算)(?:列为|确认为|计入|列作|确认)(?:应收账款|应收款项)/,/(?:拟|计划|准备|打算)(?:列为|确认为|计入|列作|确认)合同资产/,/应收|合同资产/);
   }
   if(scene==='advance'||scene==='hold'){
    if(/未(?:全额)?(?:收到|收取|收款|付款|支付|预付)|尚未预收|没有收款|未付清|未付全款|尚未收到|没有收到|并未收到|尚未收款|尚未付款/.test(q))errors.push('本模板限已全额收款的单项交易。');
    if(/(?:预付|预收|收[到取]|已付清|已全额(?:付|支付)|收款|货款已付|全款|收了|合同负债(?:余额|为))/.test(q) && !/拟|准备|打算|计划|转为|转成|确认为|想把|想将/.test(q)){
     money('paid');prepaid=q
    }
    if(scene==='advance'){
     fact('control',/控制权(?:已经|已|完成|现已|发生了)?(?:转移|转给|转至|移交)|客户(?:已|已经)?(?:取得|获得|接管|拿到).{0,6}控制权/,/控制权(?:尚未|还没|还未|并未|没有|未曾|未|没|不)(?:发生)?(?:转移|交付|移交|转给)|客户(?:尚未|还没有|还没|未|没有|没)(?:取得|获得|接管|拿到).{0,6}控制权|控制权仍(?:归|在)(?:我方|卖方)|尚未履约|未履行履约义务|尚未履行义务|未履约|尚未开始履约/,/控制权|履约/);
    }else{
     fact('other',/(?:其他|其余|一般)(?:的)?控制权(?:条件|指标|要求)?(?:都|均|已|均已)?(?:满足|通过|成立)/,/(?:其他|其余|一般)(?:的)?控制权.{0,5}(?:未|不)(?:满足|通过|成立)/,/一般控制|其余控制|其他控制/);
     fact('reason',/(?:理由|原因)(?:具有|有|具备|具|是)?实质(?:性|成立)?|实质性(?:的)?(?:代管)?理由/,/(?:理由|原因)(?:无|不具备|不具有|没有)实质|无实质性(?:代管)?理由/,/理由|原因/);
     fact('marked',/(?:已|已经)(?:按客户)?(?:单独|独立|单独为客户)(?:标记|标识|标注)|单独标识为该客户/,/(?:尚未|未|没有)(?:单独|独立)(?:标识|标记|标注)/,/标记|标识|标注/);
     fact('ready',/可(?:以|供)?立即(?:实物|实际)?(?:交付|发货)|已(?:经)?备妥|随时可(?:以)?交付/,/(?:无法|不可|不能|未能|尚不能|不可以|还不能)立即(?:实际)?(?:交付|发货)|(?:尚未|未|没有)备妥/,/备妥|交付|发货/);
     fact('useGoods',/(?:可|可以|能|能够|有权)(?:自行使用|自用)/,/(?:不能|无权|无法|不得|不可以|不可|禁止|不能够)(?:自行使用|自用)/,/自行使用|自用/);
     fact('redirect',/(?:可|可以|能|能够|有权|允许)(?:将货物|把货物)?(?:改供|改售|转售|转给|转卖)|保留改供权/,/(?:不能|无权|无法|不得|不可以|不可|禁止|不能够)(?:将货物|把货物)?(?:改供|改售|转售|转给|转卖)|没有改供权|(?:不能|无法|不得|不可)自用(?:或|也不可|也不得)(?:改供|转给|改售)/,/改供|改售|转售|转给|转卖/);
    }
   }
   if(['advance','hold','splitSale'].includes(scene)&&/收入|结转|转销|释放|转入营收/.test(q)){
    if(/暂不确认|暂不转为|不确认|(?:全部|继续)递延|不转收入|不结转/.test(q)){set('plan',0,phrase);touched=true}
    else if(/确认|计入|转为|转成|转作|转入|转收入|结转|释放|确认为/.test(q)){
     if(/\d/.test(q)&&!(prepaid===q&&touched))money('plan');
     if(/全部|全额|一次性|全数|全转/.test(q)){whole=phrase;touched=true}
    }
   }
   if(scene==='splitSale'){
    if(/保管.*(未开始|尚未提供|未履行|未履约)/.test(q)){set('earned',0,phrase);touched=true}
    else if(/保管.*(已履约|已完成|已提供|履约金额)/.test(q))money('earned');
    else if(/分摊|分配/.test(q)){
     if(/机器|设备/.test(q))money('machine');
     else if(/备件|配件/.test(q))money('parts');
     else if(/保管|存储/.test(q))money('service');
    }
   }
   if(scene==='commission'){
    fact('incremental',/(?:只有|仅在|仅|只在)?(?:签约|签单|成交|取得合同|合同签订)(?:成功|时|后|成功后)?才(?:支付|付|发生|产生)|(?:属于|是)增量成本/,/(?:即使|即便)?(?:未签约|没签约|未成交|无论是否签约|没有签约).{0,6}(?:支付|发生|付)|不属于增量成本/,/增量|签约/);
    fact('recover',/可(?:以)?(?:全额)?收回|能收回/,/不可收回|无法收回|不能收回|收不回/,/收回/);
    fact('policy',/(?:采用|选择|适用|选用)(?:了)?(?:一年期)?简化/,/(?:没有|不|未|不再)(?:采用|选择|选用|适用)(?:一年期)?简化/,/简化/);
    fact('expense',/(?:立即|直接|一次性|全部|当期|当月|马上)(?:计入费用|费用化|列为费用)|拟费用化/,/(?:不|暂不)(?:立即|直接|一次性)?费用化|(?:拟|计划|想|准备|应|希望|进行)(?:将其)?资本化|确认为资产/,/费用化|资本化/);
    if(/受益期|摊销期/.test(q)){
     const n=q.match(/(?:受益期|摊销期)(?:限|间)?(?:为|是|共|约为)?(\d+)(?:个)?(月|年)/);
     if(n&&+n[1]*(n[2]==='年'?12:1)>1200)errors.push('受益期超过 1200 个月，请核对期限。');
     else if(n){set('months',+n[1]*(n[2]==='年'?12:1),phrase);touched=true}
     if(/(?:受益期|摊销期)(?:为|是)?一年/.test(q)){set('months',12,phrase);touched=true}
    }
   }
   if(scene==='impairment'){
    if(/账面(?:额|价值|金额)/.test(q))money('book');
    else if(/未(?:经)?折现/.test(q))money('flows');
    else if(/公允价值/.test(q))money('fair');
    else if(/不计提|不确认减值/.test(q)){set('lossPlan',0,phrase);touched=true}
    else if(/计提|减值损失|确认减值/.test(q))money('lossPlan')
   }
   if(!touched)unmatched.push(phrase)
  }
  if(whole){
   let total=scene==='splitSale'?(['machine','parts','service'].every(k=>hits[k]!=null)?hits.machine+hits.parts+hits.service:null):hits.paid;
   if(total!=null)set('plan',total,whole)
  }
  return {scene,values:Object.fromEntries(keys.map(k=>[k,hits[k]??null])),reason,errors:[...new Set(errors)],unmatched,usd}
 }
 function evaluate(scene,x){
  const report=(status,amount=null)=>({status,amount}),missing=report('missing'),outside=report('outside');
  const compare=(n,p)=>report(p==null?'missing':+p===n?'consistent':'conflict',n);
  if(scene==='classifyRight'){
   if(x.control===false||x.settled===true)return outside;
   return [x.control,x.settled,x.unconditional].includes(null)?missing:compare(+x.unconditional,x.planReceivable)
  }
  if(scene==='advance'||scene==='hold'){
   let control=x.control;
   if(scene==='hold'){
    let ts=['other','reason','marked','ready','useGoods','redirect'].map((k,i)=>x[k]==null?null:i<4?x[k]:!x[k]);
    control=ts.includes(false)?false:ts.includes(null)?null:true
   }
   return x.paid==null||control==null?missing:x.paid<=0?outside:compare(control?x.paid:0,x.plan);
  }
  if(scene==='splitSale'){
   if([x.machine,x.parts,x.service,x.earned].includes(null))return missing;
   return x.earned>x.service?outside:compare(x.machine+x.parts+x.earned,x.plan)
  }
  if(scene==='commission'){
   if(x.incremental===false||x.recover===false)return outside;
   if([x.incremental,x.recover,x.months].includes(null))return missing;
   if(x.months<1)return outside;
   return x.months<=12&&x.policy==null?missing:compare(+(x.months<=12&&x.policy),x.expense)
  }
  if(scene==='impairment'){
   return [x.book,x.flows,x.fair].includes(null)?missing:compare(x.book>x.flows?Math.max(0,x.book-x.fair):0,x.lossPlan)
  }
  throw Error('未知业务')
 }
 const leanValue=v=>v==null?'none':'(some '+(v<0?'('+v+')':v)+')';
 function render(scene,values){
  const result=evaluate(scene,values);
  return ['import Workbench','open Workbench','','def transaction : Report :=','  '+scene,...scenes[scene].keys.map(k=>'    '+leanValue(values[k])+'  -- '+k+' · '+fields[k][0]),'','#eval transaction','example : transaction = ⟨.'+result.status+', '+leanValue(result.amount)+'⟩ := by decide',''].join('\n')
 }
 return {parse,evaluate,render}
}
if(typeof module!=='undefined')module.exports=createEngine;
