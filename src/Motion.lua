-- The archive stores sparse, joint-local keyframes. Sample on the same clock as the hat.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local encoding=game:GetService("EncodingService")
local packed=encoding:Base64Decode(buffer.fromstring(require(script.Parent:WaitForChild("MotionData"))))
local clips=game:GetService("HttpService"):JSONDecode(buffer.tostring(encoding:DecompressBuffer(packed,Enum.CompressionAlgorithm.Zstd)))
for _,rig in clips do
 for _,clip in rig do
  for _,track in clip.tracks do
   for i,key in track do track[i]={key[1],CFrame.new(table.unpack(key,2,13))} end
  end
 end
end
local M={}
local V,F,B=Vector3.new,CFrame.new,CFrame.Angles
local function sample(track,t)
 local left,right=1,#track
 if t>=track[right][1] then return track[right][2] end
 while right-left>1 do
  local i=math.floor((left+right)/2)
  if track[i][1]<=t then left=i else right=i end
 end
 local a,b=track[left],track[right]
 return a[2]:Lerp(b[2],math.clamp((t-a[1])/(b[1]-a[1]),0,1))
end
function M.sample(rig,name,joint,u)
 local clip=clips[rig][name]
 return sample(clip.tracks[joint],clip.duration*u)
end
local actors={}
local function bind(char)
 if actors[char] then return actors[char] end
 local a={joints={},base={},stride=0,clock=0,blend=0,combo=1}
 actors[char]=a
 local function add(o)
  if o:IsA("Motor6D") or o:IsA("AnimationConstraint") then a.joints[o]=true end
 end
 for _,o in char:GetDescendants() do add(o) end
 a.add=char.DescendantAdded:Connect(add)
 a.remove=char.DescendantRemoving:Connect(function(o) a.joints[o]=nil a.base[o]=nil end)
 return a
end
local function restore(a)
 for j,cf in a.base do if j.Parent then j.Transform=cf end end
 table.clear(a.base)
end
local function detach(char)
 local a=actors[char]
 if not a then return end
 restore(a)
 a.add:Disconnect() a.remove:Disconnect()
 actors[char]=nil
end
function M.pose(char,kind,t,reduced)
 local a=bind(char)
 if kind=="Train" and a.kind=="Train" and t<a.t-.4 then a.combo=a.combo%4+1 end
 a.kind=kind a.t=t a.reduced=reduced
end
function M.clear(char)
 local a=actors[char]
 if a then a.kind=nil a.reduced=false a.combo=1 restore(a) end
end
function M.cheer(char)
 if char then bind(char).cheer=os.clock() end
end
function M.spectate(char)
 if char then bind(char).toss=os.clock() end
end
local function smooth(t)
 t=math.clamp(t,0,1)
 return t*t*(3-2*t)
end
-- Express shoulder motion in the parent part's axes, including the rotated R6 shoulder frames.
local function gesture(j,name,arm,twist,bend,reach,celebrate)
 local r=j.C0.Rotation
 local function localTurn(cf) return r:Inverse()*cf*r end
 if name=="RightShoulder" then return localTurn(B(arm,0,.29+.44*reach))
 elseif name=="LeftShoulder" then return localTurn(B(celebrate or .25+math.abs(twist)*1.45,0,-.32-.17*reach))
 elseif name=="RightElbow" then return B(.06+reach*.84,0,0)
 elseif name=="LeftElbow" then return B(.45,0,0)
 elseif name=="RightWrist" then return B(-.31*reach,0,-.21)
 elseif name=="Neck" then return localTurn(B(.45*bend,-.57*twist,0))
 elseif name=="Waist" or name=="RootJoint" then return localTurn(B(-bend,twist,-.11*twist))
 elseif name=="Root" then return F(0,-.15*reach,0)*B(0,twist*.24,0)
 elseif name:find("Knee") then return B(-.44*reach,0,0)
 elseif name:find("Hip") then return localTurn(B(.22*reach,0,0)) end
