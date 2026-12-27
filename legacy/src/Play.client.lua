local Players=game:GetService("Players")
local Store=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local R=require(Store:WaitForChild("Rules"))
local A=require(Store:WaitForChild("Art"))
local Capture=require(Store:WaitForChild("Capture"))
local net=Store:WaitForChild("Toss")
local me=Players.LocalPlayer
local V,CF=Vector3.new,CFrame.new
local function now() return workspace:GetServerTimeNow() end
local function send(...) net:FireServer(...) end
-- One tiny repeating alpha mask for all floors and rock faces.
local tags=game:GetService("CollectionService")
local ok,mask=pcall(function()
 local img=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(64,64)})
 for i=0,1 do
  img:DrawRectangle(Vector2.new(i*32,i*32),Vector2.new(32,32),Color3.new(1,1,1),0,Enum.ImageCombineType.Overwrite)
 end
 return Content.fromObject(img)
end)
local function surface(part)
 local face=part:GetAttribute("Face")
 local soil=face=="Front"
 local tint=soil and Color3.fromRGB(74,26,10) or Color3.fromRGB(8,145,0)
 local alpha=soil and 0.78 or 0.875
 if part:GetAttribute("Gold") then tint=Color3.fromRGB(255,102,0) alpha=0.64 end
 if ok then
  local tex=Instance.new("Texture")
  tex.ColorMapContent=mask
  tex.Face=Enum.NormalId[face]
  tex.Color3=tint
  tex.Transparency=alpha
  if not soil then tex.OffsetStudsV=(part.Position.Z-part.Size.Z/2)%8 end
  tex.StudsPerTileU=8
  tex.StudsPerTileV=8
  tex.Parent=part
 elseif not soil and part.Size.X==72 then
  -- Local fallback for devices without editable image memory.
  local gui=Instance.new("SurfaceGui")
  gui.Face=Enum.NormalId.Top
  gui.PixelsPerStud=4
  gui.LightInfluence=1
  gui.MaxDistance=150
  gui.ClipsDescendants=true
  for i=0,17 do
   for j=i%2,math.ceil(part.Size.Z/4)-1,2 do
    local cell=Instance.new("Frame")
    cell.Size=UDim2.fromOffset(16,16)
    cell.Position=UDim2.fromOffset(i*16,j*16)
    cell.BackgroundColor3=tint
    cell.BackgroundTransparency=alpha
    cell.BorderSizePixel=0
    cell.Parent=gui
   end
  end
  gui.Parent=part
 end
end
tags:GetInstanceAddedSignal("ValleyChecks"):Connect(surface)
for _,part in ipairs(tags:GetTagged("ValleyChecks")) do surface(part) end

-- Keep cosmetic movement local. Each animal has a separate roaming area.
local residents={}
local function register(model)
 residents[model]={origin=model:GetPivot(),slot=model:GetAttribute("Slot")}
end
tags:GetInstanceAddedSignal("PenResident"):Connect(register)
tags:GetInstanceRemovedSignal("PenResident"):Connect(function(m) residents[m]=nil end)
for _,model in ipairs(tags:GetTagged("PenResident")) do register(model) end
local function stroll(t,eye)
 for m,info in pairs(residents) do
  local home=info.origin.Position
  if (home-eye).Magnitude<145 then
   local slot=info.slot
   local depth=m.Parent:GetAttribute("Depth") or 42
   local cycle=t/6+slot*1.71
   local step=math.floor(cycle)
   local f=math.min(1,2*(cycle-step))
   local function waypoint(n)
    return V(3.2*math.sin(n*2.31+slot),0,2.6*math.cos(n*1.84+slot))
   end
   local a,b=waypoint(step),waypoint(step+1)
   local dir=b-a
   local yaw=math.atan2(-dir.X,-dir.Z)
   local turn=math.min(1,(cycle-step)*6)
   local pos=home+V(0,0,(depth-42)*(math.floor((slot-1)/4)+0.5)/3)+a:Lerp(b,f*f*(3-2*f))
   local facing=CFrame.Angles(0,yaw+0.28*math.sin(t+slot)*(f==1 and 1 or 0),0)
   if turn<1 and info.last then facing=info.last:Lerp(facing,turn) else info.last=facing end
   m:PivotTo(CF(pos)*facing)
  end
 end
end
local gui=Instance.new("ScreenGui")
gui.Name="HatToss"
gui.IgnoreGuiInset=true
gui.ResetOnSpawn=false
gui.Parent=me:WaitForChild("PlayerGui")
local navy,teal,white,yellow,red=0x182747,0x087F78,0xFFFBEF,0xFFD453,0xC84949
local function box(parent,text,x,y,w,h,bg,action)
 local b=Instance.new(action and "TextButton" or "TextLabel")
 b.Position=UDim2.fromOffset(x,y)
 b.Size=UDim2.fromOffset(w,h)
 b.BackgroundColor3=A.color(bg)
 b.TextColor3=A.color(bg==yellow and navy or white)
 b.Font=Enum.Font.GothamBold
 b.TextSize=16
 b.Text=text
 b.BorderSizePixel=0
 b.Parent=parent
 local corner=Instance.new("UICorner")
 corner.CornerRadius=UDim.new(0,10)
 corner.Parent=b
 if action then
  local edge=Instance.new("UIStroke")
  edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  edge.Thickness=2
  edge.Color=A.color(0x10203B)
  edge.Parent=b
 end
 if action then b.Activated:Connect(action) end
 return b
end
local function panel(w,h,vertical,offset)
 local f=Instance.new("Frame")
 f.AnchorPoint=Vector2.new(0.5,vertical)
 f.Position=UDim2.new(0.5,0,vertical,offset)
 f.Size=UDim2.fromOffset(w,h)
 f.BackgroundTransparency=1
 f.Parent=gui
 local scale=Instance.new("UIScale")
 scale.Parent=f
 return f,scale
end
local top,ts=panel(760,92,0,52)
local bottom,bs=panel(760,106,1,-14)
top.Visible=false bottom.Visible=false
local loading=box(gui,"Opening your zoo…",0,0,260,52,navy)
loading.Position=UDim2.new(0.5,-130,0.5,-26)
local menu,ms=panel(650,410,0.5,0)
menu.Visible=false
local cash=box(top,"",0,0,225,40,teal)
local gear=box(top,"",232,0,294,40,navy)
local zone=box(top,"",572,0,142,40,navy)
zone.TextSize=13
local notice=box(top,"",58,48,644,36,yellow)
local hint=box(bottom,"",0,0,760,34,navy)
local meter=box(bottom,"",0,36,760,7,navy)
meter.Visible=false
local state,charging,shot,pending,tab,selected,confirm
local stage
local Tween=game:GetService("TweenService")
local function animate(obj,time,props)
 Tween:Create(obj,TweenInfo.new(time,Enum.EasingStyle.Quad),props):Play()
end
local function stroke(obj,w,color)
 local line=Instance.new("UIStroke")
 line.Thickness=w
 line.Color=A.color(color or 0x110D23)
 line.Parent=obj
 return line
