import fs from 'fs'; import {MeshoptDecoder} from 'meshoptimizer'; await MeshoptDecoder.ready;
const uit=process.argv[2];
for (const p of process.argv.slice(3)) {
  const b=fs.readFileSync(p); const l=b.readUInt32LE(12); const j=JSON.parse(b.slice(20,20+l).toString()); const o=20+l; const bin=b.slice(o+8,o+8+b.readUInt32LE(o));
  const bv=j.bufferViews.map(v=>{const m=v.extensions?.EXT_meshopt_compression; if(!m) return bin.slice(v.byteOffset||0,(v.byteOffset||0)+v.byteLength); const t=new Uint8Array(m.count*m.byteStride); MeshoptDecoder.decodeGltfBuffer(t,m.count,m.byteStride,bin.slice(m.byteOffset||0,(m.byteOffset||0)+m.byteLength),m.mode,m.filter); return Buffer.from(t.buffer)});
  const kop={nodes:j.nodes,scenes:j.scenes,meshes:j.meshes,materials:j.materials,accessors:j.accessors,bv:j.bufferViews.map(v=>({s:v.byteStride||0})),meta:j.extensions?.EXT_structural_metadata};
  let off=0; kop.off=bv.map(x=>{const r=[off,x.length]; off+=x.length; return r});
  const n=p.split('/').pop().replace('.glb',''); fs.writeFileSync(`${uit}/${n}.json`,JSON.stringify(kop)); fs.writeFileSync(`${uit}/${n}.bin`,Buffer.concat(bv));
}
