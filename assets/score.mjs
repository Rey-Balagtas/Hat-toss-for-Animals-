import {mkdirSync, writeFileSync} from 'node:fs'
const out=new URL('./audio/',import.meta.url)
mkdirSync(out,{recursive:true})
const sr=44100, pi=Math.PI
let seed=141
function wav(name,seconds,arrange){
 const n=Math.round(sr*seconds), mix=new Float32Array(n)
 function tone(at,dur,freq,amp,slide=0,noise=0,decay=4){
  let last=0
  for(let i=0;i<sr*dur;i++){
   const t=i/sr,u=t/dur,j=(Math.round(at*sr)+i)%n
   seed=(Math.imul(1664525,seed)+1013904223)>>>0
   last=.6*last+.4*(seed/2147483648-1)
   const p=2*pi*t*(freq+slide*u/2)
   const env=Math.min(1,t*350,(1-u)*40)*Math.exp(-decay*u)
   mix[j]+=amp*env*((1-noise)*(.84*Math.sin(p)+.16*Math.sin(2*p)) +noise*last)
  }
 }
 arrange(tone)
 const b=Buffer.alloc(44+n*2)
 b.write('RIFF');b.writeUInt32LE(b.length-8,4);b.write('WAVEfmt ',8)
 b.writeUInt32LE(16,16); b.writeUInt16LE(1,20);b.writeUInt16LE(1,22)
 b.writeUInt32LE(sr,24);b.writeUInt32LE(sr*2,28);b.writeUInt16LE(2,32);b.writeUInt16LE(16,34)
 b.write('data',36);b.writeUInt32LE(n*2,40)
 mix.forEach((x,i)=>b.writeInt16LE(Math.round(31500*Math.tanh(x)),44+i*2))
 writeFileSync(new URL(name+'.wav',out),b)
}
const hz=k=>440*2**((k-69)/12)
for(const quiet of [false,true]){
 const beat=60/116
 wav(quiet?'Aim':'Lobby',64*beat,t=>{
  for(let bar=0;bar<16;bar++){
   const chord=[[48,55,59,64],[45,52,55,60],[41,48,52,57],[43,50,53,59]][bar%4]
   const start=bar*4*beat
   for(const k of chord)t(start,beat*3.9,hz(k+12),.055,0,0,1.75)
   for(const a of [0,1.5,2.5])t(start+beat*a,.38,hz(chord[0]-12+(a===2.5?7:0)),quiet?.1:.25,-3)
   if(quiet)continue
   for(let j=0;j<8;j++){
    const at=start+beat*j/2
    if(j%4===0)t(at,.16,132,.24,-97)
    if(j%4===2)t(at,.095,350,.29,-90,.8)
    t(at+.02,.063,7100,.116,0,.97)
    const idx=[0,2,-1,3,1,-1,2,-1][(j+bar%2)%8]
    if(idx>=0)t(at,.31,hz(chord[idx]+(bar%4===3?24:12)),.16)
   }
   if(bar%4===2)for(const [j,k] of [76,79,81,76].entries())t(start+beat*(2+j*.45),.2,hz(k),.11,22)
  }
 })
}
const fx={Grip:[.13,720,-410,.83],Wind:[1.01,200,790,.62],Release:[.34,1200,-910,.92],Pop:[.23,380,970,.03],Tick:[.079,1280,-440,.2],Tok:[.19,330,-152,.27],Zip:[.26,527,954,.7],Puff:[.32,172,-93,.88],Step:[.12,202,-70,.68],Flight:[1.21,320,620,.95]}
for(const [name,[d,f,s,m]] of Object.entries(fx))wav(name,d,t=>t(0,d,f,.75,s,m,name==='Wind'?1:4))
for(const [name,notes] of Object.entries({Crown:[48,60,67,72,76,83],Ping:[84,91],Bird:[91,95,91],Bell:[81,88,93]})){
 wav(name,1.2,t=>notes.forEach((k,i)=>t(i*.073,name==='Bird'?.134:.82,hz(k),.24,name==='Bird'?215:0)))
}
