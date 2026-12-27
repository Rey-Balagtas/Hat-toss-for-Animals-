import fs from 'node:fs'
import {deflateSync} from 'node:zlib'
const add=(a,b)=>a.map((x,i)=>x+b[i]),sub=(a,b)=>a.map((x,i)=>x-b[i]),mul=(a,s)=>a.map(x=>x*s),dot=(a,b)=>mul(a,1).reduce((s,x,i)=>s+x*b[i],0),cross=([x,y,z],[u,v,w])=>[y*w-z*v,z*u-x*w,x*v-y*u],unit=a=>mul(a,1/Math.hypot(...a))
function u(n,be=false){let b=Buffer.alloc(4);be?b.writeUInt32BE(n):b.writeUInt32LE(n);return b}
const cat=Buffer.concat
function png(w,h,pixel){
 function chunk(t,data){let b=cat([Buffer.from(t),data]),c=-1;for(let x of b){c^=x;for(let i=0;i<8;i++)c=(c>>>1)^((c&1)?0xedb88320:0)}return cat([u(data.length,true),b,u((~c)>>>0,true)])}
 let raw=Buffer.alloc(h*(w*3+1)),k=0
 for(let y=0;y<h;y++){k++;for(let x=0;x<w;x++)for(let v of pixel(x,y))raw[k++]=Math.min(255,Math.round(v))}
 return cat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',cat([u(w,true),u(h,true),Buffer.from([8,2,0,0,0])])),chunk('IDAT',deflateSync(raw)),chunk('IEND',Buffer.alloc(0))])
}
const colors=['fffdf0','ffedca','191526','ffffff','ffac14','ff7915','f53538','ff9781','f32337','ae102a','d9142a','ff4650'].map(x=>Array.from(Buffer.from(x,'hex')))
let parts=[],current
function part(name,pivot){parts.push(current={name,pivot,faces:[]})}
function face(c,vs,out){
 let n=cross(sub(vs[1],vs[0]),sub(vs[2],vs[0]))
 if(dot(n,out)<0)vs.reverse()
 for(let i=2;i<vs.length;i++)current.faces.push([c,vs[0],vs[i-1],vs[i]])
}
const signs=[-1,1]
function box(c,center,size,b=0,angle=0){
 let h=mul(size,.5),co=Math.cos(angle),si=Math.sin(angle)
 function rot([x,y,z]){return [x,y*co-z*si,z*co+y*si]}
 function panel(s,ps){face(c,ps.map(p=>add(center,rot(p))),rot(s))}
 function corner(s,i){return s.map((v,j)=>v*(h[j]-(j===i?0:b)))}
 for(let i=0;i<3;i++)for(let a of signs){
  let j=(i+1)%3,k=(i+2)%3,s=[0,0,0];s[i]=a
  panel(s,[[1,1],[-1,1],[-1,-1],[1,-1]].map(([v,w])=>{let t=s.slice();t[j]=v;t[k]=w;return corner(t,i)}))
  if(b)for(let v of signs){
   let t=s.slice();t[j]=v;let l=t.slice(),r=t.slice();l[k]=-1;r[k]=1
   panel(t,[corner(l,i),corner(r,i),corner(r,j),corner(l,j)])
   if(i===0)for(let p of [l,r])panel(p,[0,1,2].map(q=>corner(p,q)))
  }
 }
}
part('Body',[0,0,0])
box(0,[0,1.14,-.27],[1.77,1.26,1.92],.16)
box(1,[0,1.46,-1.27],[.88,.56,.72],.09,.56)
part('Head',[0,1.63,.38])
box(0,[0,2.44,.38],[2.16,1.8,1.84],.125)
for(let s of signs){
 box(2,[s*.565,2.38,1.313],[.225,.255,.052])
 box(3,[s*.565-.044,2.436,1.342],[.065,.065,.012])
 box(7,[s*.739,2.16,1.304],[.213,.086,.018])
}
box(6,[0,1.824,1.344],[.297,.37,.206],.05)
box(5,[0,2.025,1.435],[.414,.132,.334])
box(4,[0,2.145,1.485],[.54,.18,.455],.046)
box(6,[0,3.08,1.299],[.207,.405,.156],.035)
for(let s of signs) box(6,[s*.171,3.109,1.288],[.144,.266,.13])
for(let s of signs){
 part(s<0?'Wing.R':'Wing.L',[s*.86,1.42,.12])
 box(1,[s*.93,1.149,-.336],[.382,.69,1.15],.089,-.18)
 part(s<0?'Leg.R':'Leg.L',[s*.435,.625,0])
 box(5,[s*.435,.371,0],[.237,.51,.256])
 box(4,[s*.435,.111,.1],[.468,.222,.624],.049)
}
const chicken=parts
parts=[]
part('Cap',[0,0,0])
const pi=Math.PI
function ring(r,y){return Array.from({length:16},(_,i)=>{let a=(i-0.5)*pi/8;return [r*Math.sin(a),y,r*.94*Math.cos(a)]})}
let rings=[[.956,0],[1,.055],[.966,.499],[.741,.845],[.365,1.028],[.339,.942],[.666,.772],[.872,.455],[.88,0]].map(p=>ring(...p))
for(let j=0;j<9;j++){
 let A=rings[j],B=rings[(j+1)%9]
 for(let i=0;i<16;i++){
  let k=(i+1)%16,v=A[i],out=[v[0],0,v[2]]
  if(j===5&&i===0)face(9,A.slice(),[0,-1,0])
  if(j===4)face(j===4?8:9,[v,A[k],[0,j===4?1.062:.975,0]],[0,j===4?1:-1,0])
  if(j!==4)face(j===0?10:j<4?8:9,[v,A[k],B[k],B[i]],j===8?[0,-1,0]:mul(out,j<4?1:-1))
 }
}
let rows=[]
for(let i=-4;i<=4;i++){
 let t=i/4,a=t*1.34,x=Math.sin(t*1.4),f=Math.cos(t*1.4),y=.166-.042*t*t,z=.339+1.267*f
 rows.push([[.935*Math.sin(a),.152,.88*Math.cos(a)],[1.03*x,y,z],[1.054*x,y-.028,z+.027],[1.054*x,y-.123,z+.027],[.935*Math.sin(a),.038,.88*Math.cos(a)]])
}
for(let i=0;i<8;i++)for(let j=0;j<5;j++){
 let k=(j+1)%5,A=rows[i],B=rows[i+1]
 face([8,11,10,9,9][j],[A[j],B[j],B[k],A[k]],[[0,1,0],[0,1,1],[0,0,1],[0,-1,0],[0,0,-1]][j])
}
for(let s of signs)face(10,rows[s===1?8:0].slice(),[s,0,0])
// Raised four-point star
let star=Array.from({length:8},(_,i)=>{let a=i*pi/4,r=i%2?.086:.18,y=.333+r*.866*Math.cos(a);return [r*Math.sin(a),y,.94*Math.cos(pi/16)*(1-.034*(y-.055)/.444)]})
for(let i=0;i<8;i++){
 let a=star[i],b=star[(i+1)%8],tip=add(a,[0,0,.03]),next=add(b,[0,0,.03])
 
 face(3,[sub(a,[0,0,.006]),sub(b,[0,0,.006]),next,tip],sub(mul(add(a,b),.5),[0,.333,.91]))
}
for(let dz of [.03,-.006]){
 let pt=i=>add(star[i%8],[0,0,dz]),out=[0,0,dz]
 for(let i=0;i<8;i+=2)face(3,[pt(i+7),pt(i),pt(i+1)],out)
 face(3,[1,3,5,7].map(pt),out)
}
const cap=parts
function save(name,parts){
 let g={asset:{version:'2.0'},scene:0,scenes:[{nodes:[0]}],nodes:[],meshes:[],materials:[{name:name+' Palette',pbrMetallicRoughness:{baseColorTexture:{index:0},metallicFactor:0,roughnessFactor:.86}}],textures:[{sampler:0,source:0}],samplers:[{magFilter:9728,minFilter:9728}],images:[],bufferViews:[],accessors:[]}
 let bytes=[],len=0
 function append(b){let i=g.bufferViews.push({buffer:0,byteOffset:len,byteLength:b.length})-1,pad=(-b.length)&3;bytes.push(b,Buffer.alloc(pad));len+=b.length+pad;return i}
 function attr(data,n){
  let a={bufferView:append(Buffer.from(new Float32Array(data.flat()).buffer)),componentType:5126,count:data.length,type:'VEC'+n}
  for(let key of ['min','max'])a[key]=data[0].map((_,i)=>Math[key](...data.map(p=>Math.fround(p[i]))))
  return g.accessors.push(a)-1
 }
 let palette=[...new Set(parts.flatMap(p=>p.faces.map(f=>f[0])))]
 g.images.push({bufferView:append(png(32*palette.length,32,x=>colors[palette[x>>5]])),mimeType:'image/png'})
 let count=0
 for(let p of parts){
  let pos=[],norm=[],uv=[],idx=[],map=new Map()
  for(let [c,a,b,d] of p.faces){
   let n=unit(cross(sub(b,a),sub(d,a)))
   if(!Number.isFinite(n[0]))throw Error(p.name)
   for(let v of [a,b,d]){
    let key=[...v,...n,c].map(x=>Math.round(x*1e6)).join()
    if(!map.has(key)){map.set(key,pos.length);pos.push(sub(v,p.pivot));norm.push(n);uv.push([(palette.indexOf(c)+.5)/palette.length,.5])}
    idx.push(map.get(key))
   }
  }
  let attributes={POSITION:attr(pos,3),NORMAL:attr(norm,3),TEXCOORD_0:attr(uv,2)}
  let indices=g.accessors.push({bufferView:append(Buffer.from(new Uint16Array(idx).buffer)),componentType:5123,count:idx.length,type:'SCALAR'})-1
  g.nodes.push({name:p.name,mesh:g.meshes.length,translation:p.pivot})
  g.meshes.push({name:p.name,primitives:[{attributes,indices,material:0}]})
  count+=idx.length/3
 }
 if(parts.length>1)g.nodes[0].children=parts.slice(1).map((_,i)=>i+1)
 g.buffers=[{byteLength:len}]
 let json=Buffer.from(JSON.stringify(g));json=cat([json,Buffer.alloc((-json.length)&3,32)])
 fs.writeFileSync(name+'.glb',cat([Buffer.from('glTF'),u(2),u(28+json.length+len),u(json.length),Buffer.from('JSON'),json,u(len),u(0x004e4942),...bytes]))
 console.log(name,count)
}
save('Chicken',chicken)
save('RedCap',cap)
function render(name,items,yaw,pitch,cy,scale){
 let W=1440,H=1440,zbuf=new Float32Array(W*H).fill(-100),buf=new Array(W*H).fill([229,240,251])
 let right=[Math.cos(yaw),0,-Math.sin(yaw)],eye=[Math.sin(yaw)*Math.cos(pitch),Math.sin(pitch),Math.cos(yaw)*Math.cos(pitch)],up=cross(eye,right)
 for(let [model,offset] of items)for(let p of model)for(let [c,...tri] of p.faces){
  let [a,b,d]=tri,n=unit(cross(sub(b,a),sub(d,a)))
  if(dot(n,eye)<=0)continue
  let rgb=mul(colors[c],.764+.309*Math.max(0,dot(unit([-.48,.9,.62]),n))+.06*dot(n,eye))
  let pts=tri.map(v=>{let w=sub(add(v,offset),[0,cy,0]);return [720+scale*dot(w,right),720-scale*dot(w,up),dot(w,eye)]})
  let [A,B,C]=pts,U=sub(B,A),V=sub(C,A),det=U[0]*V[1]-V[0]*U[1]
  let lo=i=>Math.max(0,Math.floor(Math.min(...pts.map(v=>v[i])))),hi=i=>Math.min(1439,Math.ceil(Math.max(...pts.map(v=>v[i]))))
  let x1=hi(0),y1=hi(1),x0=lo(0)
  for(let y=lo(1);y<=y1;y++)for(let x=x0;x<=x1;x++){
   let r=((x-A[0])*V[1]-(y-A[1])*V[0])/det,s=((y-A[1])*U[0]-(x-A[0])*U[1])/det
   if(r<0||s<0||r+s>1)continue
   let z=A[2]+r*U[2]+s*V[2],k=y*W+x
   if(z>zbuf[k]){zbuf[k]=z;buf[k]=rgb}
  }
 }
 fs.writeFileSync(name+'.png',png(480,480,(x,y)=>{let a=[0,0,0];for(let i=0;i<9;i++)a=add(a,buf[(y*3+Math.floor(i/3))*W+x*3+i%3]);return mul(a,1/9)}))
}
let origin=[0,0,0]
render('Chicken',[[chicken,origin]],.63,.24,1.72,349)
render('RedCap',[[cap,origin]],.71,.32,.42,458)
render('Fit',[[chicken,origin],[cap,[0,3.34,.38]]],.47,.14,2.2,282)
render('Under',[[cap,origin]],.59,-.71,.27,452)


