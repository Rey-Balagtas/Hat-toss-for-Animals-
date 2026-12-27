// Repack only motion data. Never execute code from the source archive.
import { execFileSync } from 'node:child_process'
import { writeFileSync, mkdirSync } from 'node:fs'
import { zstdCompressSync } from 'node:zlib'
import assert from 'node:assert/strict'

const archive = process.argv[2]
assert(archive, 'Pass the path to Roblox-Animations-by-fwjelaa.zip')
const clips = {}
for (const rig of ['R6','R15']) {
  clips[rig] = {}
  const names = ['Idle','Run','HitReact','M1_1','M1_2','M1_3','M1_4']
  if (rig === 'R6') names.push('Walk','Jump','Fall','Land')
  for (const name of names) {
    const key = rig+'_'+name
    const source = JSON.parse(execFileSync('tar',['-xOf',archive,'Roblox-Animations-by-fwjelaa/out/'+key+'.json']))
    assert.equal(source.rig,rig)
    const joints = Object.keys(source.parents)
    const tracks = {}
    for (const joint of joints) {
      tracks[joint] = source.keyframes.filter(f=>f.poses[joint]).map(({time,poses},i,all)=>{
        assert(i===0 ? time===0 : time>all[i-1].time)
        const cf = poses[joint].cf
        assert(cf.length===12 && cf.every(Number.isFinite))
        return [time,...cf]
      })
    }
    clips[rig][name] = {tracks,duration:source.keyframes.at(-1).time}
  }
}
mkdirSync('assets/Motion',{recursive:true})
writeFileSync('assets/Motion/Clips.zst',zstdCompressSync(JSON.stringify(clips)))
