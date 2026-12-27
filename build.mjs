
import { readFileSync, writeFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import assert from 'node:assert/strict'

process.chdir(fileURLToPath(new URL('.', import.meta.url)))
const capacity = Number(readFileSync('src/Rules.lua','utf8').match(/players=(\d+)/)[1])
assert.equal(capacity,6)
let id = 0
function item(type, name, children = '', properties = '') {
  return `<Item class="${type}" referent="RBX${++id}">
<Properties><string name="Name">${name}</string>${properties}</Properties>
${children}</Item>\n`
}
function script(type, name, file) {
  const code = readFileSync('src/' + file + '.lua', 'utf8').replaceAll('\r\n', '\n')
  assert(!code.includes(']]>'))
  return item(type, name, '', `<ProtectedString name="Source"><![CDATA[${code}]]></ProtectedString>`)
}
const place = `<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" version="4">
<External>null</External><External>nil</External>
` + item('Workspace', 'Workspace', '', '<bool name="StreamingEnabled">false</bool>') +
  item('Players','Players','',`<int name="MaxPlayersInternal">${capacity}</int>`) +
  item('Lighting', 'Lighting', '', '<token name="Technology">1</token><float name="Brightness">2</float><bool name="GlobalShadows">true</bool><string name="TimeOfDay">14:00:00</string>') +
  item('ReplicatedStorage', 'ReplicatedStorage', ['Rules','Art','Audio','Motion','Director','Skin','CatchUI','UI'].map(n=>script('ModuleScript',n,n)).join('') +
    item('ModuleScript','MotionData','',`<ProtectedString name="Source">return "${readFileSync('assets/Motion/Clips.zst').toString('base64')}"</ProtectedString>`) +
    item('ModuleScript','HudAtlas','',`<ProtectedString name="Source">return "${readFileSync('assets/Hud/Atlas.zst').toString('base64')}"</ProtectedString>`)) +
  item('ServerScriptService','ServerScriptService',script('ModuleScript','Profiles','Profiles') + script('ModuleScript','Landmarks','Landmarks') + script('ModuleScript','World','World') + script('Script','Game','Game.server')) +
  item('StarterPlayer','StarterPlayer',item('StarterPlayerScripts','StarterPlayerScripts',script('LocalScript','Play','Play.client'))) +
  '</roblox>\n'
const path = 'HatToss.rbxlx'
if (process.argv.includes('--check')) {
  assert.equal(readFileSync(path,'utf8').replaceAll('\r\n','\n'), place, 'Rebuild with node build.mjs')
} else writeFileSync(path, place)
console.log(path, Buffer.byteLength(place), 'bytes')
