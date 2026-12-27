local service=game:GetService("SoundService")
local ids={Lobby="103500676538845",Aim="75277143318659",Starspin="120601649677677",Grip="103884295912960",Wind="77204363630118",Release="115037671140082",Pop="84467672906039",Crown="71960463731743",Ping="111490582663441",Tick="99908230233947",Tok="101369319274477",Zip="129702437335159",Puff="92113479059864",Bird="82630922341950",Bell="90027509517291",Step="131918548981778",Flight="127168244200553"}
local Audio={}
local groups={}
for _,n in ipairs({"Music","Effects","Ambience"}) do
 local g=Instance.new("SoundGroup",service) g.Name=n groups[n]=g
end
local active={}
function Audio.play(key,pitch,group,loop)
 if not ids[key] or ids[key]=="" then return end
 local s=Instance.new("Sound")
 s.SoundId="rbxassetid://"..ids[key]
 s.PlaybackSpeed=pitch or 1 s.SoundGroup=groups[group or "Effects"]
 s.Looped=loop or false s.Name=key s.Parent=service
 s:Play()
 if not loop then
  if #active>=8 then table.remove(active,1):Destroy() end
  table.insert(active,s)
  game:GetService("Debris"):AddItem(s,12)
 end
 return s
end
local lobby=Audio.play("Lobby",1,"Music",true)
local aim=Audio.play("Aim",1,"Music",true)
function Audio.mix(settings,mode,dt,shot)
 groups.Music.Volume=settings.Music and .55 or 0
 groups.Effects.Volume=settings.SFX and .72 or 0
 groups.Ambience.Volume=settings.SFX and .37 or 0
 for _,s in pairs({lobby,aim}) do
  local target=(s==aim and mode=="Aim" or s==lobby and mode~="Aim" and mode~="Throw") and .56 or 0
  if mode=="Throw" and shot and not shot.mix and s==lobby then
   local t=shot.prev or 0
   if t>=7.64 then target=.44
   elseif t>=6.32 then target=0
   elseif t>=2.15 and t<=2.85 then target=.08
   else target=.26 end
  end
  s.Volume+=(target-s.Volume)*math.min(1,dt*(mode=="Throw" and 12 or 5))
 end
end
function Audio.clear()
 for _,s in ipairs(active) do s:Destroy() end
 table.clear(active)
end
return Audio
