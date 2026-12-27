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
 Instance.new("SpecialMesh",p).MeshType=Enum.MeshType.Sphere
 return p
end
local angle=CFrame.Angles
function A.hat(parent,h,scale,stitch)
 local m=A.model(parent,R.hats[h][1])
 local ink=R.hats[h][5]
 local trim=stitch and 0xFF69BD or gold
 local function ring(y,r,height,color)
  return A.disc(m,V(0,y,0),r,height,color)
 end
 local function bar(pos,size,col,roll)
  local p=A.block(m,size,pos,col)
  p.CFrame*=angle(0,0,roll or 0)
  return p
 end
 local function star(x,y,z,r)
  for i=0,4 do
   local p=bar(V(),V(.31*r,.64*r,.09),trim)
   p.CFrame=CF(x,y,z)*angle(0,0,i*math.pi*.4)*CF(0,.31*r,0)
  end
  A.disc(m,V(x,y,z+.04),r*.23,.07,cream,true)
 end
 if h==1 then
  A.ball(m,V(0,.28,0),V(2.04,1.39,2.02),ink)
  ring(.16,1.01,.33,ink)
  ring(.035,1.02,.085,0x871D4A)
  for i=-2,2 do
   bar(V(.34*i,.015-.027*i*i,1.03-.085*i*i),V(.39,.13,1.11),ink,-.14*i)
   bar(V(.34*i,-.043-.027*i*i,1.5-.085*i*i),V(.39,.044,.19),0x5CECF8,-.14*i)
  end
  ring(.98,.145,.09,trim)
  A.disc(m,V(0,.45,.976),.373,.08,dark,true)
  star(0,.45,1.04,.51)
 elseif h==2 then
  ring(.01,1.55,.13,0xD48739)
  ring(.09,1.5,.105,0xFFDE82)
  for i=0,3 do ring(.21+.18*i,.97-.047*i,.19,i%2==0 and ink or 0xFFCB62) end
  ring(.32,1,.23,0xF04B5B)
  for i=1,7 do
   local a=i*math.pi*2/7
   A.ball(m,V(.47+.234*math.sin(a),.47+.234*math.cos(a),.89),V(.24,.24,.14),cream)
  end
  A.disc(m,V(.47,.47,.99),.157,.11,0xFE992B,true)
 elseif h==3 then
  for i=0,4 do ring(.07+.176*i,1.23-.095*i,.19,i==1 and 0x73EBEE or ink) end
  ring(.895,.855,.085,0x084B92)
  A.disc(m,V(0,.53,1.025),.265,.09,cream,true)
  for _,i in ipairs({-1,1}) do
   bar(V(.103*i,.53,1.093),V(.13,.32,.07),0x1588F2,-.58*i)
   A.ball(m,V(i*.57,.52,.87),V(.17,.17,.17),cream)
  end
 elseif h==4 then
  ring(.04,1.31,.16,ink)
  for _,i in ipairs({-1,1}) do
   bar(V(i*1.3,.27,0),V(.72,.17,1.6),ink,.82*i)
   bar(V(i*1.54,.54,0),V(.11,.18,1.58),0x63312C,.82*i)
   A.ball(m,V(.34*i,.75,0),V(1.08,.58,1.64),ink)
  end
  ring(.44,.95,.68,ink)
  ring(.31,.98,.27,0x653040)
  A.disc(m,V(0,.35,1),.26,.1,trim,true)
  bar(V(0,.35,1.07),V(.26,.26,.08),0x42EDD2,math.pi/4)
 elseif h==6 then
  A.ball(m,V(0,.27,0),V(2.15,1.36,2.11),ink)
  ring(.08,1.09,.19,0x96EC6B)
  for _,i in ipairs({-1,1}) do
   A.ball(m,V(i*.59,.86,.31),V(.73,.76,.69),ink)
   A.disc(m,V(i*.59,.91,.64),.267,.105,cream,true)
   A.disc(m,V(i*.59,.92,.709),.155,.069,dark,true)
   A.disc(m,V(i*.54,.98,.753),.056,.027,cream,true)
   bar(V(i*.12,.4,1.024),V(.27,.061,.065),dark,i*.32)
   A.ball(m,V(i*.59,.37,.87),V(.24,.12,.07),0xFF899B)
  end
 elseif h==7 then
  ring(.12,1.04,.26,ink)
  ring(.245,1.052,.06,0x64FBFF)
  for j=-3,3 do
   local pane=bar(V(),V(.39,.44,.23),j%2==0 and 0x27C8FF or 0x219BEE)
   pane.CFrame=angle(0,j*.325,0)*CF(0,.045,1.045)*angle(-.24,0,0)
   pane.Material=Enum.Material.Neon
  end
  for _,i in ipairs({-1,1}) do
   bar(V(1.04*i,.44,-.27),V(.19,.65,1.13),ink).CFrame*=angle(.68,0,0)
   bar(V(1.14*i,.44,-.27),V(.07,.18,1.13),cream).CFrame*=angle(.68,0,0)
  end
  star(0,.35,1.1,.38)
 elseif h==8 then
  ring(.27,1.035,.51,ink)
  ring(.068,1.08,.12,0xFFF09B)
  ring(.49,1.063,.13,trim)
  ring(.57,.89,.24,0xCE3154)
  for i=0,7 do
   local axis=angle(0,i*math.pi/4,0)
   local len=i%2==0 and .99 or .63
   local point=bar(V(),V(.32,len,.21),gold)
   point.CFrame=axis*CF(0,.49+len*.43,.977)*angle(.23,0,0)
   A.ball(m,axis:PointToWorldSpace(V(0,.49+len*.9,1.1)),V(.32,.32,.32),i%2==0 and 0xFFF4AD or 0xFF536D)
  end
  bar(V(0,.53,1.134),V(.48,.48,.11),0x34F3EE,math.pi/4)
 else
  ring(.025,1.31,.17,ink)
  ring(-.04,1.315,.055,0xD781FF)
  ring(.76,.91,1.46,ink)
  ring(1.47,1.01,.14,trim)
  ring(1.56,.94,.065,0x6841B0)
  ring(.39,.94,.42,0x9763E9)
  for _,i in ipairs({-1,1}) do
   bar(V(i*.28,.41,.94),V(.49,.36,.15),0xDD82FF,.28*i)
   star(.48*i,1.04,.8,.21)
  end
  star(0,.43,1.08,.47)
 end
 for i=0,9 do
  local p=bar(V(),V(.145,.05,.045),stitch and trim or cream)
  local r=({1.019,1.552,1.235,1.315,1.32,1.097,1.05,1.087})[h]
  p.CFrame=angle(0,math.pi*(i+.5)/5,0)*CF(0,h==1 and .23 or .05,r)*angle(0,0,.2)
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
local coats={0xFFDE49,0xFFF5EC,0xFFF3D0,0xB57349,0xFF7634,0xA55B38,0xDAF9FF,0x22456D,0xFFFBF2,0xFFEBFF,0xEBFDFF,0xCAB3FF,0xFFBA22,0xFF9660,0xACDFF3,0xFFB0D2,0x23375B,0xFC6C34}
function A.finish(m,kind)
 for _,p in m:GetChildren() do
  if p:IsA("BasePart") and (p.Name=="Ear" or p.Name=="Coat" or p.Name=="Head" or p.Name=="Wing") then
   p.Color=kind==2 and A.color(0xFFC436) or Color3.fromHSV((p.Position.Y*.18+p.Position.X*.09)%1,.7,1)
   p.Material=kind==2 and Enum.Material.Metal or Enum.Material.SmoothPlastic
  end
 end