end
local function typeface(b,sz)
 b.Font=Enum.Font.FredokaOne
 b.TextSize=sz
 b.TextColor3=A.color(white)
 stroke(b,math.max(1.5,sz*0.09))
 return b
end
local function gradient(b,colors,angle)
 local g=Instance.new("UIGradient")
 g.Color=colors
 g.Rotation=angle or 0
 g.Parent=b
 return g
end
local spectrum=ColorSequence.new({
 ColorSequenceKeypoint.new(0,A.color(0xFF466E)),ColorSequenceKeypoint.new(.26,A.color(0xFFCE30)),
 ColorSequenceKeypoint.new(.5,A.color(0x54FF94)),ColorSequenceKeypoint.new(.74,A.color(0x3AABFF)),
 ColorSequenceKeypoint.new(1,A.color(0xEB59FA))})
local function control(parent,title,x,y,w,h,c,fn)
 local b=typeface(box(parent,title,x,y,w,h,c,fn),19)
 b:FindFirstChildOfClass("UIStroke").Thickness=3
 gradient(b,ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(190,193,244)),90)
 b.MouseEnter:Connect(function() animate(b,.13,{TextSize=21}) end)
 b.MouseLeave:Connect(function() animate(b,.13,{TextSize=19}) end)
 return b
end
local function title(parent,msg,w,h,sz)
 local obj=typeface(box(parent,msg,0,0,w,h,navy),sz)
 obj.BackgroundTransparency=1
 obj.AnchorPoint=Vector2.new(.5,.5)
 return obj
end
local function place(obj,x,y,ox,oy)
 obj.AnchorPoint=Vector2.new(.5,.5)
 obj.Position=UDim2.new(x,ox or 0,y,oy or 0)
 return obj
end
local function bar(parent,w,h)
 local track=box(parent,"",0,0,w,h,0x1D1631)
 stroke(track,2).ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 local fill=box(track,"",0,0,w,h,0xFFFFFF)
 gradient(fill,ColorSequence.new(A.color(0xFF8E19),A.color(0xA5FF32)))
 return track,fill
end
local function overlay()
 local f=Instance.new("Frame")
 f.Size=UDim2.fromScale(1,1)
 f.BackgroundTransparency=1
 f.Visible=false
 f.Parent=gui
 return f
end
local scope=overlay()
local glow=overlay()
glow.BackgroundColor3=A.color(0xFFCC1B)
glow.ZIndex=12
local hud={}
local auto,held,details=false,nil,false
local wind,travel,goal=0,0,0
local hidden={}
local rainbowParts={}
local initial,fire,cursor,drag,slider
local nextAuto=0
local function stop()
 auto=false held=nil details=false
end
local function leave()
 stop()
 send(state.training and "train" or "mode")
end
local function toggle()
 auto=not auto
 nextAuto=0
end
do
 for i=0,3 do
  local f=Instance.new("Frame")
  f.BorderSizePixel=0 f.BackgroundColor3=Color3.fromRGB(17,4,34)
  f.Size=i%2==0 and UDim2.fromScale(.22,1) or UDim2.fromScale(1,.23)
  f.Position=UDim2.fromScale(i==2 and .78 or 0,i==3 and .77 or 0)
  f.Parent=scope
  gradient(f,ColorSequence.new(Color3.new(),Color3.new()),90*i).Transparency=NumberSequence.new(.47,1)
 end
 hud.banner=place(typeface(box(scope,"RAINBOW HAT THROW ON",0,0,268,33,0x27173F),17),.5,.065)
 local border=stroke(hud.banner,3,0xFFFFFF)
 border.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 gradient(border,spectrum)
 hud.title=place(title(scope,"AIM AT AN ANIMAL",490,50,35),.5,.136)
 hud.strength=place(title(scope,"",236,58,18),.14,.82)
 hud.strength.TextColor3=A.color(yellow)
 hud.rain=place(control(scope,"",0,0,132,108,white,function() send("rainbow") end),.9,.48)
 hud.rain.UIGradient.Color=spectrum
 hud.rs=Instance.new("UIScale",hud.rain)
 hud.rain.UIGradient.Rotation=30
 hud.icon=Instance.new("ViewportFrame")
 hud.icon.BackgroundTransparency=1
 hud.icon.Size=UDim2.fromOffset(98,60)
 hud.icon.Position=UDim2.fromOffset(17,19)
 hud.icon.Parent=hud.rain
 local camera=Instance.new("Camera")
 camera.CFrame=CFrame.lookAt(V(3,3,4),V(0,.4,0))
 camera.FieldOfView=39
 camera.Parent=hud.icon hud.icon.CurrentCamera=camera
 hud.icon.Ambient=Color3.new(1,1,1)
 hud.ready=place(title(hud.rain,"",140,24,18),.5,.08)
 hud.ready.TextColor3=A.color(0xBFFF6C)
 hud.toggle=place(title(hud.rain,"",146,28,17),.5,.83)
 local row,scale=panel(562,54,1,-14)
 row.Parent=scope hud.scale=scale
 hud.triple=control(row,"",0,0,163,52,0x9454ED,function() send("triple") end)
 control(row,"Details",173,0,110,52,0x29C8FF,function() details=not details end)
 hud.auto=control(row,"",293,0,136,52,0x36CA86,toggle)
 control(row,"Exit  [E]",439,0,123,52,0xFE525A,leave)
 hud.info=place(typeface(box(scope,"",0,0,444,178,0x211832),17),.5,.51)
 hud.info.ZIndex=6
 hud.is=Instance.new("UIScale",hud.info)

 hud.throw=place(control(scope,"THROW",0,0,114,56,0xFFAA19,function() fire() end),.9,.71)
 hud.fs=Instance.new("UIScale",hud.throw)
 hud.track=place(box(scope,"",0,0,12,218,0x16142A),.075,.49)
 stroke(hud.track,2).ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 hud.knob=place(box(hud.track,"",0,0,22,22,0xFF414D),.5,1)
 stroke(hud.knob,3,white).ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 place(title(hud.track,"W",44,30,22),.5,0,0,-21)
 place(title(hud.track,"S",44,30,22),.5,1,0,22)
 hud.target=title(scope,"",258,58,18)
 hud.target.ZIndex=4
 hud.cross=Instance.new("Frame")
 hud.cross.Size=UDim2.fromOffset(0,0)
 hud.cross.BackgroundTransparency=1
 hud.cross.Parent=scope
 for i=0,4 do
  local a=i*math.pi/2
  local p=place(box(hud.cross,"",0,0,i==4 and 5 or 15,5,white),0,0,i==4 and 0 or math.cos(a)*17,i==4 and 0 or math.sin(a)*17)
  p.Rotation=i*90
  stroke(p,2).ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  p.ZIndex=5
 end
 hud.pulse=Instance.new("UIScale",hud.cross)
