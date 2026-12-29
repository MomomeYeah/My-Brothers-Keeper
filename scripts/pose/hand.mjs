// Spoilers. A quick model of the reveal's movement, for trying poses and timings without starting the game.
// usage: node scripts/pose/hand.mjs check     Overlap in metres, moment by moment, for the pose now in the game.
// The shapes copy Valley.apply (act_one/land/valley.gd) and the timing copies close_at in act_one/act_one.gd. If those change, change this too.
// It only approximates. The game's own check, "fist" (docs/testing.md), has the last word.
export const POSE={pos:[-88,7,20],out:[.36,.31,-.11],face:[1.07,-.01,.45],bend:55.6,u1:.77,t0:.38};
export const TIMING={len:16,ts:0,td:14.6,fs:[1,.7,.4,.1],fd:15};
const X=[-66,-22,22,66],LEN=[165,190,180,150],RX=19,RY=15,D=Math.PI/180;
const mul=(a,b)=>{const r=[];for(let i=0;i<3;i++)for(let j=0;j<3;j++)r.push(a[i*3]*b[j]+a[i*3+1]*b[3+j]+a[i*3+2]*b[6+j]);return r};
const ap=(m,v)=>[m[0]*v[0]+m[1]*v[1]+m[2]*v[2],m[3]*v[0]+m[4]*v[1]+m[5]*v[2],m[6]*v[0]+m[7]*v[1]+m[8]*v[2]];
const tp=(m,v)=>[m[0]*v[0]+m[3]*v[1]+m[6]*v[2],m[1]*v[0]+m[4]*v[1]+m[7]*v[2],m[2]*v[0]+m[5]*v[1]+m[8]*v[2]];
const add=(a,b)=>a.map((x,i)=>x+b[i]),sub=(a,b)=>a.map((x,i)=>x-b[i]),dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2],sc=(a,k)=>a.map(x=>x*k),nrm=a=>sc(a,1/Math.hypot(...a)),cr=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
const rx=a=>[1,0,0,0,Math.cos(a),-Math.sin(a),0,Math.sin(a),Math.cos(a)],ry=a=>[Math.cos(a),0,Math.sin(a),0,1,0,-Math.sin(a),0,Math.cos(a)];
const ss=(a,b,x)=>{x=Math.min(1,Math.max(0,(x-a)/(b-a)));return x*x*(3-2*x)};
const cols=(x,y,z)=>[x[0],y[0],z[0],x[1],y[1],z[1],x[2],y[2],z[2]];
const col=(m,i)=>[m[i],m[3+i],m[6+i]];
const T=t=>t; const slow=(t,f,l)=>.5-.5*Math.cos(Math.PI*Math.min(1,Math.max(0,(t-f)/l)));
// rotation from A to B by u, about one axis
function slerp(A,B,u){const At=[A[0],A[3],A[6],A[1],A[4],A[7],A[2],A[5],A[8]];const R=mul(B,At);const c=Math.min(1,Math.max(-1,(R[0]+R[4]+R[8]-1)/2)),a=Math.acos(c);if(a<1e-4)return A;const k=nrm([R[7]-R[5],R[2]-R[6],R[3]-R[1]]);const t=a*u,C=Math.cos(t),s=Math.sin(t),v=1-C,[x,y,z]=k;return mul([C+x*x*v,x*y*v-z*s,x*z*v+y*s,y*x*v+z*s,C+y*y*v,y*z*v-x*s,z*x*v-y*s,z*y*v+x*s,C+z*z*v],A)}
export function finger(i,c){const l=LEN[i];const y=10+4+(14-14)*0;const m0=rx(ss(0,.8,c)*80*D),p0=[X[i],14,-80];const m1=mul(m0,rx(ss(.12,.95,c)*84*D)),p1=add(p0,ap(m0,[0,0,-l*.45+7]));const m2=mul(m1,rx(ss(.2,1,c)*62*D)),p2=add(p1,ap(m1,[0,0,-l*.32]));
return [[m0,p0,l*.45,1],[m1,p1,l*.32+7,.96],[m2,p2,l*.23+7,.88]]}
const YAW=Math.atan2(.35,.937),TILT=(-19+22*2/3)*D;
export function thumb(P,f){const u=ss(0,P.u1??.8,f);const out=nrm(P.out);let face=P.face;face=nrm(sub(face,sc(out,dot(face,out))));const B=cols(cr(out,face),face,sc(out,-1));
let m=slerp(mul(ry(YAW),rx(TILT)),B,u);const low=6+4*2/3;
if(P.mid){const mo=nrm(P.mid);let mf=P.midface;mf=nrm(sub(mf,sc(mo,dot(mf,mo))));const M=cols(cr(mo,mf),mf,sc(mo,-1));const a=mul(ry(YAW),rx(TILT));m=f<.5?slerp(a,M,ss(0,.55,f)):null;const q=ss(0,1,f);m=slerp(slerp(a,M,q),slerp(M,B,q),q)}
const p=[-92,low,30].map((x,i)=>x+(P.pos[i]-x)*u);const mt=mul(m,rx(ss(P.t0??.15,1,f)*P.bend*D));const pt=add(p,ap(m,[0,0,-63]));return [[m,p,70,1],[mt,pt,54,.93]]}
const rad=(t,l)=>{const e=Math.min(t,l-t);return Math.sqrt(Math.max(0,1-Math.pow(1-Math.min(1,Math.max(0,e/15)),2.2)))};
const samp=[];for(let k=0;k<12;k++)for(let a=0;a<10;a++)samp.push([(k+.5)/12,a*Math.PI/5]);
export function pts([m,p,l,w]){return samp.map(([k,a])=>{const t=k*l,r=rad(t,l);return add(p,ap(m,[Math.cos(a)*RX*w*r,Math.sin(a)*RY*w*r-RY*w,-t]))})}
export function deep(P,[m,p,l,w]){let d=0;for(const q of P){const x=tp(m,sub(q,p));if(x[2]>0||x[2]<-l)continue;const r=rad(-x[2],l);if(r<.05)continue;d=Math.max(d,(1-Math.hypot(x[0]/(RX*w*r),(x[1]+RY*w)/(RY*w*r)))*RY*w*r)}return d}
// ruins on the second part of each: half width x, half depth, height
const RU=[[5,5,26],[9,3.5,18],[5,5,20],[7,2,18]];
export function ruin(P,i,[m,p]){let d=0;const[a,b,h]=RU[i];for(const q of P){const x=tp(m,sub(q,p));const e=Math.min(a-Math.abs(x[0]),b-Math.abs(x[2]+17),x[1],h-x[1]);if(e>0)d=Math.max(d,e)}return d}
export function run(P,S,n=24){let worst=0,ru=0,log=[],low=99;for(let k=0;k<=n;k++){const t=k/n*S.len;const th=thumb(P,slow(t,S.ts,S.td));const Q=th.map(pts);let d=[0,0,0,0],r=[0,0,0,0];for(let i=0;i<4;i++){const F=finger(i,slow(t,S.fs[i],S.fd));for(const q of Q){for(const g of F)d[i]=Math.max(d[i],deep(q,g));r[i]=Math.max(r[i],ruin(q,i,F[1]))}}
worst=Math.max(worst,...d);ru=Math.max(ru,...r);if(k==n||t>S.ts+S.td)low=Math.min(low,...Q[1].map(q=>q[1]));log.push([t,d,r])}return{worst,ru,low,log}}
if(process.argv[2]=="check"){const r=run(POSE,TIMING,16);console.log("most overlap",r.worst.toFixed(1),"with the ruins",r.ru.toFixed(1));for(const l of r.log)console.log(l[0].toFixed(1),l[1].map(x=>x.toFixed(1)).join(" "),"| ruins",l[2].map(x=>x.toFixed(1)).join(" "));
for(let i=0;i<4;i++)console.log(i,finger(i,1).map(([m,p,l,w])=>{const e=add(p,ap(m,[0,-RY*w,-l]));const s=add(p,ap(m,[0,-RY*w,0]));return s.map(Math.round)+" -> "+e.map(Math.round)}).join("   "))}
