// Turns the free (CC0) model packs into small, phone-friendly files for the video games inside the game.
// Every model comes out with one kind of vertex colour and, at most, one small picture that is shared (named in the material, loaded by src/console/toys.gd).
// Usage: node prep.mjs <list.json> <out dir>    (needs @gltf-transform/core extensions functions and meshoptimizer beside it: see README.md here)
import {NodeIO,Document} from '@gltf-transform/core'; import {ALL_EXTENSIONS} from '@gltf-transform/extensions'; import {dequantize,joinPrimitives,weld,simplify,prune,resample} from '@gltf-transform/functions'; import {MeshoptDecoder,MeshoptSimplifier} from 'meshoptimizer'; import fs from 'fs'; import path from 'path';
await MeshoptDecoder.ready; await MeshoptSimplifier.ready; const io=new NodeIO().registerExtensions(ALL_EXTENSIONS).registerDependencies({'meshopt.decoder':MeshoptDecoder});
const lin=c=>c<=.0031308?c*12.92:1.055*Math.pow(c,1/2.4)-.055;
function obj(f){ // a Wavefront model with plain coloured materials
  const d=new Document(), b=d.createBuffer(), mt={}; let cur=null; const V=[],P=[],C=[],I=[]; const mf=f.replace(/\.obj$/i,'.mtl');
  if(fs.existsSync(mf)){let m;for(const l of fs.readFileSync(mf,'utf8').split('\n')){const q=l.trim().split(/\s+/); if(q[0]=='newmtl')m=q.slice(1).join(' '); if(q[0]=='Kd')mt[m]=q.slice(1,4).map(Number);}}
  for(const l of fs.readFileSync(f,'utf8').split('\n')){const q=l.trim().split(/\s+/); if(q[0]=='v')V.push(q.slice(1,4).map(Number)); else if(q[0]=='usemtl')cur=mt[q.slice(1).join(' ')]||[.5,.5,.5]; else if(q[0]=='f'){const ix=q.slice(1).map(a=>parseInt(a)); for(let k=1;k<ix.length-1;k++)for(const a of [ix[0],ix[k],ix[k+1]]){const v=V[a>0?a-1:V.length+a]; I.push(P.length/3); P.push(...v); C.push(...(cur||[.5,.5,.5]).map(lin),1);}}}
  const N=[]; for(let i=0;i<P.length;i+=9){const u=[P[i+3]-P[i],P[i+4]-P[i+1],P[i+5]-P[i+2]],w=[P[i+6]-P[i],P[i+7]-P[i+1],P[i+8]-P[i+2]]; const n=[u[1]*w[2]-u[2]*w[1],u[2]*w[0]-u[0]*w[2],u[0]*w[1]-u[1]*w[0]]; const L=Math.hypot(...n)||1; for(let k=0;k<3;k++)N.push(...n.map(x=>x/L));}
  const A=(t,a)=>d.createAccessor().setType(t).setArray(new Float32Array(a)).setBuffer(b); const p=d.createPrimitive().setAttribute('POSITION',A('VEC3',P)).setAttribute('NORMAL',A('VEC3',N)).setAttribute('COLOR_0',A('VEC4',C)).setMaterial(d.createMaterial('plain'));
  d.createScene().addChild(d.createNode(path.basename(f,'.obj')).setMesh(d.createMesh().addPrimitive(p))); d.__done=true; return d; }
