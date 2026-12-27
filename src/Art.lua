local R=require(script.Parent.Rules)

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

function A.disc(m,pos,r,h,col,face,glow)
 local p=A.block(m,V(h,r*2,r*2),pos,col,false,glow)
 p.Shape=Enum.PartType.Cylinder
 p.CFrame=CF(pos)*(face and CFrame.Angles(0,math.pi/2,0) or CFrame.Angles(0,0,math.pi/2))
 return p
end
function A.ball(m,pos,size,c)
 local p=A.block(m,size,pos,c)
 p.Shape=Enum.PartType.Ball
 return p
end
function A.hat(parent,h,scale,stitch)
 local m=A.model(parent,R.hats[h][1])
 local c=R.hats[h][5]
 local edge=stitch and 0xFF79CC or gold
 local function band(y,r,b,col) return A.disc(m,V(0,y,0),r,b,col) end
 if h==1 then
  A.ball(m,V(0,.24,0),V(1.94,1.18,1.88),c)
  band(.12,.965,.28,c)
  band(-.015,.95,.066,dark)
  for j=0,5 do
   local axis=CFrame.Angles(0,j*math.pi/3,0)
   for n=1,4 do
    local t=n*.33
    local p=A.block(m,V(.024,.026,.18),V(),edge)
    p.CFrame=axis*CF(0,.25+.59*math.cos(t),.97*math.sin(t))*CFrame.Angles(t*.68,0,0)
   end
  end
  for j=-4,4 do
   local x=j*.2
   for layer=0,1 do
    local p=A.block(m,V(.22,.075,1-x*x*.58),V(x,.09-x*x*.19-layer*.067,1.06-x*x*.18),layer==0 and c or dark)
    p.CFrame*=CFrame.Angles(.1,0,-x*.35)
   end
  end
  band(.84,.13,.085,edge)
  A.disc(m,V(0,.4,.925),.32,.07,dark,true)
  for j=0,4 do
   local p=A.block(m,V(.103,.22,.04),V(),edge)
   p.CFrame=CF(0,.4,.98)*CFrame.Angles(0,0,j*math.pi*.4)*CF(0,.11,0)
  end
 else
  band(.04,({0,1.58,1.22,1.54,1.26})[h],.15,c)
  band(h==5 and .71 or .43,.9,h==5 and 1.46 or .86,c)
  band(.28,.92,.19,h==2 and 0xF44343 or edge)
  if h==3 then band(.15,1.09,.2,c) band(.85,.84,.08,cream) end
  if h==4 then
   for _,i in ipairs({-1,1}) do
    local b=A.block(m,V(.45,.14,1.68),V(i*1.36,.23,0),c)
    b.CFrame*=CFrame.Angles(0,0,i*.78)
   end
  end
  if h==5 then band(1.44,.95,.1,edge) end
 end
 m:ScaleTo(scale or 1)
 return m
end
function A.attach(character,m,part,offset)
 m:PivotTo(part.CFrame*offset)
 for _,p in m:GetDescendants() do
  if p:IsA("BasePart") then
   p.Massless=true
   local w=Instance.new("WeldConstraint")
   w.Part0=part w.Part1=p w.Parent=p
   p.Anchored=false
  end
 end
 m.Parent=character
end
function A.wear(char,d)
 local old=char:FindFirstChild("TossHat")
 if old then old:Destroy() end
 local head=char:FindFirstChild("Head")
 if not head then return end
 local hat=A.hat(nil,d.h,1.04,d.stitch)
 hat.Name="TossHat"
 local a=head:FindFirstChild("StarCapSocket") or Instance.new("Attachment",head)
 a.Name="StarCapSocket" a.CFrame=CF(0,head.Size.Y*.46,0)*CFrame.Angles(0,math.pi,0)
 A.attach(char,hat,head,a.CFrame)