end
local function animate(char,a,dt)
 local hum=char:FindFirstChildOfClass("Humanoid")
 local root=char:FindFirstChild("HumanoidRootPart")
 if not hum or not root or hum.Health<=0 then return end
 local rig=hum.RigType.Name
 local bank=clips[rig]
 local state=hum:GetState().Name
 local v=root.AssemblyLinearVelocity
 local speed=V(v.X,0,v.Z).Magnitude
 local now=os.clock()
 local kind,t=a.kind,a.t
 if a.toss and now-a.toss<.61 then kind="Throw" t=1.78+(now-a.toss)*2 end
 local reduced=M.reduced or a.reduced
 local airborne=state=="Jumping" or state=="Freefall"
 if airborne and not a.air then a.air=now end
 if not airborne and a.air then
  if now-a.air>.13 then a.land=now end
  a.air=nil
 end
 if reduced or hum.Sit or state=="Swimming" or state=="Climbing" or state=="Ragdoll" then return end
 local walking=speed<10 and bank.Walk~=nil
 local cycle=walking and "Walk" or "Run"
 a.stride=(a.stride+dt*speed/(walking and 5.6 or 7.47))%1
 a.clock=(a.clock+dt/2)%1
 a.blend+=((speed>1 and 1 or 0)-a.blend)*(1-math.exp(-dt*15))
 local clip,u,weight
 local arm,twist,bend,reach,cheer,power
 if kind=="Train" then
  local hit=smooth((t-.16)/.29)*(1-smooth((t-.52)/.41))
  clip="M1_"..a.combo
  u=math.min(t/.95,1) weight=.68*math.sin(u*math.pi)
  if t>.52 and t<.78 then clip="HitReact" u=(t-.52)/.26 weight=.26*math.sin(u*math.pi) end
  arm=2.36-1.09*hit twist=.36-.87*hit bend=.1+.18*hit reach=1-hit power=.83
 elseif kind=="Flip" then
  local tuck=math.sin(math.pi*smooth((t-.08)/.75))
  arm=2.23 twist=0 bend=.59*tuck reach=tuck power=math.sin(math.pi*smooth(t/1.15))
 elseif kind=="Throw" and t<2.96 then
  local wind=smooth((t-.62)/1.14)
  local flick=smooth((t-1.97)/.37)
  reach=wind*(1-flick)
  arm=2.52+.54*wind-1.38*flick twist=.94*wind-1.68*flick bend=-.21*wind+.61*flick
  power=smooth(t/.38)*(1-smooth((t-2.34)/.62))
 elseif kind=="Aim" then
  arm=2.32 twist=.22 bend=.04 reach=.87 power=.83
 elseif a.cheer and now-a.cheer<.94 then
  local f=(now-a.cheer)/.94
  arm=2.74 cheer=2.55 twist=.2*math.sin(2*math.pi*f) bend=-.12 reach=.18
  power=smooth(f/.24)*(1-smooth((f-.61)/.39))
 elseif airborne then
  if not bank.Jump then return end
  clip=v.Y>0 and "Jump" or "Fall"
  u=math.clamp((now-a.air)/(v.Y>0 and .25 or .8),0,1) weight=.85
 elseif a.land and now-a.land<.24 then
  clip=bank.Land and "Land" or "HitReact"
  u=(now-a.land)/.24 weight=math.sin(math.pi*u)*(bank.Land and .8 or .24)
 end
 for j in a.joints do
  local part=j.Part1
  local joint=part and part.Name
  if joint and bank.Idle.tracks[joint] and j.Enabled then
   local base=j.Transform
   local cf=base
   if not airborne then
    local idle=base:Lerp(M.sample(rig,"Idle",joint,a.clock),.31)
    cf=idle:Lerp(M.sample(rig,cycle,joint,a.stride),a.blend*.91)
   end
   if clip then cf=cf:Lerp(M.sample(rig,clip,joint,u),weight) end
   if arm then
    local target=gesture(j,j.Name:gsub(" ",""),arm,twist,bend,reach,cheer)
    if kind=="Throw" then
     local lift=math.sin(math.pi*smooth((t-.85)/1.02))
     local plant=smooth((t-1.5)/.37)*(1-smooth((t-2.34)/.62))
     local r=j.C0.Rotation
     local step=joint=="LeftUpperLeg" or joint=="Left Leg"
     if step then target=r:Inverse()*B(.88*lift+.18*plant,0,-.08*plant)*r
     elseif joint=="LeftLowerLeg" then target=B(-1.15*lift,0,0)
     elseif joint=="RightUpperLeg" or joint=="Right Leg" then target=r:Inverse()*B(-.18*plant,0,.15*plant)*r
     elseif joint=="LowerTorso" then target=F(0,-.19*plant,-.12*plant)*B(-.12*plant,.32*twist,.06*lift) end
    end
    if target then cf=cf:Lerp(target,power) end
   end
   a.base[j]=base
   j.Transform=cf
  end
 end
end
function M.start()
 if M.started then return end
 M.started=true
 local function watch(player)
  player.CharacterAdded:Connect(bind)
  player.CharacterRemoving:Connect(detach)
  if player.Character then bind(player.Character) end
 end
 Players.PlayerAdded:Connect(watch)
 for _,player in Players:GetPlayers() do watch(player) end
 Run.PreAnimation:Connect(function()
  for _,a in actors do restore(a) end
 end)
 Run.PreSimulation:Connect(function(dt)
  for char,a in actors do
   if char.Parent then animate(char,a,dt) elseif not Players:GetPlayerFromCharacter(char) then detach(char) end
  end
 end)
end
return M