function paint(d,own){ // material colours become vertex colours; pictures become a name
  const r=d.getRoot(), b=r.listBuffers()[0], mats={};
  for(const m of r.listMeshes()){ const by={};
    for(const p of m.listPrimitives()){ const mt=p.getMaterial(), tx=mt?.getBaseColorTexture(), n=p.getAttribute('POSITION').getCount(); const f=mt?mt.getBaseColorFactor():[1,1,1,1]; const e=mt?.getEmissiveFactor()||[0,0,0]; let nm=tx?path.basename(tx.getURI()||tx.getName()||'tex').replace(/\.\w+$/,''):'plain'; if(tx&&own){nm=own; fs.mkdirSync(out+'/tex',{recursive:true}); fs.writeFileSync(`${out}/tex/${own}.png`,tx.getImage());}
      const old=p.getAttribute('COLOR_0'); const C=new Float32Array(n*4), o=[]; for(let i=0;i<n;i++){ if(old)old.getElement(i,o); for(let k=0;k<3;k++)C[i*4+k]=lin(Math.min(1,f[k]+e[k]*.6))*(old?o[k]:1); C[i*4+3]=1; }
      p.setAttribute('COLOR_0',d.createAccessor().setType('VEC4').setArray(C).setBuffer(b));
      const tt=mt?.getBaseColorTextureInfo()?.listExtensions().find(x=>x.extensionName=='KHR_texture_transform'); const uv=p.getAttribute('TEXCOORD_0');
      if(tx&&uv){const S=tt?tt.getScale():[1,1],O=tt?tt.getOffset():[0,0],U=new Float32Array(n*2),q=[]; for(let i=0;i<n;i++){uv.getElement(i,q);U[i*2]=q[0]*S[0]+O[0];U[i*2+1]=q[1]*S[1]+O[1];} p.setAttribute('TEXCOORD_0',d.createAccessor().setType('VEC2').setArray(U).setBuffer(b));}
      for(const s of p.listSemantics()) if(!['POSITION','NORMAL','COLOR_0','JOINTS_0','WEIGHTS_0'].includes(s)&&!(s=='TEXCOORD_0'&&tx)) p.setAttribute(s,null);
      for(const t of p.listTargets()) p.removeTarget(t);
      (by[nm]=by[nm]||[]).push(p); }
    for(const k in by){ const M=mats[k]=mats[k]||d.createMaterial(k); by[k].forEach(p=>p.setMaterial(M)); if(by[k].length>1){ try{ const j=joinPrimitives(by[k]); by[k].forEach(p=>m.removePrimitive(p)); m.addPrimitive(j);}catch(e){console.log('  not joined',e.message)} } } } }
const [lst,out]=process.argv.slice(2); const L=JSON.parse(fs.readFileSync(lst)); fs.mkdirSync(out,{recursive:true}); let tot=0;
for(const e of L){ const f=e.f; const d=/\.obj$/i.test(f)?obj(f):await io.read(f); const r=d.getRoot(); await d.transform(dequantize()); if(!d.__done)paint(d,f.includes('lowpoly')&&!f.includes('grenade')?e.n:'');
  if(e.keep){const ks=e.keep; for(const a of r.listAnimations()){const n=a.getName().replace(/.*\|/,''); if(!ks.includes(n)||r.listAnimations().filter(x=>x.getName().replace(/.*\|/,'')==n)[0]!==a){a.listChannels().forEach(c=>c.dispose());a.listSamplers().forEach(c=>c.dispose());a.dispose();} else a.setName(n);}}
  if(e.drop) for(const n of r.listNodes()) if(e.drop.some(x=>n.getName().includes(x))) n.setMesh(null);
  const steps=[]; const tris=()=>r.listMeshes().reduce((t,m)=>t+m.listPrimitives().reduce((q,p)=>q+(p.getIndices()?.getCount()||p.getAttribute('POSITION').getCount())/3,0),0);
  if(e.t){ await d.transform(weld()); const k=e.t/tris(); if(k<1) await d.transform(simplify({simplifier:MeshoptSimplifier,ratio:k,error:e.err||.02})); }
  await d.transform(resample(),prune({keepLeaves:true,keepAttributes:true})); for(const x of r.listExtensionsUsed()) x.dispose(); for(const t of r.listTextures()) t.dispose();
  const o=`${out}/${e.n}.glb`; await io.write(o,d); const z=fs.statSync(o).size; tot+=z; console.log(e.n,Math.round(tris()),'tris',(z/1024|0)+'K',r.listMeshes().reduce((t,m)=>t+m.listPrimitives().length,0),'parts',r.listAnimations().length,'clips',[...new Set(r.listMaterials().map(m=>m.getName()))].join()); }
console.log('total',(tot/1048576).toFixed(1)+'MB');