end
local coats={0xFFDE49,0xFFF5EC,0xFFF3D0,0xB57349,0xFF7634,0xA55B38,0xDAF9FF,0x22456D,0xFFFBF2,0xFFEBFF,0xEBFDFF,0xCAB3FF}
function A.finish(m,kind)
 for _,p in m:GetChildren() do
  if p:IsA("BasePart") and (p.Name=="Coat" or p.Name=="Head" or p.Name=="Wing") then
   p.Color=kind==2 and A.color(0xFFC436) or Color3.fromHSV((p.Position.Y*.18+p.Position.X*.09)%1,.7,1)
   p.Material=kind==2 and Enum.Material.Metal or Enum.Material.SmoothPlastic
  end
 end
end
function A.animal(parent,s,scale,pet)
 local m=A.model(parent,R.species[s])
 local c=coats[s]
 local bird=s==1 or s==8 or s==11
 local y=s>=11 and 3.2 or bird and 1.57 or 2
 local function piece(x,b,z,w,h,d,col,name)
  local p=A.block(m,V(w,h,d),V(x,b,z),col)
  p.Name=name or (col==c and "Coat" or "Detail")
  return p
 end
 local head=piece(0,y,0,2.23,1.89,1.9,c,"Head")
 local socket=Instance.new("Attachment",head)
 socket.Name="HatSocket" socket.CFrame=CF(0,.95,0)*CFrame.Angles(0,0,.105)
 if not bird or s==11 then
  piece(0,1.34,-1.16,1.92,1.47,2.16,c)
  piece(0,y*.68,-.34,.96,y*.68,.93,c)
  piece(0,1.68,-2.3,.66,.66,.76,cream)
 elseif s==8 then piece(0,1,0,1.9,1.44,2,cream) end
 if s==5 then piece(0,2,-2.48,.85,1.45,.82,c).CFrame*=CFrame.Angles(-.48,0,0) end
 if s==1 and not pet then piece(0,y+1,0,.32,.45,.42,0xFFA72C,"Tuft") end
 for _,i in ipairs({-1,1}) do
  local x=.53*i
  piece(x,y+.09,.968,.25,.34,.09,dark,"Eye")
  piece(x-.04,y+.17,1.02,.088,.089,.03,0xFFFFFF,"Glint")
  piece(x*1.4,y-.2,.971,.3,.115,.05,0xFF8D84)
  piece(x,.36,.07,.57,.72,.78,bird and 0xFF931A or dark,"Foot")
  if bird then
   piece(i*1.18,y-.28,-.08,.44,.98,1.21,s==1 and 0xFFBC2F or c,"Wing")
  else
   piece(x,.36,-1.8,.54,.72,.58,dark)
   local ear=s==2 and 1.99 or s==4 and 1.12 or .69
   local b=y+(s==4 and .03 or .88)
   piece(i*1.05,b,-.31,.55,ear,.53,c).CFrame*=CFrame.Angles(0,0,-i*.21)
   if s==2 then piece(i*1.16,b+.53,-.03,.23,.81,.06,0xFFB0CA) end
   if s==3 then piece(i*.98,1.42,-1.45,.12,.8,.76,dark) piece(i*.73,y+.69,.95,.65,.48,.08,dark) end
   if s==6 then piece(i*1.25,y+1.28,-.46,.24,1.73,.25,cream) piece(i*1.46,y+1.58,-.46,.65,.2,.24,cream) end
   if s==7 or s==10 or s==9 then A.ball(m,V(i*.99,y+.83,-.3),V(.88,.88,.88),c) end
   if s==10 or s==7 then A.ball(m,V(i*.64,1.59,-1.44),V(1.6,1.92,2.13),cream) end
  end
 end
 piece(0,y-.27,1.12,bird and .6 or .89,.42,s==11 and 1.37 or .45,bird and 0xFF9123 or cream)
 if not bird then piece(0,y-.15,1.37,.3,.17,.09,dark) end
 if pet then
  if pet.m>1 then A.finish(m,pet.m) end
  A.hat(m,pet.h,.96,pet.stitch):PivotTo(socket.WorldCFrame)
 end
 m:ScaleTo(scale or 1)
 return m
end
return A
