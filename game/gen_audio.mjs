// Synthesises every sound in the game. Usage: node gen_audio.mjs <outdir>
import fs from 'fs'; import path from 'path';
const R=44100,out=process.argv[2],T=2*Math.PI;let seed=7;
const rnd=()=>{seed=(seed*1664525+1013904223)>>>0;return seed/2147483648-1};
const buf=s=>new Float32Array(Math.round(s*R));
const make=(s,f)=>{const b=buf(s);for(let i=0;i<b.length;i++)b[i]=f(i/R,i);return b};
const lp=(b,fc)=>{const o=new Float32Array(b.length);let y=0;for(let i=0;i<b.length;i++){const c=typeof fc=='function'?fc(i/R):fc;y+=(1-Math.exp(-T*c/R))*(b[i]-y);o[i]=y}return o};
const hp=(b,fc)=>{const l=lp(b,fc);return b.map((v,i)=>v-l[i])};
const noise=s=>make(s,()=>rnd());
const mul=(b,f)=>b.map((v,i)=>v*f(i/R));
const mix=(...a)=>{const o=new Float32Array(Math.max(...a.map(x=>x.length)));for(const b of a)for(let i=0;i<b.length;i++)o[i]+=b[i];return o};
const pad=(b,s)=>{const o=buf(b.length/R+s);o.set(b);return o};
function verb(b,tail,wet){const x=pad(b,tail),o=new Float32Array(x.length);
 for(const [d,g] of [[.0297,.86],[.0371,.85],[.0411,.84],[.0437,.83],[.0533,.82],[.0617,.8]]){const n=Math.round(d*R),c=new Float32Array(x.length);let l=0;
  for(let i=0;i<x.length;i++){const fb=i>=n?c[i-n]:0;l+=.35*(fb-l);c[i]=x[i]+l*Math.pow(g,.35)*.95;o[i]+=c[i]/6}}
 const n2=Math.round(.0117*R);for(let i=n2;i<o.length;i++)o[i]=o[i]*.7+o[i-n2]*.5;
 return x.map((v,i)=>v*(1-wet)+o[i]*wet*Math.min(1,(x.length-i)/(R*.3)))}
