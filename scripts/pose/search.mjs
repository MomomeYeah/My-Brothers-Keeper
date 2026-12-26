// Spoilers. Looks for a pose in which the west ridge touches nothing as the others close over it.
// usage: node scripts/pose/search.mjs [seconds, 55 if left out]
// Keep it to one copy at a time: it runs at low priority, with pauses, on purpose.
import {run,thumb,pts} from './hand.mjs';import os from 'os';os.setPriority(os.constants.priority.PRIORITY_LOW);
const nap=new Int32Array(new SharedArrayBuffer(4));let seed=7919;const R=()=>{seed=(seed*1664525+1013904223)%4294967296;return seed/4294967296};const U=(a,b)=>a+(b-a)*R();
const house=P=>{let d=0;for(let k=0;k<=10;k++)for(const s of thumb(P,k/10))for(const q of pts(s)){const e=Math.min(5-Math.abs(q[0]+80),4.5-Math.abs(q[2]-34),q[1]-5,18-q[1]);if(e>0)d=Math.max(d,e)}return d};
let n=0;const score=(P,S)=>{n++;const t0=Date.now();const a=run(P,S,12);let c=a.worst+a.ru*1.5+house(P)*1.5;
 const [m,t]=thumb(P,1),Q=[...pts(m),...pts(t)];const low=Math.min(...pts(t).map(q=>q[1])),south=Math.max(...Q.map(q=>q[2]));
 c+=Math.max(0,16-low)*.4+Math.max(0,south-52)*.4+Math.max(0,55-Math.max(...Q.map(q=>q[1])))*.15+Math.max(0,45-P.bend)*.1+Math.hypot(P.pos[0]+88,P.pos[2]-20)*.03;
 Atomics.wait(nap,0,0,Math.max(1,Date.now()-t0));return c};
const mut=(P,k)=>({pos:[P.pos[0]+U(-6,6)*k,7,P.pos[2]+U(-8,8)*k],out:P.out.map(x=>x+U(-.3,.3)*k),face:P.face.map(x=>x+U(-.3,.3)*k),bend:Math.min(88,Math.max(35,P.bend+U(-15,15)*k)),u1:Math.min(1,Math.max(.6,P.u1+U(-.15,.15)*k)),t0:Math.min(.5,Math.max(0,P.t0+U(-.15,.15)*k))});
const S0={len:18,ts:0,td:9.5,fs:[3,2.4,1.6,.8],fd:15};const best=[];const end=Date.now()+1000*(+process.argv[2]||55);
while(Date.now()<end){let c=99,P;for(let i=0;i<12;i++){const Q={pos:[U(-94,-78),7,U(0,30)],out:[U(.3,.9),U(.35,.9),U(-.6,.2)],face:[U(.3,1),U(-.5,.3),U(-.8,.3)],bend:U(40,85),u1:.8,t0:.15};const d=score(Q,S0);if(d<c){c=d;P=Q}}
 for(let i=0,k=1;i<200&&Date.now()<end;i++,k*=.983){const Q=mut(P,k);const d=score(Q,S0);if(d<c){c=d;P=Q}}best.push([c,P])}
best.sort((a,b)=>a[0]-b[0]);const f=x=>Array.isArray(x)?x.map(y=>+y.toFixed(2)):+x.toFixed(2);console.log(n,"tries");
for(const[c,P]of best.slice(0,4)){const a=run(P,S0,40);const Q=thumb(P,1);console.log(c.toFixed(2),"overlap",a.worst.toFixed(2),"ruin",a.ru.toFixed(2),"house",house(P).toFixed(2),"tip low",Math.min(...pts(Q[1]).map(q=>q[1])).toFixed(0),"top",Math.max(...Q.flatMap(pts).map(q=>q[1])).toFixed(0),"east",Math.max(...pts(Q[1]).map(q=>q[0])).toFixed(0),JSON.stringify(Object.fromEntries(Object.entries(P).map(([k,v])=>[k,f(v)]))))}
