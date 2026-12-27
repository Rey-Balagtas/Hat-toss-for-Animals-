-- Hat Toss client artwork. Disable and restart Play to restore the original look.
local V,F,B=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromHex
local lighting=game:GetService("Lighting")
local plr=game.Players.LocalPlayer
local world=workspace:WaitForChild("HatThrowWorld")
local plaza=world:WaitForChild("Plaza")
local field=world:WaitForChild("AnimalField")
local plots=world:WaitForChild("Plots")
plots:WaitForChild("Plot6")
local hud=plr:WaitForChild("PlayerGui"):WaitForChild("HatThrowUI"):WaitForChild("HUD")
if workspace:FindFirstChild("MapVisuals") then return end
local art=Instance.new("Folder")
art.Name="MapVisuals"
art.Parent=workspace
local function part(name,pos,size,color)
 local p=Instance.new("Part")
 p.Name=name p.Size=size p.Position=pos p.Color=rgb(color)
 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
 p.CastShadow=false p.Material=Enum.Material.SmoothPlastic
 p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
 p.Parent=art
 return p
end
local function effect(kind)
 local fx=lighting:FindFirstChildOfClass(kind)
 if not fx then fx=Instance.new(kind) fx.Name="HatDaylight" fx.Parent=lighting end
 return fx
end
local bloom=effect("BloomEffect")
bloom.Intensity=.16 bloom.Size=18 bloom.Threshold=1.1
local cc=effect("ColorCorrectionEffect")
cc.Saturation=.035 cc.Contrast=.035 cc.Brightness=.008
lighting.ShadowSoftness=.55
local stud="rbxassetid://7447638591"
local function texture(p,face,fade)
 local t=Instance.new("Texture")
 t.Name="LawnStuds" t.Texture=stud t.Face=Enum.NormalId[face]
 t.StudsPerTileU=1 t.StudsPerTileV=1 t.Transparency=fade
 t.Parent=p
end
local lawn={"61DB32","57CF2B"}
local function grass(p)
 local v=p.Position
 p.Color=rgb(lawn[1+math.floor((v.X+v.Z)/10)%2])
 texture(p,"Top",.48)
end
for _,p in plaza:GetChildren() do
 if p:IsA("BasePart") then
  local v,s=p.Position,p.Size
  if s==V(10,2,10) and v.Z<110 then grass(p)
  elseif s==V(2,.1,2) then
   p.Color=rgb((v.X+v.Z)%4==0 and "FFBC15" or "FFE451") texture(p,"Top",.6)
  elseif s==V(44,.05,.45) then p.Color=rgb("FFFBD7")
  elseif s==V(1.72,.9,8) then texture(p,"Top",.55) texture(p,"Back",.54) end
 end