const norm=(b,p)=>{let m=0;for(const v of b)m=Math.max(m,Math.abs(v));return b.map(v=>v/m*p)};
const seam=(b,x)=>{const n=Math.round(x*R),L=b.length-n,o=b.slice(0,L);for(let i=0;i<n;i++){const k=i/n;o[i]=b[i]*Math.sqrt(k)+b[L+i]*Math.sqrt(1-k)}return o};
function save(n,b,p=.8){b=norm(b,p);const d=Buffer.alloc(44+b.length*2);d.write('RIFF',0);d.writeUInt32LE(36+b.length*2,4);d.write('WAVEfmt ',8);d.writeUInt32LE(16,16);d.writeUInt16LE(1,20);d.writeUInt16LE(1,22);d.writeUInt32LE(R,24);d.writeUInt32LE(R*2,28);d.writeUInt16LE(2,32);d.writeUInt16LE(16,34);d.write('data',36);d.writeUInt32LE(b.length*2,40);b.forEach((v,i)=>d.writeInt16LE(Math.round(v*32767),44+i*2));fs.writeFileSync(path.join(out,n+'.wav'),d)}
const dec=k=>t=>Math.exp(-t*k);
// pads: every partial completes whole cycles in the loop, so loops are seamless
const drone=(L,notes,bright=.5)=>make(L,t=>{let v=0;notes.forEach((f,j)=>{for(let h=1;h<=5;h++)for(const det of[-1,1]){const c=Math.round(f*h*L)+det;const lfo=.6+.4*Math.sin(T*(1+(j+h)%3)*t/L+j*1.7+h);v+=Math.sin(T*c*t/L+j*h)*lfo*Math.pow(bright,h-1)/notes.length}});return v});
const swell=(L,notes,at)=>verb(make(L,t=>{let v=0;const e=Math.min(1,t/at)**2*Math.min(1,(L-t)/(L*.45));notes.forEach((f,j)=>{const on=Math.min(1,Math.max(0,(t-j*at*.12)/at));for(let h=1;h<=6;h++)v+=Math.sin(T*f*h*(1+.0015*Math.sin(t*2+j))*t+j)*on*Math.pow(.55,h-1)});return v*e}),3,.55);
const chime=(notes,k,gap)=>verb(mix(...notes.map((f,i)=>{const b=buf(gap*i+2.5);const s=Math.round(gap*i*R);for(let q=s;q<b.length;q++){const t=(q-s)/R;b[q]=(Math.sin(T*f*t)+.4*Math.sin(T*f*2.76*t)*Math.exp(-t*6)+.2*Math.sin(T*f*5.4*t)*Math.exp(-t*12))*Math.exp(-t*k)*Math.min(1,t*400)}return b})),2,.45);
save('step_stone',mul(mix(lp(noise(.16),900),mul(make(.16,t=>Math.sin(T*85*t)),t=>.5)),t=>Math.exp(-t*38)*Math.min(1,t*300)),.6);
save('step_clean',mul(mix(hp(lp(noise(.12),2600),300),make(.12,t=>.4*Math.sin(T*170*t))),t=>Math.exp(-t*48)*Math.min(1,t*400)),.5);
save('step_grass',mul(hp(lp(noise(.24),3000),500),t=>Math.exp(-t*16)*Math.min(1,t*60)*(.6+.4*Math.sin(t*180))),.4);
save('step_metal',verb(mul(mix(lp(noise(.2),1400),make(.2,t=>.5*Math.sin(T*210*t)+.4*Math.sin(T*533*t))),dec(26)),.6,.3),.5);
save('click',verb(mul(mix(hp(noise(.08),1500),make(.08,t=>Math.sin(T*320*t))),dec(70)),.3,.2),.6);
save('page',mul(hp(noise(.35),2200),t=>Math.sin(Math.PI*t/.35)**2),.35);
save('blip',mul(make(.12,t=>Math.sin(T*660*t)),dec(30)),.4);
save('chime',chime([523.25,659.25,783.99],2.2,.11),.6);
save('unlock',chime([261.6,392,523.25,783.99],1.6,.16),.7);
save('boom',verb(mix(make(2.2,t=>Math.sin(T*(28*t+22*(1-Math.exp(-t*7))/7*2))*Math.exp(-t*2)*1.4),mul(lp(noise(2.2),t=>60+900*Math.exp(-t*9)),dec(2.4))),3,.45),.95);
save('rumble',mul(mix(lp(lp(noise(5),90),140),mul(lp(noise(5),45),()=>2)),t=>Math.min(1,t*1.4)*Math.min(1,(5-t)/2)*(.8+.2*Math.sin(t*19))),.9);
save('door',verb(mix(mul(lp(noise(1.9),320),t=>Math.min(1,t*8)*Math.min(1,(1.9-t)*6)*(.7+.3*Math.sin(t*70))),mul(make(1.9,t=>t>1.75?Math.sin(T*60*t)*3:0),()=>1)),1,.3),.7);
save('clang',verb(mul(make(1.6,t=>[143,287,411,633,977,1511].reduce((a,f,i)=>a+Math.sin(T*f*t+i)*Math.exp(-t*(3+i*1.4)),0)+rnd()*.8*Math.exp(-t*40)),dec(1)),3.5,.5),.8);
save('groan',verb(make(6,t=>{const f=46+14*Math.sin(t*.9)+6*Math.sin(t*2.3);let v=0;for(let h=1;h<9;h++)v+=Math.sin(h*(T*46*t-14/.9*T*Math.cos(t*.9)-6/2.3*T*Math.cos(t*2.3)))/h*(1+.5*Math.sin(t*(3+h)));return v*Math.sin(Math.PI*t/6)**1.3}),3,.55),.9);
save('thump',verb(mix(make(.9,t=>Math.sin(T*(38*t+3*(1-Math.exp(-t*18))))*Math.exp(-t*7)),(()=>{const b=buf(.9);for(let i=Math.round(.28*R);i<b.length;i++){const t=i/R-.28;b[i]=.6*Math.sin(T*(34*t+2*(1-Math.exp(-t*18))))*Math.exp(-t*8)}return b})()),1.4,.35),.9);
save('sizzle',mul(hp(noise(2.6),1800),t=>Math.min(1,t)*Math.min(1,(2.6-t)*8)*(.5+.5*Math.abs(rnd()))),.4);
save('beam',make(1,t=>Math.sin(T*220*t)*.6+Math.sin(T*331*t)*.3+Math.sin(T*441*t)*.2+Math.sin(T*110*t)*.5),.3);
save('awe_model',swell(13,[73.42,110,146.83,220,293.66,369.99,440],3.2),.9);
save('awe_wall',swell(14,[55,82.41,110,164.81,196,246.94,329.63],3.5),.9);
save('awe_sleeper',swell(18,[49,73.42,98,146.83,196,233.08,293.66,392],5),.95);
noise(28); // an older wind was made here. Its share of the noise is still used up, so that the sounds after it stay the same
save('drone_warm',drone(16,[73.42,110,146.83,185],.45),.5);
save('drone_clean',drone(16,[130.81,196,246.94],.3),.35);
save('drone_deep',drone(16,[41.2,61.74,82.41,97.99],.55),.6);
save('drone_fog',drone(16,[58.27,87.31,116.54,138.59],.42),.5);
// ---- act one ----
const bellf=(f,L)=>make(L,t=>[[.5,.5,.5],[1,1,.45],[1.19,.5,.7],[1.5,.35,.9],[2,.5,1.1],[2.6,.25,1.8],[3.01,.2,2.4],[4.1,.15,3.5]].reduce((a,[r,g,k])=>a+g*Math.sin(T*f*r*t)*Math.exp(-t*k),0)*Math.min(1,t*300));
save('bell',verb(bellf(196,7),2,.5),.75);
save('drain',mul(mix(lp(hp(noise(10),150),t=>500+900*Math.exp(-((t-2.5)**2)/6)),mul(lp(noise(10),120),()=>1.6)),t=>Math.min(1,t)*Math.min(1,(10-t)/4)),.8);
save('latch',verb(mix(mul(make(.5,t=>Math.sin(T*92*t)+.5*Math.sin(T*233*t)),dec(12)),mul(lp(noise(.5),1600),dec(45))),.8,.3),.8);
save('loose',mul(mix(lp(noise(.25),900),make(.25,t=>.5*Math.sin(T*160*t))),t=>Math.exp(-t*22)*(1+.6*Math.sin(t*90))),.45);
save('creak',verb(make(2.4,t=>{const f=120+40*Math.sin(t*3.1)+rnd()*6;return ((t*f)%1-.5)*(.5+.5*Math.sin(t*37)**2)*Math.sin(Math.PI*t/2.4)}).map((v,i,a)=>i?(v+a[i-1])/2:v),1,.4),.4);
save('collapse',verb(mix(mul(lp(noise(4),t=>200+1400*Math.exp(-t*1.4)),t=>Math.exp(-t*1.1)*(.4+.6*Math.abs(Math.sin(t*23+Math.sin(t*9)*3)))),make(4,t=>Math.sin(T*(30*t))*Math.exp(-t*1.5))),2,.4),.9);
save('breath',mul(mix(lp(lp(noise(11),t=>140+160*Math.sin(Math.PI*t/11)**2),700),mul(lp(noise(11),60),()=>1.5)),t=>Math.sin(Math.PI*Math.min(1,t/11))**2),.7);
save('water',seam(mul(hp(lp(noise(9),1500),260),t=>.6+.25*Math.sin(T*t/4.1)+.15*Math.sin(T*t/1.7)),1.5),.35);
// something flat put into shallow water: one soft slap and nothing after it
save('splash',verb(mul(hp(lp(lp(noise(.7),t=>500+2600*Math.exp(-t*9)),3200),140),t=>Math.min(1,t*70)*Math.exp(-t*8.5)),.4,.15),.5);
// Act two, first heard in its prototypes. The seeds keep them exactly as they were chosen there.
seed=4118836502;
save('sizzle',mul(hp(noise(2.6),1800),t=>Math.min(1,t)*Math.min(1,(2.6-t)*8)*(.5+.5*Math.abs(rnd()))),.4);
seed=1377358318;
// a heart of iron: two low thuds, the second shorter, and a faint ring as they fade
{const thud=(at,f,k,g)=>{const b=buf(2.6);for(let i=Math.round(at*R);i<b.length;i++){const t=i/R-at,p=T*(f*t+16*(1-Math.exp(-t*26))/26);b[i]=g*Math.min(1,t*160)*(Math.sin(p)+.32*Math.sin(2*p)*Math.exp(-t*9)+.12*Math.sin(3*p)*Math.exp(-t*16))*Math.exp(-t*k)}return b};
const skin=at=>{const b=buf(2.6);for(let i=Math.round(at*R);i<b.length;i++){const t=i/R-at;b[i]=rnd()*Math.min(1,t*200)*Math.exp(-t*30)}return lp(lp(b,170),170)};
const ring=make(2.6,t=>[91,137,206,311].reduce((a,f,i)=>a+Math.sin(T*f*t+i)*Math.exp(-t*(1.7+i*.7)),0)*.035*Math.min(1,t*12));
save('heartbeat',verb(mix(thud(0,43,7.5,1),mul(skin(0),()=>1.6),thud(.38,50,10,.62),mul(skin(.38),()=>.9),ring),2.2,.28),.95)}
// quiet steps on iron: soft heel, softer toe, a trace of the plate
[[331,612],[287,701],[374,557],[309,655]].forEach((q,n)=>save('step_iron_'+n,verb(mix(lp(lp(mul(noise(.3),t=>Math.min(1,t*250)*Math.exp(-t*42)+.45*(t>.075?Math.exp(-(t-.075)*55):0)),620),900),make(.3,t=>.5*Math.sin(T*74*t)*Math.exp(-t*40)*Math.min(1,t*200)*.35),make(.3,t=>q.reduce((a,f,i)=>a+Math.sin(T*f*t+n)*Math.exp(-t*(24+i*12)),0)*.018*Math.min(1,t*300))),.35,.16),.35));
// a huge bell, struck softly: each section of the last bridge
save('toll',verb(make(5.5,t=>[[49,1,.55],[98,.9,.7],[117,.5,.9],[147,.35,1.3],[196,.3,1.6],[261,.12,2.6]].reduce((a,[f,g,k],i)=>a+g*(Math.sin(T*f*t)+.5*Math.sin(T*(f+.35)*t+i))*Math.exp(-t*k),0)*Math.min(1,t*70)+.7*Math.sin(T*36*t)*Math.exp(-t*5)),4,.4),.9);
// something as big as a house settling into its socket: a slow heave, and iron that hums afterwards
save('seat',verb(mix(make(4.5,t=>1.5*Math.sin(T*(27*t+26*(1-Math.exp(-t*5))/5))*Math.exp(-t*1.7)*Math.min(1,t*50)),mul(lp(lp(noise(4.5),t=>45+320*Math.exp(-t*5)),260),t=>2.2*Math.exp(-t*2.2)*Math.min(1,t*30)),make(4.5,t=>[61,92,134,187].reduce((a,f,i)=>a+Math.sin(T*f*t+i)*Math.exp(-t*(.9+i*.5)),0)*.2*Math.min(1,t*20))),4,.45),.95);
// Wind over open ground: low and steady, with gusts that keep no rhythm. An earlier one was brighter and swelled every five seconds, and was taken for waves.
seed=290729;
{const L=26,X=3,W=L+X,g=(t,p)=>[[1,.5],[2,.55],[3,.4],[5,.42],[8,.24],[13,.14]].reduce((a,[n,k],i)=>a+k*Math.sin(T*n*t/L+p*(i+1)*2.4),0);
const gust=t=>.5+.5*Math.tanh(1.1*g(t,1.3));
const low=lp(lp(noise(W),t=>150+170*gust(t)),420),air=lp(lp(hp(noise(W),160),t=>260+300*gust(t)),650);
const howl=b=>{let x=0,y=0;return b.map((v,i)=>{const t=i/R,f=235+95*gust(t+.6)+18*g(t,3.1),w=T*f/R,r=.9965;const o=v*(1-r)+2*r*Math.cos(w)*x-r*r*y;y=x;x=o;return o})};
save('wind',seam(mix(mul(low,t=>1.5+.5*gust(t)),mul(air,t=>.5+.75*gust(t)),mul(howl(noise(W)),t=>.2*gust(t+.4)**3)),X),.6)}
