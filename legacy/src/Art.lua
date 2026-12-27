local R=require(script.Parent.Rules)
local meshes=require(script.Parent:WaitForChild("Meshes"))
local A={}
local V,CF=Vector3.new,CFrame.new
local dark,cream,gold=0x233044,0xFFF4D5,0xFFCC39
function A.color(n)
 return Color3.fromRGB(math.floor(n/65536)%256,math.floor(n/256)%256,n%256)
end
function A.model(parent,name)
 local m=Instance.new("Model")
 m.Name=name
 m.WorldPivot=CF()
 m.Parent=parent
 return m
end
function A.block(m,size,pos,c,solid,neon)
 local p=Instance.new("Part")
 p.Anchored=true
 p.CanCollide=solid==true
 p.CanTouch=false
 p.CanQuery=solid==true
 p.Size=size
 p.Position=pos
 p.Color=A.color(c)
 p.Material=neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
 p.TopSurface=Enum.SurfaceType.Smooth
 p.BottomSurface=Enum.SurfaceType.Smooth
 p.Parent=m
 return p
end
function A.label(part,text,height,width,dist)
 local b=Instance.new("BillboardGui")
 b.Size=UDim2.fromOffset(width or 180,46)
 b.StudsOffsetWorldSpace=V(0,height,0)
 b.MaxDistance=dist or 70
 b.AlwaysOnTop=true
 b.Parent=part
 local l=Instance.new("TextLabel")
 l.Size=UDim2.fromScale(1,1)
 l.BackgroundTransparency=1
 l.TextColor3=A.color(cream)
 l.TextStrokeTransparency=0.12
 l.TextStrokeColor3=A.color(dark)
 l.Font=Enum.Font.GothamBold
 l.TextSize=15
 l.Text=text
 l.Parent=b
 return l
end
function A.hat(parent,h,scale)
 local m=A.model(parent,R.hats[h][1])
 local c=R.hats[h][5]
 local function piece(w,y,d,x,b,z,col,glow)
  return A.block(m,V(w,y,d),V(x,b,z),col,false,glow)
 end
 if h==1 and meshes then
  meshes.Cap:Clone().Parent=m
 elseif h==9 then
  for _,i in ipairs({-1,1}) do
   piece(2,0.16,0.16,0,0.48,i*0.8,c,true)
   piece(0.16,0.16,1.5,i*0.91,0.48,0,c,true)
  end
 elseif h==7 or h>=11 then
  piece(1.92,0.45,1.78,0,0.23,0,c)
  for i=-1,1 do
   for _,j in ipairs({-1,1}) do piece(0.32,0.53,0.32,i*0.79,0.62,j*0.7,c) end
  end
  piece(0.39,0.39,0.12,0,0.36,0.91,h==7 and 0xEA3961 or gold,true)
 else
  local height=h==4 and 1.45 or h==2 and 0.86 or 0.66
  piece(1.7,height,1.58,0,height/2,0,c)
  local width=h==1 and 1.78 or h==3 and 3 or 2.25
  piece(width,0.15,h==1 and 0.88 or 2.01,0,0.075,h==1 and 0.9 or 0,c)
  piece(1.74,0.17,1.62,0,0.21,0,h==1 and cream or dark)
  piece(0.34,0.31,0.11,0,0.39,0.84,gold,h>=8)
  if h==1 then piece(0.26,0.12,0.26,0,0.7,0,cream) end
  if h==5 or h==6 or h==3 then
   for _,i in ipairs({-1,1}) do
    local p=piece(0.32,h==3 and 0.44 or 1,0.65,1.2*i,0.52,0,h==3 and c or h==5 and cream or gold)
    p.CFrame=p.CFrame*CFrame.Angles(0,0,-i*0.48)
   end
  end
 end
 m:ScaleTo(scale or 1)
 return m
