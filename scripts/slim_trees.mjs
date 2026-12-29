// usage: node scripts/slim_trees.mjs     Then run game/tests/bake.tscn (see docs/testing.md).
// Rebuilds each fir from textured cards: every separate twig becomes one quad (or two, if bent) fitted to it.
// Writes game/act_one/assets/baked/fir_<v>.bin: [float count][pos3 nrm3 uv2]* as triangles for twigs.
import fs from 'fs'; import path from 'path';
process.chdir(path.join(import.meta.dirname,'../game/act_one'));
const D='assets/fir_sapling_medium/', g=JSON.parse(fs.readFileSync(D+'fir_sapling_medium.gltf')), bin=fs.readFileSync(D+'fir_sapling_medium.bin');
const acc=i=>{const a=g.accessors[i],v=g.bufferViews[a.bufferView],o=(v.byteOffset||0)+(a.byteOffset||0),n={SCALAR:1,VEC2:2,VEC3:3,VEC4:4}[a.type]*a.count,C={5126:Float32Array,5125:Uint32Array,5123:Uint16Array}[a.componentType];return new C(bin.buffer.slice(bin.byteOffset+o,bin.byteOffset+o+n*C.BYTES_PER_ELEMENT))};
fs.mkdirSync('assets/baked',{recursive:true});
for(const v of 'abc'){
 const node=g.nodes.find(n=>n.name===`fir_sapling_medium_${v}_LOD0`),p=g.meshes[node.mesh].primitives.find(p=>p.material===1);
 const P=acc(p.attributes.POSITION),U=acc(p.attributes.TEXCOORD_0),I=acc(p.indices),n=P.length/3,f=new Int32Array(n).map((_,i)=>i);
 const find=x=>{while(f[x]!==x){f[x]=f[f[x]];x=f[x]}return x};
 // weld vertices that share both place and texture position
 const key=new Map();for(let i=0;i<n;i++){const k=P[3*i].toFixed(4)+','+P[3*i+1].toFixed(4)+','+P[3*i+2].toFixed(4)+','+U[2*i].toFixed(4)+','+U[2*i+1].toFixed(4);if(key.has(k))f[find(i)]=find(key.get(k));else key.set(k,i)}
 for(let t=0;t<I.length;t+=3){const a=find(I[t]);f[find(I[t+1])]=a;f[find(I[t+2])]=a}
 const comp=new Map();for(let i=0;i<n;i++){const r=find(i);if(!comp.has(r))comp.set(r,[]);comp.get(r).push(i)}
 const out=[];let err=0,small=0;
 const solve=(A,b)=>{const m=A.map((r,i)=>[...r,b[i]]);for(let i=0;i<3;i++){let q=i;for(let j=i+1;j<3;j++)if(Math.abs(m[j][i])>Math.abs(m[q][i]))q=j;[m[i],m[q]]=[m[q],m[i]];if(Math.abs(m[i][i])<1e-14)return null;for(let j=0;j<3;j++)if(j!==i){const k=m[j][i]/m[i][i];for(let c=i;c<4;c++)m[j][c]-=k*m[i][c]}}return m.map((r,i)=>r[3]/r[i])};
 for(const c of comp.values()){
  if(c.length<4){small++;continue}
  let u0=9,u1=-9,v0=9,v1=-9;for(const i of c){u0=Math.min(u0,U[2*i]);u1=Math.max(u1,U[2*i]);v0=Math.min(v0,U[2*i+1]);v1=Math.max(v1,U[2*i+1])}
  const cu=(u0+u1)/2,cv=(v0+v1)/2,A=[[0,0,0],[0,0,0],[0,0,0]],B=[[0,0,0],[0,0,0],[0,0,0]];
  for(const i of c){const r=[1,(U[2*i]-cu)*10,(U[2*i+1]-cv)*10];for(let a=0;a<3;a++){for(let b=0;b<3;b++)A[a][b]+=r[a]*r[b];for(let x=0;x<3;x++)B[x][a]+=r[a]*P[3*i+x]}}
  const S=B.map(b=>solve(A,b));if(S.some(s=>!s)){small++;continue}
  const at=(u,w)=>S.map(s=>s[0]+s[1]*(u-cu)*10+s[2]*(w-cv)*10);
  let e=0;for(const i of c){const q=at(U[2*i],U[2*i+1]);e+=Math.hypot(q[0]-P[3*i],q[1]-P[3*i+1],q[2]-P[3*i+2])}err+=e/c.length;
  const q=[[u0,v0],[u1,v0],[u1,v1],[u0,v1]].map(([u,w])=>[...at(u,w),u,w]);
  const a=q[1].map((x,i)=>x-q[0][i]),b=q[3].map((x,i)=>x-q[0][i]);let N=[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];const l=Math.hypot(...N)||1;N=N.map(x=>x/l);
  for(const k of [0,1,2,0,2,3])out.push(q[k][0],q[k][1],q[k][2],...N,q[k][3],q[k][4]);
 }
 fs.writeFileSync(`assets/baked/fir_${v}.bin`,Buffer.from(new Float32Array(out).buffer));
 console.log(v,'verts',n,'twigs',comp.size,'skipped',small,'tris',out.length/24,'mean misfit m',(err/comp.size).toFixed(3));
}
