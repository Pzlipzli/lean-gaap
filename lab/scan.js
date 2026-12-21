'use strict';
// The detector takes only axis lengths and row-major outputs. No names, guesses,
// source code, reference thresholds, expected direction, or policy information.
const Blind = (() => {
 function strides(dims) {
  let k=1;
  return dims.map((_,i)=>i).reverse().map(i=>{const w=k;k*=dims[i];return w}).reverse()
 }
 const at=(xs,w)=>xs.reduce((s,x,i)=>s+x*w[i],0);
 const coords=(id,w,dims)=>w.map((v,i)=>Math.floor(id/v)%dims[i]);
 function slice(dims,values,axis,xs){
  const w=strides(dims),base=at(xs,w)-xs[axis]*w[axis];
  return Array.from({length:dims[axis]},(_,j)=>values[base+j*w[axis]])
 }
 function scan(dims,values) {
  if(!dims.length||dims.some(n=>!Number.isSafeInteger(n)||n<2)||
   dims.reduce((a,b)=>a*b,1)!==values.length||!values.every(Number.isSafeInteger))throw Error('数据形状或精度不符');
  const w=strides(dims);
  return dims.map((size,axis)=>{
   const step=w[axis],block=step*size;
   let pairs=0,changes=0,turns=0,peak=-1,best=0;
   for(let base=0;base<values.length;base+=block)for(let off=0;off<step;off++){
    let prev=0;
    for(let j=0,id=base+off;j<size-1;j++,id+=step){
     const d=values[id+step]-values[id];
     pairs++; if(d!==0)changes++;
     if(j>0&&prev!==d)turns++;
     if(Math.abs(d)>peak){peak=Math.abs(d);best=id}
     prev=d;
    }
   }
   return {axis,pairs,changes,turns,peak,point:coords(best,w,dims)}
  })
 }
 // Learn necessary conditions from the intersection of positive examples.
 // The grammar uses coordinates, order and adjacency only. Remove conditions
 // that do not eliminate any further negative examples. No extrapolation.
 function holds(p,x){
  const [op,i,j]=p;
  if(op==='fixed')return x[i]===j;
  if(op==='same')return x[i]===x[j];
  if(op==='next')return x[i]+1===x[j];
  return x[i]<x[j]
 }
 function candidates(x,dims){
  const out=[];
  x.forEach((n,i)=>{
   out.push(['fixed',i,n]);
   x.forEach((m,j)=>{
    if(dims[i]!==dims[j])return;
    if(n===m&&i<j)out.push(['same',i,j]);
    if(n<m)out.push(['less',i,j]);
    if(n+1===m)out.push(['next',i,j])
   })
  });
  return out
 }
 function infer(dims,ys,axis,mode='change'){
  const w=strides(dims),s=w[axis],neg=[];
  let keep=null,positives=0,witness=null;
  for(let id=0;id<ys.length;id++){
   const j=Math.floor(id/s)%dims[axis];
   if(j===dims[axis]-1||(mode==='bend'&&j===0))continue;
   const x=coords(id,w,dims),delta=ys[id+s]-ys[id];
   const hit=mode==='change'?delta!==0:delta!==ys[id]-ys[id-s];
   if(hit){
    positives++;
    if(!keep){keep=candidates(x,dims);witness=x}
    else if(keep.length)keep=keep.filter(p=>holds(p,x))
   }else neg.push(x)
  }
  if(!positives)return {terms:[],positives,total:neg.length,witness:null,exceptions:0,proofs:[]};
  const misses=ps=>neg.filter(x=>ps.every(p=>holds(p,x)));
  const rest=misses(keep);
  for(let i=0;i<keep.length;){
   const next=keep.filter((_,k)=>k!==i);
   if(misses(next).length===rest.length)keep=next;
   else i++;
  }
  const proofs=keep.map((p,i)=>neg.find(x=>!holds(p,x)&&keep.every((q,j)=>j===i||holds(q,x))));
  return {terms:keep,positives,total:positives+neg.length,exceptions:rest.length,
          counter:rest[0]||null,witness,proofs}
 }
 return {scan,infer,holds,slice,strides,at,coords}
})();
if(typeof module!=='undefined')module.exports=Blind;

// Apply the same detector to every axis. Cropping is independent of the results.
function survey(tables,shapes,cap){
 return tables.map((raw,r)=>{
  const full=shapes[r],dims=full.map(n=>Math.min(cap,n)),w=Blind.strides(full),z=Blind.strides(dims);
  const size=dims[0]*z[0];
  const ys=size===raw.length?raw:Array.from({length:size},(_,k)=>raw[Blind.at(Blind.coords(k,z,dims),w)]);
  const axes=Blind.scan(dims,ys);
  for(const a of axes)a.fit=Blind.infer(dims,ys,a.axis);
  return {dims,ys,axes}
 })
}
if(typeof module!=='undefined')module.exports.survey=survey;
