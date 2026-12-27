import {readFileSync,writeFileSync} from "node:fs"
import assert from "node:assert/strict"
const folder=import.meta.url
const sound=readFileSync(new URL("../../src/Audio.lua",folder),"utf8").match(/Starspin="(\d*)"/)[1]
const source=readFileSync(new URL("Starspin.client.lua",folder),"utf8").replace("local AUDIO_ID = 0","local AUDIO_ID = "+(sound||0))
assert(!source.includes("]]>"))
const preview=`<roblox version="4">
<External>null</External><External>nil</External>
<Item class="Workspace" referent="RBX1"><Properties><string name="Name">Workspace</string></Properties></Item>
<Item class="StarterPlayer" referent="RBX2"><Properties><string name="Name">StarterPlayer</string></Properties>
<Item class="StarterPlayerScripts" referent="RBX3"><Properties><string name="Name">StarterPlayerScripts</string></Properties>
<Item class="LocalScript" referent="RBX4"><Properties><string name="Name">Starspin</string>
<ProtectedString name="Source"><![CDATA[${source}]]></ProtectedString>
</Properties></Item></Item></Item></roblox>`
writeFileSync(new URL("../../StarspinPreview.rbxlx",folder),preview)