end
local note=place(title(gui,"",610,42,21),.5,.24)
note.TextColor3=A.color(yellow)
note.Visible=false
local close
local practice={}
local gym=R.gym
local function updateGym(s)
 local row=R.training[s.gym]
 local nextRow=R.training[s.gym+1]
 if practice.level~=s.gym then
  practice.level=s.gym
  if practice.body then practice.body:Destroy() end
  local m=A.model(workspace,row[1].." Trainer")
  practice.body=m
  local function part(w,h,d,x,y,c)
   local b=A.block(m,V(w,h,d),V(x,y,0),c or row[4])
   b.Material=s.gym==1 and Enum.Material.Wood or s.gym==2 and Enum.Material.Slate or s.gym>=7 and Enum.Material.Neon or Enum.Material.Metal
   return b
  end
  part(.7,1.6,.7,0,.8)
  part(2.7,2.5,1.45,0,2.25)
  for _,side in ipairs({-1,1}) do
   part(.95,2.2,1,side*1.92,2.25)
   part(1.02,.22,1.07,side*1.92,1.5,0x64322A)
  end
  local head=part(1.85,1.65,1.85,0,4.36)
  for _,side in ipairs({-1,1}) do part(.19,.37,.14,side*.38,4.44,0x24192C).Position=V(side*.38,4.44,.93) end
  local badge=part(.95,.95,.2,0,2.3,0xFFF2AD)
  badge.CFrame=CF(0,2.3,.75)*CFrame.Angles(0,0,math.pi/4)
  if s.gym>=4 then
   local edge=Instance.new("Highlight",m)
   edge.FillTransparency=1 edge.OutlineColor=A.color(row[4])
   edge.OutlineTransparency=math.max(0,.9-s.gym*.09)
   if s.gym>=6 then
    local sparks=Instance.new("Sparkles",head)
    sparks.SparkleColor=A.color(row[4])
   end
  end
  practice.gain.Text=row[1].."  •  LEVEL "..s.gym.."\n+"..row[3].." Range XP/Throw"
  m:PivotTo(practice.home)
 end
 practice.sign.Text=nextRow and ("LEVEL "..s.gym.." → "..(s.gym+1).."\n"..R.money(nextRow[2])) or "LEVEL 10\nMAXED"
 practice.sign.TextColor3=A.color((not nextRow or s.cash>=nextRow[2]) and 0x89FF44 or 0xFF4248)
 practice.stats.Text="LV "..s.gym.."   •   "..R.range(s.h,s.strength).." studs   •   "..s.xp.." Range XP   •   +"..row[3].." / throw"
 local lo,hi=R.threshold[s.level],R.threshold[s.level+1]
 practice.progress.Text=hi and ("Range level "..s.level.."    "..(s.xp-lo).." / "..(hi-lo)) or "MAX RANGE LEVEL"
 animate(practice.fill,.25,{Size=UDim2.fromScale(hi and (s.xp-lo)/(hi-lo) or 1,1)})
end
do
 local x,z=gym.x,gym.z
 local floor=R.deck
 local root=A.model(workspace,"Range Workshop")
 local function plate(u,v,y,r,h,c,glow)
  local p=A.block(root,V(h,r*2,r*2),V(),c,false,glow)
  p.Shape=Enum.PartType.Cylinder
  p.CFrame=CF(u,floor+y,v)*CFrame.Angles(0,0,math.pi/2)
  return p
 end
 plate(x,z,.06,7,.08,0xFFF5BE,true)
 plate(x,z,.115,6.65,.04,0x74DCA5).Transparency=.17
 plate(x,z-4,.26,2.6,.4,0x693824)
 plate(x,z-4,.52,2.4,.22,0xFFBC29)
 practice.home=CF(x,floor+.63,z-4)
 plate(gym.pad,z,.15,3.35,.3,0x453152)
 plate(gym.pad,z,.35,3.15,.18,0xFFBD18)
 local sign=A.block(root,V(7.6,3.4,.35),V(gym.pad,floor+3.5,z-3.9),0xFFC634)
 A.block(root,V(7.2,3,.4),sign.Position,0x150E21)
 A.block(root,V(.48,2,.4),V(gym.pad,floor+1,z-3.9),0x472632)
 practice.sign=title(gui,"",210,60,16)
 practice.gain=title(gui,"",300,72,18)
 practice.gain.TextColor3=A.color(yellow)
 practice.panel,practice.scale=panel(530,176,1,-15)
 practice.dialog,practice.ds=panel(414,206,.5,0)
 local panel=practice.panel
 panel.Visible=false
 local head=place(title(panel,"TRAINING   •   CLICK TO TRAIN",530,44,29),.5,0,0,20)
 head.TextColor3=A.color(yellow)
 practice.stats=typeface(box(panel,"",0,44,530,38,0x352241),17)
 local track,fill=bar(panel,530,30)
 track.Position=UDim2.fromOffset(0,86)
 practice.fill=fill
 practice.progress=place(title(track,"",520,26,17),.5,.5)
 practice.auto=control(panel,"",0,124,205,50,0x4CCB70,toggle)
 control(panel,"TRAIN",215,124,155,50,0xFF9D15,function() send("practice") end)
 control(panel,"Exit",380,124,150,50,red,leave)
 practice.dialog.Visible=false
 local bg=box(practice.dialog,"",0,0,414,206,0x201837)
 stroke(bg,4,yellow).ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 practice.offer=place(title(bg,"",410,120,23),.5,.33)
 control(bg,"Confirm",18,141,182,48,0x35CE69,function()
  send("upgrade",practice.quoted)
  practice.dialog.Visible=false
 end)
 control(bg,"Cancel",214,141,182,48,red,function() practice.dialog.Visible=false end)
end
local function hideHat(value)
 local m=me.Character and me.Character:FindFirstChild("TossHat")
 if m then
  for _,p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then p.LocalTransparencyModifier=value end end
 end
end
local function clearTraining()
 if practice.hat then practice.hat:Destroy() practice.hat=nil end
 practice.at=nil
 hideHat(0)
end
local function tintRainbow(model,t)
 for i,p in ipairs(model:GetDescendants()) do
  if p:IsA("BasePart") then p.Color=Color3.fromHSV((t*.55+i*.08)%1,.8,1) end
 end
end
local function project(label,point,dist,scale)
 local p,visible=workspace.CurrentCamera:WorldToViewportPoint(point)
 label.Visible=visible and p.Z<dist and not stage
 if label.Visible then
  label.Position=UDim2.fromOffset(p.X,p.Y)
  if scale then label.TextSize=math.clamp(workspace.CurrentCamera.ViewportSize.Y*scale/p.Z,11,26) end
 end
