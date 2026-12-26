// Spoilers. Compares timings for the closing movement: when each part is a tenth, half and nine tenths of the way round.
// usage: node scripts/pose/timing.mjs
import {run,POSE,TIMING} from './hand.mjs';import os from 'os';os.setPriority(os.constants.priority.PRIORITY_LOW);
const nap=new Int32Array(new SharedArrayBuffer(4));
const P=POSE;
const ss=(a,b,x)=>{x=Math.min(1,Math.max(0,(x-a)/(b-a)));return x*x*(3-2*x)},slow=(t,f,l)=>.5-.5*Math.cos(Math.PI*Math.min(1,Math.max(0,(t-f)/l)));
const when=(g,v)=>{for(let t=0;t<30;t+=.05)if(g(t)>=v)return t;return 30};
const th=(S)=>t=>.55*ss(0,.77,slow(t,S.ts,S.td))+.45*ss(.38,1,slow(t,S.ts,S.td));
const fi=(S,i)=>t=>{const c=slow(t,S.fs[i],S.fd);return .4*ss(0,.8,c)+.37*ss(.12,.95,c)+.23*ss(.2,1,c)};
const rows=[];const show=S=>{const a=run(P,S,30);const T=[.1,.5,.9].map(v=>when(th(S),v).toFixed(1));const F=[3,0].map(i=>[.1,.5,.9].map(v=>when(fi(S,i),v).toFixed(1)));return `thumb ${T}  first finger ${F[0]}  last ${F[1]}  overlap ${a.worst.toFixed(1)} ruin ${a.ru.toFixed(1)}`};
console.log("now",show(TIMING));
for(const fd of [13,14])for(const lead of [0,.4,.8])for(const st of [.35,.6])for(const td of [9.5,10.5,11.5,12.5,13.5]){
 const S={ts:0,td,fs:[3,2,1,0].map(k=>lead+k*st),fd};S.len=Math.max(td,S.fs[0]+fd);const t=Date.now();console.log(`fd ${fd} lead ${lead} stagger ${st} td ${td}:`,show(S));Atomics.wait(nap,0,0,Date.now()-t+1)}
