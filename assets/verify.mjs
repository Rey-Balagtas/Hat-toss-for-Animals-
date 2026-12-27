import fs from 'node:fs'
import assert from 'node:assert/strict'
for(let file of ['Chicken','RedCap']){
 const b=fs.readFileSync(file+'.glb'),end=20+b.readUInt32LE(12),g=JSON.parse(b.subarray(20,end))
 assert.equal(b.readUInt32LE(8),b.length)
 assert.equal(b.length,end+8+g.buffers[0].byteLength)
 function read(i,T){let a=g.accessors[i],v=g.bufferViews[a.bufferView];return new T(b.buffer,b.byteOffset+end+8+v.byteOffset,v.byteLength/T.BYTES_PER_ELEMENT)}
 let minimum=Infinity,total=0
 for(let n of g.nodes){
 let p=g.meshes[n.mesh].primitives[0],v=read(p.attributes.POSITION,Float32Array),idx=read(p.indices,Uint16Array),edges=new Map()
 assert.equal(v.length,read(p.attributes.NORMAL,Float32Array).length)
 assert.equal(v.length*2,read(p.attributes.TEXCOORD_0,Float32Array).length*3)
 for(let i=0;i<idx.length;i++){
 let a=idx[i],d=idx[i%3===2?i-2:i+1]
 assert(a*3<v.length)
 minimum=Math.min(minimum,n.translation[1]+v[a*3+1])
 let key=j=>v.slice(j*3,j*3+3).join(',')
 let e=key(a)+'|'+key(d)
 edges.set(e,(edges.get(e)||0)+1)
 }
 let bad=[...edges].filter(([k,num])=>num!==1||edges.get(k.split('|').reverse().join('|'))!==1)
 console.log(n.name,idx.length/3,bad.length,bad.slice(0,2))
 total+=idx.length/3
 }
 console.log(file,total,minimum,b.length)
}