end
-- Only the clean Part geometry from Lemon's Dogwood and Small Birch.
local trees={{{1,1,1,1.5,6.5,-2,1,0,0,0,1,0,0,0,1,0x6c584b},{2,1,1,2,7.5,-3,1,0,0,0,1,0,0,0,1,0x6c584b},{2,1,1,1,4.5,1,1,0,0,0,1,0,0,0,1,0x564236},{2,1,1,3,5.5,1,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,1,3.5,5.5,0,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,1,0.5,3.5,0,1,0,0,0,1,0,0,0,1,0x564236},{1,1,1,0.5,5.5,-2,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,3,-0.5,8.5,0,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,2,-0.5,9.5,-1.5,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,1,0.5,7.5,0,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,2,1.5,8.5,0.5,1,0,0,0,1,0,0,0,1,0x6c584b},{2,2,1,2,10,0,1,0,0,0,1,0,0,0,1,0x564236},{1,8,1,-0.5,4,0,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,1,-0.5,4.5,-1,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,1,1.5,5.5,2,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,1,2.5,6.5,3,1,0,0,0,1,0,0,0,1,0x6c584b},{2,1,1,-2,5.5,-1,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,3,-1.5,6.5,-3,1,0,0,0,1,0,0,0,1,0x6c584b},{1,2,1,-2.5,8,-2,1,0,0,0,1,0,0,0,1,0x6c584b},{1,2,1,-1.5,10,0,1,0,0,0,1,0,0,0,1,0x6c584b},{1,2,1,-1.5,11,1,1,0,0,0,1,0,0,0,1,0x564236},{2,1,1,-2,7.5,0,1,0,0,0,1,0,0,0,1,0x6c584b},{3,1,1,-3.5,8.5,0,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,1,-1.5,4.5,1,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,2,-1.5,5.5,2.5,1,0,0,0,1,0,0,0,1,0x564236},{1,3,1,-2.5,6.5,2,1,0,0,0,1,0,0,0,1,0x564236},{1,0.4,1,-0.5,0.2,-1,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,1,-3.5,8.5,-2,1,0,0,0,1,0,0,0,1,0x6c584b},{1,1,1,-1.5,4.5,4,1,0,0,0,1,0,0,0,1,0x6c584b},{4,1,1,6,5.5,0,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,1,7,8.5,1,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,1,7.5,8.5,2,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,1,6.5,8.5,0,1,0,0,0,1,0,0,0,1,0x828a5d},{1,2,1,5.5,11,-1,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,1,6.5,10.5,-1,1,0,0,0,1,0,0,0,1,0x828a5d},{3,1,1,5.5,5.5,1,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,2,4.5,9.5,0.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,1,4.5,10.5,0,1,0,0,0,1,0,0,0,1,0x828a5d},{4,1,1,4,5.5,-2,1,0,0,0,1,0,0,0,1,0x7f8e64},{4,1,1,5,5.5,-1,1,0,0,0,1,0,0,0,1,0x7f8e64},{3,1,1,4.5,5.5,4,1,0,0,0,1,0,0,0,1,0x7f8e64},{4,1,2,3,5.5,5.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,7,4.5,7.5,-2,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,1,3.5,7.5,-3,1,0,0,0,1,0,0,0,1,0x828a5d},{4,1,3,4,8.5,1,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,3,3.5,7.5,1,1,0,0,0,1,0,0,0,1,0x828a5d},{4,1,2,4,8.5,-1.5,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,2,5.5,7.5,-2.5,1,0,0,0,1,0,0,0,1,0x828a5d},{4,1,2,3,8.5,-3.5,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,9,3,9.5,-1,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,2,2.5,9.5,4.5,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,5,3.5,10.5,0,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,4,4,11.5,-1.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,2,4.5,9.5,-2.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{2,1,2,3,12.5,-1.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{4,1,3,0,4.5,-4,1,0,0,0,1,0,0,0,1,0x7f8e64},{3,1,1,0.5,5.5,-3,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,1,-0.5,5.5,-4,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,2,2.5,4.5,-3.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{2,1,1,-1,5.5,-2,1,0,0,0,1,0,0,0,1,0x7f8e64},{2,1,1,4,5.5,-3,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,1,3.5,5.5,-4,1,0,0,0,1,0,0,0,1,0x828a5d},{1,2,1,1.5,6,4,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,2,0,6.5,3.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{3,1,1,0.5,7.5,3,1,0,0,0,1,0,0,0,1,0x828a5d},{3,1,1,-0.5,7.5,4,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,1,3.5,4.5,-5,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,1,4.5,4.5,-4,1,0,0,0,1,0,0,0,1,0x7f8e64},{2,1,3,3,7.5,-5,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,3,2,8.5,-6,1,0,0,0,1,0,0,0,1,0x7f8e64},{2,1,2,0,8.5,-5.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{3,1,5,1.5,10.5,4,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,2,0,9.5,5.5,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,10,0.5,11.5,-1.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,2,2,1.5,12,0.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{2,1,2,2,11.5,-1.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{4,1,3,0,9.5,-4,1,0,0,0,1,0,0,0,1,0x7f8e64},{2,1,2,-1,10.5,-3.5,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,4,0,12.5,-3.5,1,0,0,0,1,0,0,0,1,0x828a5d},{4,1,1,0,12.5,-3,1,0,0,0,1,0,0,0,1,0x828a5d},{2,2,1,-1,13,-4,1,0,0,0,1,0,0,0,1,0x7f8e64},{2,1,1,-1,12.5,-6,1,0,0,0,1,0,0,0,1,0x828a5d},{9,1,2,-1.5,8.5,2.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{5,1,1,-2.5,8.5,4,1,0,0,0,1,0,0,0,1,0x7f8e64},{3,1,2,-1.5,4.5,5.5,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,3,-3.5,4.5,4,1,0,0,0,1,0,0,0,1,0x7f8e64},{2,1,6,-4,5.5,0.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{2,1,7,-4,6.5,3,1,0,0,0,1,0,0,0,1,0x7f8e64},{2,1,5,-4,7.5,2,1,0,0,0,1,0,0,0,1,0x828a5d},{1,2,2,-3.5,8,5.5,1,0,0,0,1,0,0,0,1,0x828a5d},{4,1,1,-2,6.5,7,1,0,0,0,1,0,0,0,1,0x7f8e64},{3,1,1,-1.5,7.5,6,1,0,0,0,1,0,0,0,1,0x828a5d},{2,2,1,-2,9,5,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,1,-1.5,5.5,-5,1,0,0,0,1,0,0,0,1,0x828a5d},{4,1,2,-2,6.5,-5.5,1,0,0,0,1,0,0,0,1,0x828a5d},{3,1,1,-2.5,6.5,-7,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,1,-3.5,6.5,-4,1,0,0,0,1,0,0,0,1,0x828a5d},{9,1,2,-2.5,11.5,4.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,3,-2.5,9.5,-3,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,1,-3,10.5,-2,1,0,0,0,1,0,0,0,1,0x828a5d},{7,1,2,-3.5,9.5,2.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{2,1,1,-3,9.5,1,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,1,-3,9.5,-1,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,1,-3,11.5,0,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,2,-4,11.5,1.5,1,0,0,0,1,0,0,0,1,0x828a5d},{6,1,1,-3,11.5,3,1,0,0,0,1,0,0,0,1,0x828a5d},{3,1,2,-2.5,12.5,2.5,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,2,-2,12.5,-4.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{5,1,3,-3.5,10.5,5,1,0,0,0,1,0,0,0,1,0x828a5d},{7,1,1,-3.5,10.5,3,1,0,0,0,1,0,0,0,1,0x828a5d},{4,1,1,-4,10.5,2,1,0,0,0,1,0,0,0,1,0x828a5d},{2,1,3,-5,4.5,2,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,1,-4.5,3.5,4,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,7,-5.5,5.5,2,1,0,0,0,1,0,0,0,1,0x828a5d},{1,2,1,-4.5,8,5,1,0,0,0,1,0,0,0,1,0x828a5d},{4,1,2,-5,9.5,-2.5,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,3,-4.5,9.5,5,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,1,-6.5,4.5,2,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,5,-6.5,5.5,2,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,1,-6.5,4.5,-2,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,2,-7.5,5.5,2.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,4,-5.5,6.5,2.5,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,2,-6.5,6.5,2.5,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,2,-5.5,7.5,3.5,1,0,0,0,1,0,0,0,1,0x828a5d},{1,2,4,-5.5,8,-0.5,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,2,-6.5,7.5,-0.5,1,0,0,0,1,0,0,0,1,0x828a5d},{3,1,2,-6.5,9.5,-1.5,1,0,0,0,1,0,0,0,1,0x828a5d},{1,2,1,-5.5,9,-4,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,1,-6.5,8.5,2,1,0,0,0,1,0,0,0,1,0x828a5d},{1,1,1,-5.5,10.5,1,1,0,0,0,1,0,0,0,1,0x7f8e64},{1,1,1,-6.5,9.5,4,1,0,0,0,1,0,0,0,1,0x828a5d}},{{1,0.4,2,0,6,-1.7,1,0,0,0,0,1,0,-1,0,0x506d54},{1,0.4,2,0.5,4.5,-1.7,0,0,-1,1,0,0,0,-1,0,0x506d54},{1,3,1,-1,5.5,-1,1,0,0,0,1,0,0,0,1,0x506d54},{1,4,2,1,5,-0.5,1,0,0,0,1,0,0,0,1,0x506d54},{1,0.4,1,-1.7,5.5,-1,0,-1,0,1,0,0,0,0,1,0x506d54},{1,0.4,1,1.7,3.5,-1,0,1,0,0,0,-1,-1,0,0,0x506d54},{1,1,1,1,7.5,-0,1,0,0,0,1,0,0,0,1,0x506d54},{1,5,1,0,6.5,-0,1,0,0,0,1,0,0,0,1,0x506d54},{1,2,1,-1,7,-0,1,0,0,0,1,0,0,0,1,0x506d54},{1,3,1,-1,4.5,-0,1,0,0,0,1,0,0,0,1,0x506d54},{1,4,3,0,5,-0,1,0,0,0,1,0,0,0,1,0x506d54},{2,0.4,1,-1.7,6,-0,0,-1,0,1,0,0,0,0,1,0x506d54},{2,0.4,1,1.7,5.5,0.5,0,1,0,0,0,-1,-1,0,0,0x506d54},{1,0.4,1,0,1.2,-0,0,0,-1,0,1,0,1,0,0,0xcdcdcd},{1,0.4,1,0,1.6,-0,0,0,-1,0,1,0,1,0,0,0xcdcdcd},{1,0.4,1,0,2,-0,1,0,0,0,1,0,0,0,1,0xcdcdcd},{1,0.4,1,0,2.4,-0,0,0,-1,0,1,0,1,0,0,0xcdcdcd},{1,0.4,1,0,2.8,-0,-1,0,0,0,1,0,0,0,-1,0xcdcdcd},{1,0.6,1,0,0.3,-0,1,0,0,0,1,0,0,0,1,0xa3a2a5},{1,3,1,1,5.5,1,1,0,0,0,1,0,0,0,1,0x506d54},{1,0.4,1,0,0.8,-0,1,0,0,0,1,0,0,0,1,0xcdcdcd},{1,0.4,1,0,2.5,0.7,0,0,1,1,0,0,0,1,0,0x506d54},{1,4,1,-1,4,1,1,0,0,0,1,0,0,0,1,0x506d54},{1,0.4,1,1,4.5,1.7,0,0,1,1,0,0,0,1,0,0x506d54},{2,0.4,1,-1,4,1.7,0,0,1,1,0,0,0,1,0,0x506d54},{1,0.4,2,0.5,5.5,1.7,0,0,1,1,0,0,0,1,0,0x506d54},{1,0.4,1,-1.7,4.5,1,0,-1,0,1,0,0,0,0,1,0x506d54}}}
local function tree(id,x,y,z,k,leaf)
 for _,row in trees[id] do
  local tint=row[16]
  local leaves=tint==0x828a5d or tint==0x7f8e64 or tint==0x506d54
  local p=part("Grove",V(),V(row[1],row[2],row[3])*k,leaves and leaf or "824D31")
  p.CFrame=F(x,y,z)*F(row[4]*k,row[5]*k,row[6]*k,table.unpack(row,7,15))
  if not leaves then p.Color=Color3.fromRGB(math.floor(tint/65536),math.floor(tint/256)%256,tint%256)
  elseif tint==0x828a5d then p.Color=p.Color:Lerp(rgb("492357"),.11) end
  if leaves and p.Size.X*p.Size.Z>3 then texture(p,"Top",.65) end
 end
end
local function flowers(x,y,z)
 for j=-1,1 do
  local p=part("LedgeBloom",V(x+j*.8,y+.29,z+.35*math.abs(j)),V(.8,.5,.8),"FFFFFF")
  local mesh=Instance.new("SpecialMesh")
  mesh.MeshType=Enum.MeshType.FileMesh mesh.MeshId="rbxassetid://1683223509"
  mesh.TextureId="rbxassetid://1683288419" mesh.Scale=V(.046,.046,.046)
  mesh.Parent=p
 end
end
local function habitat(limit)
 for _,p in field:GetChildren() do
  if not p:IsA("BasePart") then continue end
  local v,s=p.Position,p.Size
  local j=math.floor(-v.Z/10)
  if s==V(12,6,9) then
   p.LocalTransparencyModifier=1
   local cloud=part("Skyline",V(math.sign(v.X)*78,v.Y+18,v.Z),V(9,3,6),"FFFFFF")
   cloud.Transparency=.19
  elseif j>=0 and j<limit then
   local face=v.X>0 and "Left" or "Right"
   if s==V(10,2,10) then
    if j<5 then grass(p) elseif j<16 then texture(p,"Top",.72) end
   elseif s==V(14,20,10) then
    if j<10 then p.Color=rgb("87492E") end
    if j<16 then texture(p,face,.55) end
   elseif s==V(15,3,10) or s==V(14,3,10) or math.abs(s.X-1.6)<.01 and v.Y>0 then
    if j<5 then p.Color=rgb(v.Y>12 and "82EC42" or "59D930") end
    if j<12 then texture(p,face,.59) texture(p,"Top",.63) end
   elseif v.Y>20 and s.X>=3 and j<8 then texture(p,"Top",.68) texture(p,"Back",.68) end
  end
 end
 for _,side in {-1,1} do
  for j=0,limit-1 do
   local z=-5-10*j
   local color=j<5 and "68E632" or j<10 and "64EBC5" or j<15 and "FFA9CF" or "FFCE71"
   if j<20 and j%3~=2 then
    local lip=part("Overhang",V(side*49.5,9.7,z),V(1.8,1.8,9.9),color)
    texture(lip,side==1 and "Left" or "Right",.57)
   end
   if j%2==0 and j<10 then
    part("EarthShelf",V(side*49.75,2,z),V(1,3.6,5),"9B5937")
    part("EarthStep",V(side*49.75,4,z+1),V(1,1.5,3),"995431")
    flowers(side*51,12.5,z-1)
    flowers(side*55,15.5,z+1)
   end
  end
  tree(1,side*59,15.5,-5,.49,side==1 and "FFACD4" or "78E849")
  tree(2,side*65,18.5,-22,1.14,"A8EE55")
  tree(2,side*68,18.5,-25,.88,"64DC44")
  flowers(side*42,-9,-13)
  flowers(side*43,-9,-37)
 end
end
habitat(20)
-- Keep the live plate and the trigger untouched. This glow shares the trim's center.
local edge=part("ReleaseTrim",V(0,.422,4),V(44,.024,.32),"FFFEE5")
edge.Material=Enum.Material.Neon
for _,p in field:GetChildren() do
 if p:IsA("BasePart") and p.Size.X==100 and p.Position.Z==0 and p.Material==Enum.Material.Neon then p.LocalTransparencyModifier=1 end
end
local function disc(name,pos,r,h,tint)
 local o=part(name,pos,V(h,2*r,2*r),tint)
 o.Shape=Enum.PartType.Cylinder o.CFrame=F(pos)*B(0,0,math.pi/2)
 return o
end
for _,plot in plots:GetChildren() do
 for _,p in plot:GetChildren() do
  if not p:IsA("Part") then continue end
  if p.Shape==Enum.PartType.Cylinder and math.abs(p.Size.Y-6.52)<.02 then
   local pos=p.Position*V(1,0,1)
   disc("PadLight",pos+V(0,.153,0),3.18,.02,"64FAFF").Material=Enum.Material.Neon
   local glass=disc("Pool",pos+V(0,.21,0),2.9,.018,"52E6FA")
   glass.Transparency=.35
   disc("HatMark",pos+V(0,.24,0),.91,.02,"F4FEFF")
   local brim=disc("HatMark",pos+V(0,.266,.68),.73,.02,"FFF3A6")
   brim.Size=V(.02,1.63,1.05)
   disc("HatMark",pos+V(0,.28,0),.72,.02,"2888D7")
   part("HatStripe",pos+V(0,.31,.32),V(1.35,.025,.15),"FFFFFF")
  elseif p.Size==V(.68,2.5,.68) then p.Color=rgb("944B29")
  elseif p.Size==V(.82,.22,.82) then p.Color=rgb("FFC572") end
 end
end
local function topHat(pos)
 disc("DisplayBrim",pos,1.12,.17,"3E236D")
 disc("DisplayCrown",pos+V(0,.67,0),.79,1.22,"4B2684")
 disc("DisplayRibbon",pos+V(0,.28,0),.81,.25,"FFD04A")
end
for _,side in {-1,1} do
 topHat(V(side*51,3.2,5))
 for j=0,5 do
  local z=11+j*22
  local h=10+(j%3)*2
  local rock=part("PlazaBluff",V(side*98,h/2-1,z),V(14,h+2,22),"87492E")
  texture(rock,side==1 and "Left" or "Right",.65)
  part("PlazaRim",V(side*98,h,z),V(15,3,22),"62D930")
  for k=-1,1 do
   part("PlazaTurf",V(side*91,h-1,z+6*k),V(1.5,4+(j+k)%3,5.9),"5ACA32")
  end
  if j%2==0 then flowers(side*80,0,z+3) end
 end
 for j=0,11 do
  local z=j*11
  local color=j%5==1 and "FF9FCD" or j%3==0 and "9AE54D" or "4ACA40"
  for _,p in plaza:GetChildren() do
   if not p:IsA("Part") or p.Position.X~=side*83 or p.Position.Z~=z or p.Position.Y<4 then continue end
   p.Color=rgb(color)
   if j%3~=0 then p.LocalTransparencyModifier=1 end
  end
  if j%3~=0 then
   local k=j%3==1 and .89 or 1.1
   for n=0,2 do
    local w=(7-1.42*n)*k
    local leaf=part("Canopy",V(side*83,4.4+n*1.6*k,z),V(w,2.3*k,w),color)
    leaf.CFrame*=B(0,n*.26,0)
    if n==2 then texture(leaf,"Top",.66) end
   end
  end
 end
 for j=5,18 do
  local z=-5-10*j
  if j%2==0 then flowers(side*52,12.5,z) end
  if j==6 or j==8 or j==10 then
   local color=j==10 and "FF9EC6" or "73E8B0"
   local pos=V(side*59,15.5,z)
   part("Sapling",pos+V(0,2,0),V(1,4,1),"84522E")
   for h=0,2 do part("MintCrown",pos+V(0,4+1.45*h,0),V(5-h,1.8,5-h),color) end
  end
 end
end
-- Only style existing controls. Extra artwork is noninteractive.
local function badge(parent,text,color)
 local b=Instance.new("TextLabel")
 b.Name="StatBadge" b.Text=text b.Font=Enum.Font.GothamBlack b.TextScaled=true
 b.Active=false b.Selectable=false b.Interactable=false
 b.TextColor3=rgb("FFFFFF") b.TextStrokeTransparency=0
 b.BackgroundColor3=rgb(color) b.AnchorPoint=Vector2.new(0,.5)
 b.Size=UDim2.fromScale(.115,.78) b.Position=UDim2.fromScale(0,.5)
 Instance.new("UIAspectRatioConstraint",b).AspectRatio=1
 Instance.new("UICorner",b).CornerRadius=UDim.new(1,0)
 local line=Instance.new("UIStroke",b)
 line.ApplyStrokeMode=Enum.ApplyStrokeMode.Border line.Thickness=2 line.Color=rgb("16122A")
 b.Parent=parent
end
for _,name in {"Money","Range"} do
 local label=hud:WaitForChild(name)
 local cash=name=="Money"
 label.Position=UDim2.fromScale(.18,cash and .90 or .79)
 label.Size=UDim2.fromScale(.24,cash and .108 or .064)
 label.TextColor3=rgb(cash and "90FF80" or "FFE465")
 badge(label,cash and "$" or "",cash and "16BE63" or "FE9C18")
 if not cash then
  for j,diam in ipairs({.77,.5,.25}) do
   local ring=Instance.new("Frame")
   ring.AnchorPoint=Vector2.new(.5,.5) ring.Position=UDim2.fromScale(.5,.5)
   ring.Size=UDim2.fromScale(diam,diam) ring.BackgroundColor3=rgb(j==2 and "DA3F21" or "FFFFFF")
   ring.BorderSizePixel=0 ring.Active=false ring.Interactable=false ring.Selectable=false
   Instance.new("UICorner",ring).CornerRadius=UDim.new(1,0)
   ring.Parent=label.StatBadge
  end
 end
 label.StatBadge.Position=UDim2.fromScale(-.164,.5)
end
local colors={Hats="FF6842",Index="16D5FA",Pen="FF599B",Settings="3698F6"}
for name,color in colors do
 local button=hud:WaitForChild(name)
 button.BackgroundColor3=rgb(color)
 button.UIStroke.Color=rgb("130E20")
 button.UIStroke.Thickness=math.clamp(hud.AbsoluteSize.Y/225,2,5)
 button.UICorner.CornerRadius=UDim.new(.19,0)
 local g=button.UIGradient
 g.Rotation=90
 g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.new(1,1,1)),ColorSequenceKeypoint.new(.6,Color3.new(.96,.93,1)),ColorSequenceKeypoint.new(1,Color3.new(.55,.62,.92))})
 local caption=button:FindFirstChild("Caption")
 if not caption then
  caption=Instance.new("TextLabel") caption.Name="Caption" caption.Text="Settings"
  caption.Font=Enum.Font.GothamBlack caption.TextScaled=true caption.BackgroundTransparency=1
  caption.AnchorPoint=Vector2.new(.5,.5) caption.Parent=button
  local line=Instance.new("UIStroke",caption) line.Thickness=2
 end
 caption.Position=UDim2.fromScale(.5,.91) caption.Size=UDim2.fromScale(1.18,.31)
 caption.TextColor3=rgb("FFFFFF") caption.Active=false caption.Interactable=false caption.ZIndex=3
 local icon=button:FindFirstChild("Icon")
 if icon then
  icon.Position=UDim2.fromScale(.5,.393) icon.Size=UDim2.fromScale(.72,.64)
  if name=="Settings" then icon.Text="⚙" end
  icon.Active=false icon.Interactable=false
 end
end

