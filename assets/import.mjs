import {readFileSync,writeFileSync} from 'node:fs'
import {inflateSync} from 'node:zlib'

// These GLBs have one unfiltered RGB palette PNG and indexed triangles per node.
let output='-- Generated from Chicken.glb and RedCap.glb by assets/import.mjs\nreturn {\n'
for(const file of ['Chicken','RedCap']){
 const b=readFileSync(new URL(file+'.glb',import.meta.url))
 const end=20+b.readUInt32LE(12), g=JSON.parse(b.subarray(20,end))
 function view(i){
  const v=g.bufferViews[i], start=end+8+(v.byteOffset||0)
  return b.subarray(start,start+v.byteLength)
 }
 function read(i){
  const a=g.accessors[i],v=view(a.bufferView)
  return a.componentType===5126?new Float32Array(v.buffer,v.byteOffset,v.length/4):new Uint16Array(v.buffer,v.byteOffset,v.length/2)
 }
 const png=view(g.images[0].bufferView),width=png.readUInt32BE(16)
 const rgb=inflateSync(png.subarray(41,41+png.readUInt32BE(33)))
 if(rgb[0]!==0||png[25]!==2)throw Error('Expected unfiltered RGB')
 for(const node of g.nodes){
  const p=g.meshes[node.mesh].primitives[0],v=read(p.attributes.POSITION),uv=read(p.attributes.TEXCOORD_0),idx=read(p.indices)
  const xyz=i=>Array.from(v.slice(3*i,3*i+3),(x,j)=>x+node.translation[j]-(file==='Chicken'&&j===2?.38:0))
  const verts=Array.from({length:v.length/3},(_,i)=>xyz(i))
  const center=[0,1,2].map(j=>{let a=verts.map(v=>v[j]);return (Math.min(...a)+Math.max(...a))/2})
  const unique=new Map(),faces=[]
  for(let i=0;i<idx.length;i+=3){
   const color=rgb.readUIntBE(1+3*Math.floor(uv[2*idx[i]]*width),3)
   for(let k of idx.slice(i,i+3)){
    let key=verts[k].map((x,j)=>+((x-center[j]).toFixed(6))).join(',')
    if(!unique.has(key))unique.set(key,unique.size+1)
    faces.push(unique.get(key))
   }
   faces.push('0x'+color.toString(16))
  }
  output+=' ["'+node.name+'"]={center=Vector3.new('+center.map(x=>+x.toFixed(6))+'),\n vertices={'+[...unique.keys()]+'},\n faces={'+faces+'}},\n'
 }
}
writeFileSync(new URL('../src/MeshData.lua',import.meta.url),output+'}\n')
