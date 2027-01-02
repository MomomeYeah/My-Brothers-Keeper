// The boom of a block slotting home. Usage: node prototypes/gen_dock.mjs prototypes/audio/dock.wav
// The older boom is nearly all below 40 Hz, which most speakers can't play. This one has a hard clang, a punch at 60 to 200 Hz, and a long tail.
import fs from 'fs';
const R=44100,T=2*Math.PI,L=6.5,N=Math.round(R*L),dry=new Float32Array(N);
let seed=11;const rnd=()=>{seed=(seed*1664525+1013904223)>>>0;return seed/2147483648-1};
let a=0,b=0;
for(let i=0;i<N;i++){const t=i/R,n=rnd();
 a+=(1-Math.exp(-T*(180+3200*Math.exp(-t*16))/R))*(n-a);                                    // the blow
 b+=(1-Math.exp(-T*170/R))*(n-b);                                                           // rubble after it
 const punch=Math.sin(T*(58*t+105*(1-Math.exp(-t*13))/13))*Math.exp(-t*3.2)*1.5;
 const low=(Math.sin(T*55*t)+.7*Math.sin(T*82.5*t+1)+.5*Math.sin(T*110.6*t+2))*Math.exp(-t*1.15)*.55*Math.min(1,t*30);
 const ring=[[131,1,1.5],[197,.8,1.9],[283,.7,2.4],[419,.5,3.2],[641,.4,4.5],[977,.25,6.5]].reduce((v,[f,g,k])=>v+g*Math.sin(T*f*t+f)*Math.exp(-t*k),0)*.34;
 dry[i]=Math.tanh(1.5*(punch+low+ring*Math.min(1,t*500)+a*1.9*Math.exp(-t*9)+b*2.2*Math.exp(-t*1.6)*Math.min(1,t*6)));}
const wet=new Float32Array(N);
for(const [d,g] of [[.0531,.86],[.0677,.85],[.0811,.84],[.0973,.83],[.1213,.81],[.1499,.79]]){const n=Math.round(d*R),c=new Float32Array(N);let l=0;
 for(let i=0;i<N;i++){l+=.28*((i>=n?c[i-n]:0)-l);c[i]=dry[i]+l*g;wet[i]+=c[i]/6}}
let m=0;const o=dry.map((v,i)=>(v*.72+wet[i]*.45)*Math.min(1,(N-i)/(R*1.2)));for(const v of o)m=Math.max(m,Math.abs(v));
const d=Buffer.alloc(44+N*2);d.write('RIFF',0);d.writeUInt32LE(36+N*2,4);d.write('WAVEfmt ',8);d.writeUInt32LE(16,16);d.writeUInt16LE(1,20);d.writeUInt16LE(1,22);d.writeUInt32LE(R,24);d.writeUInt32LE(R*2,28);d.writeUInt16LE(2,32);d.writeUInt16LE(16,34);d.write('data',36);d.writeUInt32LE(N*2,40);
o.forEach((v,i)=>d.writeInt16LE(Math.round(v/m*.96*32767),44+i*2));fs.writeFileSync(process.argv[2],d);
