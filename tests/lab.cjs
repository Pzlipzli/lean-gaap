'use strict';
const assert=require('node:assert/strict');
const fs=require('node:fs');
const {execFileSync}=require('node:child_process');
const B=require('../lab/scan.js');
const root=__dirname+'/..';
const D=JSON.parse(fs.readFileSync(root+'/lab.html','utf8').split('id="dataset">')[1].split('</script>')[0]);
const sizes=D.rules.map(r=>r.fields.map(f=>f.type==='Bool'?2:D.top));
const grid=B.survey(D.tables,sizes,D.top);
let checked=0,claims=0;
for(const {dims,ys,axes} of grid){
 const w=B.strides(dims);
 for(const {axis,fit} of axes){
  const s=w[axis];
  const accepts=x=>fit.terms.every(t=>B.holds(t,x));
  let hits=0,exceptions=0;
  for(let row=0;row<ys.length;row++){
    const x=B.coords(row,w,dims);
    if(x[axis]===dims[axis]-1)continue;
    checked++;
    if(ys[row]!==ys[row+s]){hits++;assert(accepts(x))}
    else if(accepts(x))exceptions++
  }
  assert.equal(hits,fit.positives);
  assert.equal(exceptions,fit.exceptions);
  if(!exceptions)claims++;
  fit.proofs.forEach((p,i)=>{
    assert(p&&!accepts(p));
    assert(fit.terms.every((t,k)=>i===k||B.holds(t,p)));
    const start=B.at(p,w);
    assert.equal(ys[start],ys[start+s]);
  })
 }
}
assert.equal(checked,374762);assert.equal(claims,24);
console.log('PASS',checked,'pairs,',claims,'exact fits, all dropped-term counterexamples');
// Mutation fixture, deliberately outside the scanner. Replace the existing literal
// and swap arguments and/or complement the response without passing the key.
const code=D.rules.find(r=>r.name==='expenseNow').code;
let src='import Lean\n'+fs.readFileSync(root+'/lab/walk.lean','utf8')+'\n';
const fixtures=[];
for(let k=1;k<=D.top;k++){
 const name='sim'+k;
 const def=code.replace('expenseNow',name).replace(/≤ \d+/, '≤ '+k);
 const flip=k%2===0, invert=k%3===0;
 const one=flip?'(n : Int) (b : Bool)':'(b : Bool) (n : Int)';
 src+=def+'\n#eval Walk.emit '+D.top+' (fun '+one+' => '+(invert?'!':'')+'('+name+' b n))\n';
 fixtures.push({k,flip});
}
const raw=execFileSync(process.env.LEAN||'lean',['-DwarningAsError=true','--stdin'],{input:src,cwd:root,encoding:'utf8'});
const lines=raw.trim().split('\n').map(x=>JSON.parse(x));
assert.equal(lines.length,fixtures.length);
fixtures.forEach(({k,flip},i)=>{
 const dims=flip?[D.top,2]:[2,D.top];
 const [{axes}]=B.survey([lines[i]],[dims],D.top);
 const a=axes[dims.indexOf(D.top)];
 if(k===D.top)assert.equal(a.changes,0);
 else{
   assert.equal(a.changes,1);assert.equal(a.fit.exceptions,0);
   assert.equal(a.fit.terms.find(([op,i])=>op==='fixed'&&i===a.axis)[2]+1,k);
 }
});
assert.equal(B.scan([5],[3,5,7,9,11])[0].turns,0);
assert.equal(B.scan([5],[3,3,3,3,3])[0].changes,0);
assert.equal(B.scan([6],[2,2,4,2,2,3])[0].turns,4);
console.log('PASS independent Lean mutations, 39 visible cutoffs, one censored case, linear and constant controls');