end
function A.animal(parent,s,scale,pet)
 local m=A.model(parent,R.species[s])
 local c=coats[s]
 local bird=s==1 or s==8 or s==11 or s==13 or s==17
 local y=(s==11 or s==12) and 3.2 or bird and 1.57 or 2
 local function piece(x,b,z,w,h,d,col,name,roll,round)
  local p=A.block(m,V(w,h,d),V(x,b,z),col)
  if round then Instance.new("SpecialMesh",p).MeshType=Enum.MeshType.Sphere end
  p.Name=name or (col==c and "Coat" or "Detail")
  if roll then p.CFrame*=angle(0,0,roll) end
  return p
 end
 local head=piece(0,y,0,2.13,1.82,1.82,c,"Head")
 local socket=Instance.new("Attachment",head)
 socket.Name="HatSocket" socket.CFrame=CF(0,.94,0)*angle(0,0,.045)
 if not bird or s==11 then
  piece(0,1.22,-1.12,1.84,1.43,2.13,c)
  if s==11 or s==12 then piece(0,2.12,-.39,.95,1.66,.91,c) end
  piece(0,1.51,-2.24,.69,.68,.74,cream,nil,nil,true)
 end
 if s==1 and not pet then piece(0,y+1,0,.33,.5,.43,0xFF942D,"Tuft",-.35) end
 if s==13 then
  for j=1,3 do piece(0,1.41,-.54-j*.53,1.46,1.24,.55,j==2 and c or dark) end
 elseif s==14 then
  piece(.69,2.09,-2.25,.44,1.76,.42,c,nil,-.21)
  piece(.86,2.86,-2.25,.46,.34,.44,cream,nil,-.21)
  for j=-1,1 do piece(.24*j,y+.7,.923,.112,.37,.045,0xA04031,nil,.19*j) end
 elseif s==18 then
  for j=1,3 do piece(0,2.04,-.54*j,.23,.72,.49,gold,nil,.23) end
 elseif s==5 then
  piece(.42,1.79,-2.43,.88,1.85,.81,c,nil,-.56)
  piece(.89,2.55,-2.43,.85,.63,.83,cream,nil,-.56)
 elseif s==8 then
  piece(0,1.23,.897,1.69,1.08,.18,cream,nil,nil,true)
 elseif s==11 then
  piece(0,y+.78,.58,.72,.32,.74,0xFE4451)
 end
 for _,i in ipairs({-1,1}) do
  piece(.54*i,.32,.1,.62,.64,bird and 1.08 or .69,bird and 0xFF992E or dark,"Foot")
  if bird then
   piece(1.18*i,y-.28,-.08,.46,1.09,1.31,s==1 and 0xFFB22D or s==11 and dark or s==13 and 0xB6FCFF or c,"Wing",nil,true)
  else
   piece(.55*i,.33,-1.74,.59,.66,.69,dark)
   local floppy=s==4
   local tall=s==2 or s==12 or s==5 or s==14
   local length=s==2 and 1.99 or tall and 1.17 or floppy and 1.34 or .74
   local e=floppy and 0x8C482C or c
   local b=y+(floppy and .07 or .9)
   local x=floppy and 1.13 or 1.09
   if s==15 then
    piece(i*1.04,1.06,-.55,.57,.35,1.79,0x579ECA,nil,i*.29,true)
    for j=-1,1 do piece(i*.59,y-.31+j*.11,1.02,.45,.039,.04,dark,nil,i*j*.22) end
   elseif s==16 then
    for j=-1,1 do
     piece(i*1.32,y+j*.52,-.13,.87,.25,.31,0xF73379,nil,i*j*.61)
     piece(i*1.66,y+j*.75,-.13,.29,.35,.36,0xFF618E,nil,i*j*.61,true)
    end
   elseif s==18 then
    piece(i*1.02,y+.94,-.45,.32,1.16,.34,0xFFE28A,nil,-i*.48)
    piece(i*1.18,1.96,-1.63,1.23,1.61,.29,0xFFBC31,nil,-i*.67)
    piece(i*1.51,2.59,-1.67,.24,.91,.39,c,nil,-i*.6)
   else
    piece(i*x,b,-.26,.63,length,.61,e,"Ear",-i*.29,s~=5 and s~=14)
   end
   if tall then piece(i*(x+.045),b+.12,.023,.28,length*.62,.11,0xFF9C9C,"InnerEar",-i*.29,true) end
   if s==6 then
    piece(i*1.35,y+1.36,-.52,.21,1.81,.25,0xFFE0A4,nil,-.28*i)
    piece(i*1.72,y+1.65,-.52,.64,.2,.24,0xFFE0A4,nil,.35*i)
    piece(i*1.98,y+1.94,-.52,.19,.55,.23,0xFFE0A4)
    piece(i*.81,y+.52,.934,.12,.13,.045,cream)
   elseif s==3 then
    piece(i*.98,1.28,-1.42,.1,.81,.85,dark)
    piece(i*.83,y+.74,-.42,.24,.88,.32,0xFFCC81,nil,-i*.33)
   elseif s==7 or s==10 or s==12 then
    piece(i*.73,1.58,-1.39,1.25,1.74,1.96,cream,nil,nil,true)
    piece(i*.86,y-.38,.36,.75,.79,1.21,cream,nil,nil,true)
   elseif s==9 then
    piece(i*.68,y-.61,.93,.46,.15,.08,0x8BD6F9,nil,.25*i)
   end
  end
  if s==5 or s==8 or s==17 then piece(i*.53,y-.12,.91,.94,1.18,.16,cream,nil,nil,true) end
  if i==1 and (s==3 or s==4 or s==7) then
   piece(.5,y+.14,.916,.92,1.13,.13,s==3 and 0x774554 or s==4 and 0x9A4E2B or 0x99BEDC,nil,-.31,true)
  end
  piece(.52*i,y+.1,1.006,.25,.34,.11,dark,"Eye",nil,true)
  piece(.52*i-.039,y+.183,1.061,.085,.085,.035,0xFFFFFF,"Glint",nil,true)
  piece(.68*i,y-.18,1,.31,.123,.07,0xFF858B,nil,nil,true)
  if not bird then piece(.115*i,y-.496,1.297,.25,.058,.07,dark,nil,.23*i) end
 end
 if s==17 then
  piece(0,y-.28,1.52,.78,.57,1.24,0xFFAC1D)
  piece(0,y-.32,2.14,.72,.48,.28,0xFF4939)
 elseif s==13 then
  piece(0,y-.32,.949,.45,.13,.12,dark)
 elseif bird then
  piece(0,y-.23,1.17,.58,.34,s==11 and 1.28 or .51,0xFF9823)
 else
  piece(0,y-.31,1.08,s==3 and .99 or .82,.59,.41,s==3 and 0xFFAEAD or cream,nil,nil,true)
  piece(0,y-.2,1.295,.28,.17,.1,s==2 and 0xFB768A or dark,nil,nil,true)
 end
 if pet then
  if pet.m>1 then A.finish(m,pet.m) end
  A.hat(m,pet.h,.96,pet.stitch):PivotTo(socket.WorldCFrame)
 end
 m:ScaleTo(scale or 1)
 return m
end
return A