end
local function gymFrame(t,dt)
 project(practice.sign,V(gym.pad,R.deck+3.5,gym.z-3.9),45,.48)
 project(practice.gain,practice.home.Position+V(0,7.3,0),50,.52)
 if state.pad or practice.dialog.Visible then practice.sign.Visible=false practice.gain.Visible=false end
 local char=me.Character
 local root=char and char:FindFirstChild("HumanoidRootPart")
 if not root then return end
 local pos=root.Position
 local onPad=not state.pad and (pos.X-gym.pad)^2+(pos.Z-gym.z)^2<=10 and math.abs(pos.Y-9)<5
 local row=R.training[state.gym+1]
 if onPad and not practice.inside and row then
  close()
  practice.quoted=state.gym
  practice.offer.Text=row[1]:upper().."  •  LEVEL "..(state.gym+1).."\n"..R.training[state.gym][3].." → "..row[3].." XP / throw\n"..R.money(row[2]).."   +   1 rainbow charge"
  practice.dialog.Visible=true
 elseif not onPad or practice.quoted~=state.gym then practice.dialog.Visible=false end
 practice.inside=onPad
 if state.gym==8 then tintRainbow(practice.body,t) end
 local since=t-(practice.hit or -10)
 practice.body:PivotTo(practice.home*CFrame.Angles(since<.36 and math.sin(since*28)*.25*(1-since/.36) or 0,0,0))
 if not state.training then return end
 local look=V(gym.x,pos.Y,gym.z-4)
 if (pos-look).Magnitude>.2 then root.CFrame=CFrame.lookAt(pos,look) end
 practice.auto.Text=auto and "G   AUTO ON" or "G   AUTO OFF"
 if (held or auto) and t>=nextAuto then send("practice") nextAuto=t+gym.period+.025 end
 if not practice.at then return end
 local age=t-practice.at
 if age>=.81 then clearTraining() return end
 if age<.16 then return end
 if not practice.hat then
  practice.hat=A.hat(workspace,state.h,1.06)
  hideHat(1)
 end
 local hand=char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or root
 local f=math.clamp((age-.16)/.35,0,1)-math.clamp((age-.59)/.22,0,1)
 local point=hand.Position:Lerp(practice.home.Position+V(0,5.21,0),f)
 practice.hat:PivotTo(CF(point+V(0,math.sin(f*math.pi)*2,0))*CFrame.Angles(0,age*27,0))
end
local toast,untilTime="",0
local function flash(msg)
 toast=msg
 untilTime=now()+3