end
function A.wear(character,h,held)
 local old=character:FindFirstChild("TossHat")
 if old then old:Destroy() end
 local limb=held and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")) or character:FindFirstChild("Head")
 if not limb then return end
 local hat=A.hat(character,h,1.08)
 hat.Name="TossHat"
 hat:PivotTo(limb.CFrame*CF(held and 0.75 or 0,held and -limb.Size.Y/2 or limb.Size.Y/2,held and -0.65 or 0)*CFrame.Angles(0,math.pi,0))
 for _,p in ipairs(hat:GetChildren()) do
  p.Massless=true
  local weld=Instance.new("WeldConstraint")
  weld.Part0=limb
  weld.Part1=p
  weld.Parent=p
  p.Anchored=false
 end
 return hat
end
local colors={Rabbit=0xFFE4CC,Chicken=0xFFFDF0,Cow=cream,Sheep=0xFFFBEE,Cat=0xE88B45,
 Deer=0xB26C44,Fox=0xF76923,Wolf=0x76899B,Bear=0x915637,Horse=0xA25C41,Lion=0xFFA42F,
 Elephant=0x8C99BA,Giraffe=0xFFC53A,Zebra=cream,Tiger=0xFF9429,Penguin=0x364968,
 Mammoth=0x825240,Unicorn=0xFFF1FF,["Space Whale"]=0x7975E8,["Lava Dragon"]=0xFA4928,
 ["World Turtle"]=0x5CC584,["Void Serpent"]=0x6D51B2,["Dark Leviathan"]=0x323564,
 ["Primordial Dragon"]=0x56DCDA,["Alien Dragon"]=0xBD79FF,["T-Rex"]=0x72AF4A,
 Crocodile=0x88BC49,Scorpion=0xBE653E,Cobra=0xD5A13E,Camel=0xE6AA57,
 Phoenix=0xFF6A34,["Chocolate Bunny"]=0x935B42,["Gummy Bear"]=0xFF5685,["Polar Bear"]=0xF7FAFF}
local function finishAnimal(m,head,c,scale,pet)
 if pet then
  local hat=A.hat(m,pet.h,pet.h==1 and meshes and 1 or 1.14)
  hat:PivotTo(head.HatAttachment.WorldCFrame)
  if pet.combo or pet.m>=4 then
   local spark=Instance.new("Sparkles")
   spark.SparkleColor=A.color(pet.combo and gold or c)
   spark.Parent=head
  end
 end
 m:ScaleTo(scale)
 return m