end
local function busy() return charging or shot or pending or stage end
zone.Position=UDim2.fromOffset(535,0) zone.Size=UDim2.fromOffset(225,40)
local rows={}
close=function() tab=nil menu.Visible=false confirm=nil end
local function draw()
 for _,v in ipairs(rows) do v:Destroy() end
 rows={}
 if not tab then return end
 local function row(...)
  local b=box(menu,...)
  table.insert(rows,b)
  return b
 end
 local function entry(i,text,button,fn,alt)
  local y=56+51*(i-1)
  local label=row(text,12,y,alt and 395 or 477,46,navy)
  label.TextSize=14
  if button then row(button,495,y,142,46,teal,fn) end
  if alt then row(confirm==alt and "Sure?" or "Free",410,y,79,46,red,function()
   if confirm==alt then send("release",alt) confirm=nil else confirm=alt draw() end
  end) end
 end
 local s=state
 local count=tab=="Bag" and #s.bag or tab=="Book" and 9 or tab=="Index" and #R.catalog or tab=="Cards" and 3 or 12
 local pages=math.max(1,math.ceil(count/6))
 selected=math.min(selected,pages)
 local found=0
 for _ in pairs(s.index) do found=found+1 end
 local title=tab=="Index" and ("Index   •   "..found.."/"..#R.catalog.." species") or tab
 row(title.."   /   "..selected.." of "..pages,12,8,480,40,navy)
 row("Close",495,8,142,40,red,close)
 for i=1,6 do
  local n=(selected-1)*6+i
  if tab=="Index" and R.catalog[n] then
   local item=R.catalog[n]
   local number=s.index[item.name]
   entry(i,R.zones[item.z][1].."   /   "..R.tiers[item.tier][1].."   /   "..(number and item.name.."   ×"..number or "Undiscovered"))
  elseif tab=="Cards" then
   if R.cards[n] then
    local card=R.cards[n]
    local price=R.cardPrice(n,s.owned)
    local label=s.active==n and "Disarm" or s.cards[n]>0 and "Arm" or R.money(price)
    entry(i,card[1].."   •   "..card[2].."× luck   /   "..s.cards[n].." left",label,function()
     if s.cards[n]==0 and s.cash<price then close() flash("Need "..R.money(price)) return end
     send("card",n)
     close()
    end)
   elseif i==4 then entry(i,"A card boosts your next successful hunt. Misses cost nothing.")
   elseif i==5 then entry(i,"New species earn Clover. Every 5 range levels earn Comet.")
   elseif i==6 then entry(i,"Buying one card arms it. Prices scale with hats owned.") end
  elseif tab=="Hats" then
   local h=R.hats[n]
   local text=h[1].."   •   "..math.floor(R.range(n,s.strength)).." studs   /   "..h[4].."x luck"
   entry(i,text,n==s.h and "Equipped" or n<=s.owned and "Wear" or R.money(h[2]),function()
    if n>s.owned+1 then close() flash("Buy hats in order") return end
    if n>s.owned and s.cash<h[2] then close() flash("Need "..R.money(h[2]-s.cash).." more") return end
    send("equip",n)
    if n<=s.owned or s.cash>=h[2] then close() end
   end)
  elseif tab=="Bag" or tab=="Pens" then
   local pet
   if tab=="Bag" then pet=s.bag[n] else pet=s.pens[tostring(n)] end
   if pet then
    local line=R.title(pet).."   •   "..R.money(pet.income).."/s\n"..R.hats[pet.h][1]
    entry(i,line,tab=="Bag" and "Place" or "Pack",function()
     send(tab=="Bag" and "place" or "pack",n)
     close()
    end,tab=="Bag" and n or nil)
   elseif tab=="Pens" then
    if n<=s.slots then entry(i,"Slot "..n.."   /   Empty")
    elseif n==s.slots+1 then entry(i,"Expand to "..n,R.money(500*4^(s.slots-6)),function() send("expand") end)
    else entry(i,"Slot "..n.."   /   Locked") end
   elseif #s.bag==0 and i==1 then entry(i,"Land a hat on an animal to fill your bag.") end
  elseif tab=="Book" and n<=9 then
   local combo=R.combos[n+2]
   local animal,name=next(combo)
   entry(i,s.book[name] and name.."   /   "..animal.." + "..R.hats[n+2][1] or "???   /   Try "..R.hats[n+2][1])
  end
 end
 row("Previous",12,366,140,36,teal,function() selected=math.max(1,selected-1) confirm=nil draw() end)
 if tab=="Index" or tab=="Book" then
  row(tab=="Index" and "View secret pairs" or "Animal index",156,366,336,36,yellow,function()
   tab=tab=="Index" and "Book" or "Index"
   selected=1 draw()
  end)
 else
  row(tab=="Bag" and "Free releases a catch forever" or "Hat Toss for Animals",156,366,336,36,navy)
 end
 row("Next",496,366,141,36,teal,function() selected=math.min(pages,selected+1) confirm=nil draw() end)
end
local function open(which)
 if busy() or not state then return end
 if tab==which then close() return end
 tab=which
 selected=which=="Hats" and math.ceil(math.min(12,state.owned+1)/6) or 1
 confirm=nil
 menu.Visible=true
 draw()
end
local backdrop=box(menu,"",0,0,650,410,0x101D30)
backdrop.Active=true
local bag=box(bottom,"Bag",0,51,122,52,yellow,function() open("Bag") end)
box(bottom,"Hats",128,51,108,52,teal,function() open("Hats") end)
box(bottom,"My pen",242,51,108,52,teal,function() open("Pens") end)
box(bottom,"Index",356,51,87,52,teal,function() open("Index") end)
local cards=box(bottom,"Cards",449,51,91,52,0x8143AF,function() open("Cards") end)
local train=box(bottom,"Train",546,51,87,52,navy,function()
 if not busy() and not tab and state then send("train") end
end)
local base=box(bottom,"Visit base",639,51,121,52,navy,function()
 if not busy() and not tab then send("mode") end
end)
local field=Instance.new("Folder")
field.Name="Wildlife"
field.Parent=workspace
local marker=A.block(field,V(0.08,3,3),V(0,0,0),yellow,false,true)
marker.Shape=Enum.PartType.Cylinder
marker.Transparency=0.32
local ring=A.block(field,V(0.06,2,2),V(0,0,0),white,false,true)
ring.Shape=Enum.PartType.Cylinder
ring.Transparency=0.4
local guide={}
for i=1,30 do
 local dot=A.block(field,V(0.24,0.24,0.24),V(),yellow,false,true)
 dot.Shape=Enum.PartType.Ball
 dot.Transparency=1
 guide[i]=dot
end
local function disc(p,x,d,y,size)
 p.Size=V(0.08,size,size)
 p.CFrame=CF(state.x+x,y,-d)*CFrame.Angles(0,0,math.pi/2)
end
local wild={}
local boundary=A.model(field,"Reach")
local lastRadius
local function drawBoundary(radius)
 if radius==lastRadius then return end
 lastRadius=radius
 boundary:ClearAllChildren()
 local width=math.min(36,radius)
 for i=-18,17 do
  local a,b=i*width/18,(i+1)*width/18
  local z1,z2=-math.sqrt(math.max(0,radius^2-a^2)),-math.sqrt(math.max(0,radius^2-b^2))
  local mid=V((a+b)/2,3,(z1+z2)/2)
  local len=math.sqrt((b-a)^2+(z2-z1)^2)
  local c=CF(mid)*CFrame.Angles(0,-math.atan2(z2-z1,b-a),0)
  local p=A.block(boundary,V(len,6,.12),mid,0xFF243C,false,true)
  p.Transparency=.83 p.CFrame=c
  A.block(boundary,V(len,.18,.18),mid,0xFF2836,false,true).CFrame=c*CF(0,-2.82,0)
 end
 if width<36 then
  for side=-1,1,2 do
   local p=A.block(boundary,V(36-width,6,.14),V(side*(36+width)/2,3,-5),0xFF2737,false,true)
   p.Transparency=.82
  end
 end
end
hud.limit=title(scope,"",300,36,18)
hud.limit.TextColor3=A.color(0xFF4250)
hud.head=Instance.new("SelectionBox",field)
hud.head.Color3=A.color(yellow)
hud.head.LineThickness=.045
hud.head.Visible=false
local hats={}
local banner,hs=panel(660,84,0,50)
local outcome,oscale=panel(660,96,1,-16)
local heading=box(banner,"",0,0,660,48,yellow)
heading.TextSize=24
local odds=box(banner,"",52,51,556,31,navy)
odds.TextSize=15
local detail=box(outcome,"",0,0,660,40,navy)
banner.Visible=false
outcome.Visible=false
local function finish(place)
 if not stage then return end
 local slot=stage.data.slot
 stage.root:Destroy()
 stage=nil
 banner.Visible=false outcome.Visible=false
 top.Visible=true bottom.Visible=true
 if place then send("place",slot) end
end
local quick=box(outcome,"Place in pen",0,46,325,48,yellow,function() finish(true) end)
local skip=box(outcome,"Skip",335,46,325,48,teal,function() finish(false) end)
local function celebrate(data)
 for id,v in pairs(wild) do v.model:Destroy() wild[id]=nil end
 stage=Capture.start(field,data,state.x,now())
 top.Visible=false bottom.Visible=false
 quick.Visible=false
 skip.Text="Skip • Keep in bag"
 banner.Visible=true outcome.Visible=true
end
local function clearFlight()
 for _,m in ipairs(hats) do m:Destroy() end
 hats={}
 shot=nil pending=nil charging=nil

end
local function launch(s)
 pending=nil
 shot=s
 if #hats>0 then return end
 local sound=Instance.new("Sound",gui)
 sound.SoundId="rbxasset://sounds/swordslash.wav"
 sound.Volume=.38 sound:Play()
 game:GetService("Debris"):AddItem(sound,2)
 for i=1,(s.triple and 3 or 1) do
  local m=A.hat(field,s.h,s.h==10 and 0.84 or s.h==12 and 2.6 or 1.18)
  local part=m:FindFirstChildWhichIsA("BasePart")
  for _,side in ipairs({-1,1}) do
  local trail=Instance.new("Trail")
  for j=0,1 do
   local at=Instance.new("Attachment")
   at.Position=V(side*(0.77+0.58*j),0.13+j*0.2,0)
   if s.h==1 then at.Position=part.CFrame:PointToObjectSpace(at.Position) end
   at.Parent=part
   trail["Attachment"..j]=at
  end
  trail.Lifetime=0.23
  trail.LightEmission=0.72
  trail.Transparency=NumberSequence.new(0.08,1)
  trail.Color=ColorSequence.new(A.color(side==1 and R.hats[s.h][5] or yellow),A.color(white))
  if s.rainbow then trail.Color=spectrum end
  trail.Parent=part
  end
  hats[i]=m
 end
end
local function burst(x,d,bonus,practiceHit)

 local p=A.block(field,V(1,1,1),V(state.x+x,practiceHit and R.deck+5.8 or bonus==0 and .3 or 3,-d),yellow)
 p.Transparency=1
 local sparks=Instance.new("ParticleEmitter")
 sparks.Rate=0
 sparks.Color=bonus==0 and ColorSequence.new(A.color(0xCC9E6A)) or bonus>=5 and ColorSequence.new(A.color(yellow)) or spectrum
 sparks.Texture=bonus>=5 and "rbxasset://textures/particles/sparkles_main.dds" or "rbxasset://textures/particles/smoke_main.dds"
 sparks.Size=NumberSequence.new(.5,0)
 if bonus>=5 then
  glow.Visible=true glow.BackgroundTransparency=.54
  animate(glow,.38,{BackgroundTransparency=1})
  heading.TextSize=34 animate(heading,.5,{TextSize=24})
  for i=1,28 do
   local angle=i*math.pi/14
   local bit=A.block(field,V(.9,.14,.16),p.Position,yellow,false,true)
   bit.CFrame=CF(p.Position)*CFrame.Angles(0,angle,0)
   animate(bit,.55,{CFrame=bit.CFrame*CF(0,0,6),Transparency=1})
   game:GetService("Debris"):AddItem(bit,.6)
  end
 end
 sparks.Speed=NumberRange.new(7,16)
 sparks.SpreadAngle=Vector2.new(170,170)
 sparks.Lifetime=NumberRange.new(0.3,0.7)
 sparks.LightEmission=1
 sparks.Parent=p
 sparks:Emit(bonus>=5 and 70 or 15)
 local sound=Instance.new("Sound")
 sound.SoundId="rbxasset://sounds/electronicpingshort.wav"
 sound.PlaybackSpeed=bonus>=5 and 1.45 or 1
 sound.Parent=gui
 game:GetService("Debris"):AddItem(sound,2)
 sound:Play()
 game:GetService("Debris"):AddItem(p,2)
end
net.OnClientEvent:Connect(function(kind,a,b,c,result)
 if kind=="practice" then
  clearTraining()
  practice.at=a
 elseif kind=="impact" then
  practice.hit=now()
  burst(gym.x,4-gym.z,1,true)
  local label=place(title(gui,"+"..a.." Range XP",250,50,28),.58,.42)
  label.TextColor3=A.color(yellow)
  animate(label,.82,{Position=UDim2.fromScale(.59,.26),TextTransparency=1})
  animate(label.UIStroke,.82,{Transparency=1})
  game:GetService("Debris"):AddItem(label,.9)
 elseif kind=="availability" then
  if state then state.cool=a end
 elseif kind=="state" then
  local prev=state
  state=a
  if not prev then loading:Destroy() end
  updateGym(a)
  if not prev or prev.h~=a.h then
   if hud.model then hud.model:Destroy() end
   hud.model=A.hat(hud.icon,a.h,1)
  end
  if not prev or prev.pad~=a.pad or prev.training~=a.training then
   stop() close() clearTraining()
   travel=0 goal=0 cursor=nil slider=nil drag=nil
   local cam=workspace.CurrentCamera
   initial=cam.CFrame
   wind=a.pad and now()+.35 or 0
   cam.CameraType=a.pad and Enum.CameraType.Scriptable or Enum.CameraType.Custom
   if not a.pad and me.Character then
    cam.CameraSubject=me.Character:FindFirstChildOfClass("Humanoid")
    cam.FieldOfView=70
    local pos=me.Character:GetPivot().Position
    cam.CFrame=CFrame.lookAt(pos+V(0,9,15),pos+V(0,1,-6))
   end
  end
  if b then flash(b)
  elseif prev and a.level>prev.level then
   flash("RANGE UP!   "..R.range(a.h,a.strength).." studs")
   if a.training then burst(gym.x,4-gym.z,5,true) end
  elseif not prev and a.offline>0 then flash("Welcome back! Your pen earned "..R.money(a.offline)) end
  if prev and prev.charges<a.charges then flash("+1 RAINBOW THROW") end
  cash.Text=R.money(a.cash).."   + "..R.money(a.rate).."/s"
  gear.Text=R.hats[a.h][1].."   •   "..math.floor(R.range(a.h,a.strength)).." studs"
  bag.Text="Bag  "..#a.bag.."/30"
  cards.Text=a.active>0 and R.cards[a.active][2].."× armed" or "Cards"
  train.Text=a.training and "Hunt" or "Train"
  base.Text=a.pad and "Home" or "Throw pad"
  if tab and prev and (#prev.bag~=#a.bag or prev.slots~=a.slots or prev.owned~=a.owned) then draw() end
 elseif kind=="shop" then open(a)
 elseif kind=="flight" then launch(a)
 elseif kind=="land" then
  clearFlight()
  burst(a,b,c)
  if result then celebrate(result) end
 elseif kind=="reset" then finish(false) clearFlight() clearTraining() close() stop() end
end)
local function pointer(input) return Vector2.new(input.Position.X,input.Position.Y) end
local function aim(t)
 local cam=workspace.CurrentCamera
 local pos=cursor or (Input.TouchEnabled and not Input.MouseEnabled and cam.ViewportSize/2 or Input:GetMouseLocation())
 if pos.X<=0 or pos.Y<=0 or pos.X>cam.ViewportSize.X or pos.Y>cam.ViewportSize.Y then pos=cam.ViewportSize/2 end
 local ray=cam:ViewportPointToRay(pos.X,pos.Y)
 local point=ray.Origin+ray.Direction*((ray.Origin.Y-2.9)/math.max(.01,-ray.Direction.Y))
 local x,d=math.clamp(point.X,-30,30),math.max(5,-point.Z)
 local nearest,delta,score=nil,nil,1
 for _,v in pairs(wild) do
  local head=v.model.Head
  local screen,visible=cam:WorldToViewportPoint(head.Position)
  if visible then
   local gap=pos-Vector2.new(screen.X,screen.Y)
   local unit=cam.ViewportSize.Y/(2*math.tan(math.rad(cam.FieldOfView/2))*screen.Z)
   local diff=gap/math.max(6,unit*(1+(v.a.z-1)*.04))
   local value=Vector2.new(diff.X/1.55,(diff.Y-.48)/2.15).Magnitude
   if value<score then nearest=v delta=diff score=value end
  end
 end
 if nearest then
  local a=nearest.a
  x,d=R.position(a,t)
  local dx,dz=delta.X*.88,delta.Y*.88
  for i=1,3 do
   local test=R.shot(state.h,state.strength,1.2,x,d)
   x,d=R.position(a,t+test.flight+test.hover+.24)
   x=x+dx*(1+(a.z-1)*.04)
   d=d+dz*(1+(a.z-1)*.04)
  end
 end
 return x,d,nearest,delta and delta.Magnitude*.88 or 100,pos
end
fire=function()
 if not state or not state.pad or stage or now()<wind or details then return end
 if shot or pending then send("drop") return end
 if #state.bag>=30 then auto=false flash("Bag full  •  Exit to place or release animals") return end
 local x,d,v=aim(now())
 if v and not v.valid then flash("OUT OF RANGE   •   Train to throw farther!") return end
 pending=now()
 send("throw",x,d)
end
local function setSlider(y)
 goal=math.clamp(1-(y-hud.track.AbsolutePosition.Y)/hud.track.AbsoluteSize.Y,0,1)
end
Input.InputBegan:Connect(function(input,processed)
 if not state or Input:GetFocusedTextBox() then return end
 local key=input.KeyCode
 if state.pad and key==Enum.KeyCode.E then leave() return end
 if stage then if key==Enum.KeyCode.Space then finish(false) end return end
 if not state.training and not state.pad then return end
 if key==Enum.KeyCode.G then toggle() return end
 if state.pad and key==Enum.KeyCode.Q then send("rainbow") return end
 if state.pad and key==Enum.KeyCode.T then send("triple") return end
 if processed then return end
 local touch=input.UserInputType==Enum.UserInputType.Touch
 if not touch and input.UserInputType~=Enum.UserInputType.MouseButton1 and key~=Enum.KeyCode.Space then return end
 if state.training then
  held=input
  send("practice")
  nextAuto=now()+gym.period+.025
  return
 end
 local pos=pointer(input)
 local center=hud.track.AbsolutePosition+hud.track.AbsoluteSize/2
 if math.abs(pos.X-center.X)<26 and math.abs(pos.Y-center.Y)<=hud.track.AbsoluteSize.Y/2+20 then
  slider=input setSlider(pos.Y) return
 end
 if touch then drag=input cursor=pos else cursor=nil fire() end
end)
Input.InputChanged:Connect(function(input)
 if input==drag then cursor=pointer(input) end
 if slider and (input==slider or input.UserInputType==Enum.UserInputType.MouseMovement) then setSlider(input.Position.Y) end
 if state and state.pad and input.UserInputType==Enum.UserInputType.MouseWheel then goal=math.clamp(goal+input.Position.Z*.06,0,1) end
end)
Input.InputEnded:Connect(function(input)
 if held==input then held=nil end
 if slider==input then slider=nil end
 if drag==input then drag=nil end
end)
Input.WindowFocusReleased:Connect(function() stop() slider=nil drag=nil end)
-- Apply the throwing pose after the avatar animator updates the shoulder.
local shoulder
Run.PreSimulation:Connect(function()
 if not state or not (state.pad or state.training) then return end
 local character=me.Character
 if not character then return end
 if not shoulder or not shoulder:IsDescendantOf(character) then
  shoulder=character:FindFirstChild("RightShoulder",true) or character:FindFirstChild("Right Shoulder",true)
 end
 if not shoulder or not shoulder:IsA("Motor6D") then return end
 local swing
 if practice.at then
  local f=math.clamp((now()-practice.at)/.32,0,1)
  swing=f<.4 and .8-3*f or 2.4*(1-f)/.6
 elseif state.training then swing=.72
 elseif now()<wind then swing=1.2+0.45*math.sin((wind-now())*3.7)
 elseif charging then swing=0.85+0.55*math.min(1,(now()-charging)/1.2)
 elseif pending then swing=1.6
 elseif shot then swing=2.1*math.max(0,1-(now()-shot.at)/0.38) end
 if swing then
  shoulder.Transform=shoulder.Name=="RightShoulder" and CFrame.Angles(swing,0,0.38*swing) or CFrame.Angles(0,0,swing)
 end
end)
local function populate(t,center)
 local keep={}
 local function show(a)
  if a.d-center<110 and a.d-center> -30 and (state.cool[tostring(a.id)] or 0)<=t then
   keep[a.id]=true
   local v=wild[a.id]
   if not v then
    v={a=a,model=A.animal(field,a.name,a==R.boss and 2.4 or 1+0.04*(a.z-1))}
    v.tier=R.tiers[R.byName[a.name] and R.byName[a.name].tier or 1]
    v.outline=Instance.new("Highlight")
    v.outline.DepthMode=Enum.HighlightDepthMode.Occluded
    v.outline.FillTransparency=0.78
    v.outline.FillColor=A.color(v.tier[2])
    v.outline.OutlineColor=v.outline.FillColor
    v.outline.Parent=v.model
    if a==R.boss then A.label(v.model.Head,"BOSS",3,100,100) end
    wild[a.id]=v
   end
   local x,d=R.position(a,t)
   local valid=R.valid(a,t,R.range(state.h,state.strength))
   if v.valid~=valid then
    v.valid=valid
    v.colors=v.colors or {}
    for _,part in ipairs(v.model:GetDescendants()) do
     if part:IsA("BasePart") then
      v.colors[part]=v.colors[part] or part.Color
      part.Color=valid and v.colors[part] or v.colors[part]:Lerp(Color3.new(.55,.55,.55),.42)
     end
    end
   end
   v.outline.Enabled=false
   v.model:PivotTo(CF(state.x+x,0.09+0.09*math.sin(t*4+a.id),-d)*CFrame.Angles(0,math.sin(t+a.id)*0.12,0))
  end
 end
 do
  for _,a in ipairs(R.targets) do show(a) end
  if state.boss>0 then show(R.boss) end
 end
 for id,v in pairs(wild) do if not keep[id] then v.model:Destroy() wild[id]=nil end end
end
Run:BindToRenderStep("HatView",Enum.RenderPriority.Camera.Value+1,function(dt)
 if not state then return end
 local cam=workspace.CurrentCamera
 stroll(now(),cam.CFrame.Position)
 local size=cam.ViewportSize
 local scale=math.min(1,(size.X-16)/760,size.Y/560)
 ts.Scale=scale bs.Scale=scale ms.Scale=math.min(1,(size.X-16)/650,(size.Y-32)/410)
 hs.Scale=scale oscale.Scale=scale
 local t=now()
 if state.pad and state.rainbow and me.Character then
  local hat=me.Character:FindFirstChild("TossHat")
  if hat then
   for _,part in ipairs(hat:GetChildren()) do
    if part:IsA("BasePart") then rainbowParts[part]=rainbowParts[part] or part.Color end
   end
   tintRainbow(hat,t)
  end
 elseif next(rainbowParts) then
  for part,color in pairs(rainbowParts) do if part.Parent then part.Color=color end end
  table.clear(rainbowParts)
 end
 if state.pad and me.Character then
  for _,part in ipairs(me.Character:GetDescendants()) do
   if part:IsA("BasePart") then
    if not hidden[part] then hidden[part]=part.LocalTransparencyModifier end
    part.LocalTransparencyModifier=math.clamp(1-(wind-t)/.35,0,1)
   end
  end
 elseif next(hidden) then
  for part,alpha in pairs(hidden) do if part.Parent then part.LocalTransparencyModifier=alpha end end
  table.clear(hidden)
 end
 practice.scale.Scale=math.min(1,(size.X-18)/530,size.Y/440)
 practice.ds.Scale=math.min(1,(size.X-12)/414)
 practice.panel.Visible=state.training
 top.Visible=not state.training and not state.pad and not practice.dialog.Visible
 bottom.Visible=top.Visible
 note.Visible=t<untilTime and not stage
 note.Text=toast
 note.TextSize=math.clamp(size.X*.025,13,21)
 scope.Visible=false
 boundary.Parent=nil
 marker.Transparency=1 ring.Transparency=1
 hud.head.Visible=false
 for _,dot in ipairs(guide) do dot.Transparency=1 end
 gymFrame(t,dt)
 if stage then
  local elapsed=t-stage.at
  local perfect=stage.data.bonus>=5
  local age=perfect and math.min(.34,elapsed)*.72+math.max(0,elapsed-.34)*3.1 or elapsed*2.9
  local titleText,sub,chance,ready,done=stage.update(cam,stage.at+age)
  if perfect and elapsed<.25 then
   cam.CFrame=cam.CFrame*CF(math.sin(elapsed*112)*.12,math.cos(elapsed*82)*.09,0)
  end
  heading.Text=titleText detail.Text=sub odds.Text=chance
  odds.Visible=chance~=""
  skip.Text=ready and "Keep in bag" or "Skip • Keep in bag"
  quick.Visible=ready
  if done then finish(false) end
  return
 end
 if pending and t-pending>4 then clearFlight() send("sync") end
 notice.Visible=state.event~="" or state.boss>0
 notice.Text=state.boss>0 and ("Grasslands dragon  •  "..state.boss.." HP left") or state.event
 if not state.pad then
  populate(t,15)
  zone.Text="Range XP  "..state.xp
  hint.Text=state.training and "" or #state.bag>0 and "Bag → Place to earn cash" or "Walk into the mint circle to train   •   Step onto the gold strip to aim"
  return
 end
 local reach=R.range(state.h,state.strength)
 local axis=(Input:IsKeyDown(Enum.KeyCode.W) and 1 or 0)-(Input:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
 if not Input:GetFocusedTextBox() then goal=math.clamp(goal+axis*dt*.46,0,1) end
 travel=travel+(goal-travel)*(1-math.exp(-12*dt))
 local advance=travel*math.max(0,reach-11)
 local eye=V(0,12,-advance-.5)
 local view=CFrame.lookAt(eye,V(0,1,-advance-25))
 local f=math.clamp(1-(wind-t)/.35,0,1)
 cam.CameraType=Enum.CameraType.Scriptable
 cam.CFrame=initial:Lerp(view,f*f*(3-2*f))
 cam.FieldOfView=R.fov+(shot and 5*math.max(0,1-(t-shot.at)*4) or 0)
 scope.Visible=true
 hud.scale.Scale=math.min(1,(size.X-12)/562,size.Y/440)
 hud.rs.Scale=math.clamp(size.X/990,.52,1)
 hud.throw.Position=UDim2.fromScale(.9,.69)
 hud.track.Size=UDim2.fromOffset(12,math.min(218,size.Y*.42))
 hud.knob.Position=UDim2.fromScale(.5,1-travel)
 hud.title.TextSize=math.clamp(size.X*.033,18,36)
 hud.title.Text=shot and "CLICK AGAIN TO DROP!" or "AIM AT AN ANIMAL"
 hud.banner.Position=UDim2.fromScale(.5,.067)
 hud.banner.Visible=state.rainbow or shot and shot.rainbow or false
 hud.ready.Text=state.charges.." READY"
 hud.toggle.Text="Q  RAINBOW "..(state.rainbow and "ON" or "OFF")
 hud.auto.Text=auto and "G  AUTO ON" or "G  AUTO OFF"
 hud.triple.Text=state.owned<3 and "T  TRIPLE  🔒" or state.triple and "T  TRIPLE ON" or "T  TRIPLE OFF"
 hud.fs.Scale=hud.rs.Scale
 hud.is.Scale=math.min(1,size.X/480,size.Y/400)
 hud.info.Visible=details
 hud.info.Text="Head  2×    •    Perfect  5×    •    Last 10%  10×\n3 / 5 perfects grant 1.25× / 2× for 20s\n10 perfects or 10 catches earn a charge\nRainbow boosts size and gives 4× luck\nTriple unlocks with Cowboy Hat\nOne charge per launch, even for three hats\nAuto repeats your aim   •   E exits"
 hud.throw.Visible=Input.TouchEnabled
 hud.throw.Text=shot and "DROP" or "THROW"
 hud.strength.TextSize=math.clamp(size.X/56,12,18)
 hud.strength.Text=string.format("%d studs   ×%.2f\n%d perfect streak%s",reach,reach/25,state.streak,(state.expires or 0)>t and "   ×"..state.buff or "")
 if hud.model then hud.model:PivotTo(CFrame.Angles(0,t*1.7,0)) tintRainbow(hud.model,t) end
 drawBoundary(reach)
 hud.limit.Text="MAX RANGE   "..reach.." studs"
 project(hud.limit,V(0,6,-reach),1600)
 boundary.Parent=field
 populate(t,advance+18)
 local x,d,v,error,pos=aim(t)
 hud.cross.Position=UDim2.fromOffset(pos.X,pos.Y)
 hud.cross.Visible=not shot and not details
 hud.target.Visible=v~=nil and not shot and not details
 if hud.last~=v then
  if v and v.valid then hud.pulse.Scale=1.4 animate(hud.pulse,.18,{Scale=1}) end
  hud.last=v
 end
 local color=not v and white or not v.valid and 0xFF3042 or error<=.56 and 0xFFAD11 or error<=1.16 and 0xFFEF49 or 0x47FF7A
 for _,p in ipairs(hud.cross:GetChildren()) do if p:IsA("TextLabel") then p.BackgroundColor3=A.color(color) end end
 for _,animal in pairs(wild) do
  animal.outline.Enabled=animal==v and not shot and not details
 end
 hud.head.Adornee=v and v.model.Head or nil
 hud.head.Visible=hud.target.Visible
 if hud.target.Visible then
  local ax,ad=R.position(v.a,t)
  disc(ring,ax,ad,.13,4.4)
  ring.Transparency=.65 ring.Color=A.color(color)
  hud.target.Position=UDim2.fromOffset(math.clamp(pos.X,100,math.max(100,size.X-100)),math.max(50,pos.Y-72))
  hud.target.TextColor3=v.tier[1]=="Divine" and Color3.fromHSV(t%1,1,1) or A.color(v.tier[2])
  hud.target.Text=v.valid and (v.tier[1]:upper().."   •   "..v.a.name.."\n"..math.floor(math.sqrt(ax*ax+ad*ad)).." studs") or "OUT OF RANGE\nTrain to throw farther!"
  if not v.valid then hud.target.TextColor3=A.color(0xFF4248) end
 end
 if auto and not shot and not pending and not details and t>nextAuto and t>=wind then
  nextAuto=t+.7
  if v and v.valid then fire() end
 end
 if shot then
  local age=t-shot.at
  local px,pd,y=R.sample(shot,age)
  local frac=math.min(1,shot.drop or age/shot.flight)
  for i,m in ipairs(hats) do
   local off=shot.triple and (i-2)*5*math.min(1,frac*4) or 0
   m:PivotTo(CF(px+off,y,-pd)*CFrame.Angles(0,age*25,.18*math.sin(age*8)))
   if shot.rainbow then tintRainbow(m,t) end
  end
  disc(marker,px,pd,.15,R.radius(shot.h)*2)
  marker.Transparency=.32
  if advance>0 or pd<9 then
   local start=math.min(advance,math.max(0,pd-12))
   local k=math.clamp((9-pd)/7,0,1)
   local origin=V(shot.fromX*k,12+2*k,-.5+9*k-start+math.max(0,shot.fromD-3)*-k)
   cam.CFrame=CFrame.lookAt(origin,V(px*.55*k,1,-start-25))
  end
 elseif state.triple and not details then
  local test=R.shot(state.h,state.strength,1.2,x,d)
  test.fromX=state.padX test.fromD=-state.padZ
  for i,dot in ipairs(guide) do
   local u=((i-1)%10+1)/10
   local gx,gd,gy=R.sample(test,test.flight*u)
   dot.Position=V(gx+(math.ceil(i/10)-2)*5*math.min(1,u*4),gy,-gd)
   dot.Transparency=.2
  end
 end
end)
send("sync")