end
function A.animal(parent,name,scale,pet)
 local m=A.model(parent,name)
 local c=colors[name] or ({0x4AC699,0xFFA4BA,0x99BFFF,0xED9860,0xC5A0FF})[1+#name%5]
 local bird=name=="Chicken" or name=="Penguin" or name=="Phoenix"
 local bunny=name=="Rabbit" or name=="Chocolate Bunny"
 local stripe=name=="Zebra" or name=="Cow" or name=="Tiger"
 local dummy=name=="Trainer"
 local aquatic=name=="Space Whale" or name=="Dark Leviathan"
 local reptile=name=="Cobra" or name=="Void Serpent" or name=="Crocodile" or name=="T-Rex"
 local horned=name=="Deer" or name=="Fairy Deer" or name=="Triceratops"
 if dummy then c=0xFF9549 end
 if pet and pet.m>1 then c=R.mutations[pet.m][3] end
 if name=="Chicken" and meshes then
  for key,template in pairs(meshes) do
   if key~="Cap" then
    local piece=template:Clone()
    if pet and pet.m>1 and not key:find("Leg") then piece.Color=A.color(c) end
    piece.Parent=m
   end
  end
  return finishAnimal(m,m.Head,c,scale,pet)
 end
 local function part(x,y,z,w,b,d,col,glow)
  return A.block(m,V(w,b,d),V(x,y,z),col,false,glow)
 end
 if dummy then
  part(0,1,-0.5,0.45,2,0.45,dark)
  part(0,0.18,-0.5,2,0.36,1.5,gold)
 else
  part(0,1.23,-1.13,1.98,1.5,2.45,c)
  part(0,1.63,-2.44,0.55,0.59,0.58,cream)
  if name:find("Lion") then part(0,2.1,-0.49,2.77,2.35,1,0xA65224) end
  if name=="World Turtle" then part(0,1.85,-1.54,2.66,1.42,2.5,0x215955) end
  if name=="Camel" then part(0,2.04,-1.7,1.42,1.06,1.06,c) end
  if name=="Sheep" then part(0,1.62,-1.34,2.35,1.76,2.18,cream) end
  if reptile or name=="Spinosaurus" or name:find("Dragon") then
   for j=1,4 do
    part(0,1.22,-2-j*0.57,1.5-j*0.28,1.25-j*0.19,0.7,c)
    part(0,2.13-j*0.1,-1-j*0.65,0.32,0.55,0.42,gold)
   end
  end
  if name=="Scorpion" then
   part(0,2.25,-2.6,0.52,2,0.52,c)
   part(0,3.35,-2.26,0.51,0.57,1.19,dark)
  end
  if name=="Giraffe" then part(0,2.25,-0.68,1,2.5,1,c) end
 end
 local y=name=="Giraffe" and 3.42 or 2.06
 local head=part(0,y,0,2.15,1.72,1.68,c)
 head.Name="Head"
 local anchor=Instance.new("Attachment")
 anchor.Name="HatAttachment"
 anchor.Position=V(0,0.86,0)
 anchor.Parent=head
 for _,i in ipairs({-1,1}) do
  part(i*0.54,y+0.08,0.86,0.22,0.32,0.085,dark)
  part(i*0.54-0.04,y+0.16,0.91,0.072,0.08,0.03,cream)
  if not dummy then
   if aquatic then
    part(i*0.92,1.46,-2.63,1.53,0.38,0.94,c)
    part(i*1.24,1.35,-0.55,1.08,0.34,0.87,c)
    part(i*0.66,1.19,-0.5,0.26,0.33,0.27,gold,true)
   else
    for j=0,1 do part(i*0.64,0.36,-0.36-j*1.58,0.52,0.72,0.56,bird and gold or dark) end
   end
   if horned then
    part(i*1.13,y+1.05,-0.21,0.24,1.38,0.28,cream)
    part(i*1.36,y+1.37,-0.21,0.59,0.22,0.27,cream)
   end
   if name=="Mammoth" or name=="Triceratops" then part(i*0.74,y-0.33,1.27,0.23,0.32,1.23,cream) end
   if name=="Scorpion" then part(i*1.25,1.05,0.9,0.77,0.65,1.48,c) end
   if bird then
    part(i*1,1.34,-1.22,0.42,0.86,1.22,cream)
   else
    local big=name=="Elephant" or name=="Mammoth"
    part(i*0.95,y+(big and 0 or 0.78),-0.26,big and 1.18 or 0.47,bunny and 1.78 or big and 1.56 or 0.64,0.5,c)
    if bunny then part(i*0.95,y+1.23,0.005,0.24,0.75,0.05,0xFC93A1) end
   end
   if stripe then
    part(i*0.99,1.46,-1.63,0.08,1,0.58,dark)
    part(i*0.72,y+0.63,0.83,0.56,0.43,0.06,dark)
   end
   if name:find("Dragon") or name=="Pegasus" or name=="Griffin" or name=="Angel Lion" or name=="Phoenix" then
    local wing=name:find("Dragon") and 0x8854BF or name=="Phoenix" and gold or cream
    part(i*1.42,2.01,-1.53,1.24,1.38,0.59,wing)
    part(i*2.07,2.57,-1.57,0.68,1.28,0.52,wing)
    part(i*2.56,3.19,-1.61,0.39,1.18,0.41,wing)
   end
  end
 end
 if name=="Chicken" then part(0,y+0.97,0,0.45,0.4,1,0xF44439) end
 if name=="Unicorn" then part(0,y+0.89,0.8,0.27,1.24,0.25,gold,true) end
 part(0,y-0.33,0.91,bird and 0.62 or 0.89,0.46,0.4,bird and gold or cream)
 if reptile then
  part(0,y-0.28,1.22,1.55,0.53,1.03,c)
  for i=-1,1 do part(i*0.51,y-0.59,1.61,0.21,0.26,0.2,cream) end
 elseif not bird then part(0,y-0.19,1.15,0.32,0.21,0.14,dark) end
 if name=="Elephant" or name=="Mammoth" then part(0,y-0.8,1.24,0.5,1.41,0.59,c) end
 return finishAnimal(m,head,c,scale,pet)
end
return A
