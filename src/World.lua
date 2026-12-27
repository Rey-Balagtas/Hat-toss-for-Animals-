local R=require(game.ReplicatedStorage.Rules)
local A=require(game.ReplicatedStorage.Art)
local V,F,rot=Vector3.new,CFrame.new,CFrame.Angles
local W={plots={},boards={}}
local world=A.model(workspace,"HatThrowWorld")
local plaza=A.model(world,"Plaza")
local spawn=Instance.new("SpawnLocation",plaza)
spawn.Anchored=true spawn.Transparency=1 spawn.CanCollide=false spawn.Duration=0 spawn.Size=V(3,.2,3) spawn.Position=V(0,.1,34)
local field=A.model(world,"AnimalField")
local plots=A.model(world,"Plots")
local wood,tan,white,green=0xA7592C,0xFFD287,0xFFFAEB,0x82D846
local function block(m,x,y,z,w,h,d,c,solid,glow)
 return A.block(m,V(w,h,d),V(x,y,z),c,solid,glow)
end
local function sign(p,t,y,w,dist)
 local l=A.label(p,t,y,w or 190,dist or 40)
 l.Font=Enum.Font.FredokaOne
 l.TextSize=18
 return l
end
local function spool(parent,x,y,z,r,c)
 local m=A.model(parent,"ThreadSpool")
 for _,k in ipairs({0,1.8}) do A.disc(m,V(x,y+(k+.1)*r,z),r,.2*r,0xFFCD82) end
 A.disc(m,V(x,y+r,z),.79*r,1.68*r,c)
 for n=1,3 do
  local p=A.disc(m,V(x,y+r*(.33+n*.33),z),.801*r,.055*r,white)
  p.CFrame*=rot(0,0,.15)
 end
 A.disc(m,V(x,y+2*r,z),.32*r,.065*r,0x703934)
end
local function pine(m,x,y,z)
 block(m,x,y+2,z,1.3,5,1.3,wood)
 for j=1,3 do
  local p=block(m,x,y+2+j*2,z,9-j*2,3,9-j*2,j==3 and 0xA2EF63 or j==2 and 0x5CD455 or 0x259D70)
  p.CFrame*=rot(0,.25*j,0)
 end
 for _,side in ipairs({-1,1}) do
  A.ball(m,V(x-3.21*side,y+4.51,z+side),V(1.12,1.22,1.12),0xFF6966)
 end
end
local function marquee(parent,x,y,z,w,h,text,c,reverse)
 local p=block(parent,x,y,z,w,h,.52,0x261E4B)
 block(parent,x,y+h*.5,z,w+.23,.17,.59,c,false,true)
 block(parent,x,y-h*.5,z,w+.23,.17,.59,c,false,true)
 local screen=Instance.new("SurfaceGui")
 screen.Face=reverse and Enum.NormalId.Front or Enum.NormalId.Back
 screen.CanvasSize=Vector2.new(720,math.floor(720*h/w))
 screen.LightInfluence=0 screen.Parent=p
 local title=Instance.new("TextLabel")
 title.Size=UDim2.fromScale(.93,.82) title.Position=UDim2.fromScale(.035,.09)
 title.TextColor3=A.color(c) title.BackgroundTransparency=1 title.TextScaled=true
 title.Font=Enum.Font.FredokaOne title.Text=text title.Parent=screen
end
local function pinwheel(parent,x,y,z,c,scale)
 local m=A.model(parent,"Pinwheel")
 block(m,0,3,0,.49,6,.5,0xFFCB80)
 for n=0,5 do
  local blade=block(m,0,0,0,1.45,2.45,.28,n%2==0 and c or white)
  blade.CFrame=F(0,6,.35)*rot(0,0,n*math.pi/3+.19)*F(.43,1.52,0)*rot(0,.27,-.26)
 end
 A.disc(m,V(0,6,.87),.68,.48,0xFFCE29,true)
 m:ScaleTo(scale) m:PivotTo(F(x,y,z))
end
local function balloon(parent,x,y,z,c)
 local m=A.model(parent,"Balloon")
 A.ball(m,V(x,y,z),V(10,12,10),c)
 A.disc(m,V(x,y,z),5.05,.91,white)
 A.disc(m,V(x,y-4.85,z),2.9,.83,0xFFC451)
 for _,i in ipairs({-1,1}) do block(m,x+i*1.18,y-6.64,z,.19,3,.19,wood) end
 block(m,x,y-8.26,z,3.38,1.6,2.72,0xAC5430)
 block(m,x,y-7.53,z,3.55,.32,2.92,0xFFCB6D)
end
-- A stitched carpet connects both stalls to the starting line.
for i=-9,8 do
 for j=0,12 do
  local path=j>=11 or j==1 or j==4 or (math.abs(i+.5)<1 and j<=4)
  local grass=(i+j)%2==0 and 0x68D94C or 0x75DE55
  local tile=block(plaza,5+i*10,-1,5+j*10,10,2,10,path and ((i+j)%2==0 and 0xF4B86A or 0xFFD487) or grass,true)
  if not path then tile.TopSurface=Enum.SurfaceType.Studs end
 end
end
block(plaza,0,.028,19,37,.052,32,0x126883)
block(plaza,0,.068,19,35,.044,32,0x26B6B9)
for _,side in ipairs({-1,1}) do
 for j=1,10 do block(plaza,side*16.5,.104,2+j*3,.27,.026,1.8,white) end
 for j=1,3 do block(plaza,side*2.36,.115,7+j*7,5.4,.045,.84,0xAFFFF2).CFrame*=rot(0,-side*.49,0) end
 for j=0,3 do
  local x=side*(24+j*10)
  A.disc(plaza,V(x,.08,32),3.92,.19,0x439644)
  A.disc(plaza,V(x,.23,32),3.55,.22,0xACE849)
  if j==0 then pinwheel(plaza,x,.25,32,0xFF497F,1.32)
  elseif j==1 then spool(plaza,x,.36,32,2,0xFFA828)
  else pine(plaza,x,.28,32) end
 end
 pinwheel(plaza,side*64,0,12,0x5DE1FF,2.3)
 balloon(plaza,side*38,24,-12,side==1 and 0xFF4D68 or 0x8065EF)
 marquee(plaza,side*31,5.1,2,12,3.2,side==1 and "SELL  >" or "<  HATS",side==1 and 0x73FFB0 or 0xFFDA43)
 block(plaza,side*31,2,2,.8,4,.8,wood)
end
block(plaza,0,-5,1,180,8,2,wood,true)
block(plaza,0,.13,2,44,.26,4,0xFFBF19,true)
for j=0,1 do
 for i=-11,10 do block(plaza,i*2+1,.29,1+j*2,2,.1,2,(j+i)%2==0 and 0xFFCC00 or 0xFFEE49).TopSurface=Enum.SurfaceType.Studs end
end
block(plaza,0,.39,4,44,.05,.45,white,false,true)
for _,i in ipairs({-1,1}) do
 block(plaza,i*23,3,2,.32,6,.32,wood)
 block(plaza,i*24.7,5.25,2,3.3,1.5,.24,0xFF4644)
 local wall=block(plaza,i*91,5,65,2,12,132,white,true)
 wall.Transparency=1
 for j=0,11 do
  pine(plaza,i*83,0,j*11)
  A.ball(plaza,V(i*78,1,j*11),V(6,4,5),0x56B947)
  for n=1,4 do block(plaza,i*(73+n),.41,j*11+n,.5,.74,.5,n%2==1 and white or 0xFFAADD) end
 end
end
local function grove(x,y,z,c,palm)
 block(field,x,y+2.4,z,1.25,4.8,1.25,wood)
 if palm then
  for n=1,6 do
   block(field,x,y,z,1.55,.55,5,c).CFrame=F(x,y+5,z)*rot(0,n*math.pi/3,0)*rot(.36,0,0)*F(0,0,2)
  end
 else
  for k=0,2 do
   local w=6.4-k*1.5
   local leaf=block(field,x,y+4.5+k*1.3,z,w,1.65,w,c)
   leaf.TopSurface=Enum.SurfaceType.Studs leaf.FrontSurface=Enum.SurfaceType.Studs
   leaf.CFrame*=rot(0,k*.38,0)
  end
 end
end
local colors={0x8CE942,0xFFBD67,0x94E8FF,0xB894FF,0xFFAB76}
local cliffs={0xC07147,0x963B38,0x387EB8,0x594890,0xCC535C}
for j=0,R.lastDepth/10-1 do
 local z=-5-j*10
 local region=j<8 and 1 or j<20 and 2 or j<36 and 3 or j<45 and 4 or 5
 local turf=colors[region]
 local band=block(field,0,-10,z,100,2,10,turf,true)
 band.TopSurface=Enum.SurfaceType.Studs
 if j%2==1 then band.Color=band.Color:Lerp(A.color(0x3A275A),.077) end
 for _,side in ipairs({-1,1}) do
  local x=side*56
  local h=3+(j*7+side)%5
  block(field,x,-9+h*.5,z,12,h,10,cliffs[region],true)
  block(field,x,-9+h,z,12,1.15,10,turf)
  block(field,side*49,-8.88,z,.6,.23,9.5,white)
  block(field,side*47,-8.86,z,.5,.21,3,0xFFF4B0)
  if j%3==1 then
   local rise=5+(j*11)%9
   block(field,side*70,-9+rise/2,z,18,rise,25,cliffs[region])
   block(field,side*70,rise-9,z,18,2,25,turf)
   if region==1 then
    pinwheel(field,x,h-8.5,z,0xFF5078,1.6)
    grove(side*70,rise-8,z,0x37A856,false)
   elseif region==2 then
    block(field,x,h-5,z,9,7,9,0xFFDA9C)
    for k=-2,2 do block(field,x+k*2.1,h-.96,z,2.1,1.22,11,k%2==0 and 0xF84A50 or white).CFrame*=rot(.1,0,0) end
    for _,k in ipairs({-1,1}) do block(field,x+k*2,h-4,z+4.54,2,2,.21,0x643654) end
    grove(side*70,rise-8,z,0xFC6636,false)
   elseif region==3 then
    for k=-1,1 do
     block(field,x+k*2.8,h-5,z,3,11-math.abs(k)*3,3,k==0 and 0xE3FAFF or 0x61CBFF).CFrame*=rot(0,.4,-k*.29)
    end
    pine(field,side*70,rise-8,z)
   elseif region==4 then
    for k=-1,1 do A.ball(field,V(x+k*4,h+1-math.abs(k)*2,z),V(9,8,10),white) end
    balloon(field,side*68,17+j%4,z,0xFA6991)
   else
    grove(x,h-8.5,z,0x24C68B,true)
    pinwheel(field,side*70,rise-8,z,0xFAA81F,1.77)
   end
  elseif j%3==0 then
   if region==1 or region==2 then
    grove(x,h-8.5,z,region==1 and 0x36C677 or 0xF84B2E,false)
   elseif region==3 then
    A.ball(field,V(x,h-7,z),V(8,6,9),white)
   elseif region==5 then
    A.disc(field,V(x,h-7,z),2.33,3,0xFFC235)
    A.disc(field,V(x,h-5,z),2.12,1,0xFFF1B2)
   end
  end
 end
 if j%5==0 then
  block(field,0,-8.94,z+5,100,.08,.27,white,false,true)
  for n=-1,1 do block(field,(-1)^j*58+n*8,23-math.abs(n)*2,z,11,5,9,white) end
 end
end
for i,zone in ipairs(R.zones) do
 local depth=-zone[3]
 if i>1 then block(field,0,-8.91,depth,99,.13,.52,white,false,true) end
 for _,side in ipairs({-1,1}) do
  block(field,side*49,-2,depth,.73,14,.73,0x51324B)
  A.ball(field,V(side*49,5.4,depth),V(1.7,1.7,1.7),0xFFD445)
  marquee(field,side*49,2.57,depth,14,3.56,string.upper(zone[1]),zone[4])
 end
end
-- Leave sky behind the final crown. Layer the peaks away from the flight lane.
block(field,0,-10.4,-625,420,1.3,150,0x42C9CF)
for i=1,32 do
 local x=math.sin(i*4.33)*72
 local z=-554-(i*7)%81
 block(field,x,-9.71,z,3+i%6,.1,.61,0xABFFF2)
end
for _,side in ipairs({-1,1}) do
 for j=1,4 do
  local x=side*(17+j*9)
  local z=-559-10*(j%2)
  A.disc(field,V(x,-9.42,z),7.8,1.5,0xFED890)
  A.disc(field,V(x,-8.61,z),6.15,.39,0x73DC69)
  grove(x,-8.4,z,0x25BC91,true)
 end
 balloon(field,side*33,11,-598,side==1 and 0xF9407A or 0x6849DC)
end
for i=-5,5 do
 local x=i*24
 local y=-6+math.abs(i)*3+3*math.sin(i*2.4)
 local z=-666-8*(i%3)
 block(field,x,y/2-6,z,17,y+12,18,0xE97052)
 block(field,x,y+3,z,13,6,14,0xFFB468)
 block(field,x,y+6,z,13,2,14,0xFFF6FF)
 block(field,x,y+8,z,8,3,9,0xFCE5FF)
 if i%2==0 then
  for j=-1,1 do
   block(field,x+j*5,y+13-math.abs(j)*1.6,z-15,6,4,7,0xFFF7FF)
  end
 end
end
block(plaza,0,9,131,182,20,4,wood,true)
block(plaza,0,20,131,182,4,5,0x4CEF1C)
A.disc(field,V(10,2,-691),19,2,0xFFB13C,true,false)
for j=-2,2 do
 local x=j*23
 block(plaza,x,8.52,122,22,.82,2,colors[j+3])
 for _,s in ipairs({-1,1}) do block(plaza,x+10.66*s,4,122,.68,8,1.33,wood) end
end
local wall=block(plaza,0,7,-.4,180,18,.5,white,true)
wall.Transparency=1
for i=1,R.players do
 local x,z=R.plot(i)
 local m=A.model(plots,"Plot"..i)
 local team=({0xFF607D,0xFFAF29,0x50E6C3,0x59B3FF,0xBA77FF,0xFA80EA})[i]
 block(m,x,.025,z+21,25,.04,41,0xA4ED67)
 for j=0,R.limit-1 do
  local px,pz=x-9+6*(j%4),z+6+9*math.floor(j/4)
  A.disc(m,V(px,.054,pz),2.55,.05,team)
  A.disc(m,V(px,.095,pz),2.32,.05,0xD6F58E)
 end
 marquee(m,x,1.6,z+41.85,11,2.65,"PEN   "..i,team,true)
 local function fence(cx,cz,count,dx,dz)
  for n=0,count do
   local post=block(m,cx+n*dx,1.25,cz+n*dz,.68,2.5,.68,wood,true)
   block(m,post.Position.X,2.52,post.Position.Z,.82,.22,.82,0xEF994A)
  end
  for _,y in ipairs({.86,1.93}) do
   block(m,cx+count*dx/2,y,cz+count*dz/2,math.abs(count*dx)+.22,.22,math.abs(count*dz)+.22,0xDE7631,true)
  end
 end
 for _,iSide in ipairs({-1,1}) do
  fence(x+13*iSide,z,7,0,6)
  fence(x+13*iSide,z,2,-4.5*iSide,0)
 end
 fence(x-13,z+42,4,6.5,0)
 for _,side in ipairs({-1,1}) do
  local sx=x+4*side
  block(m,sx,3.3,z,.82,2.2,.82,wood)
  A.disc(m,V(sx,4.48,z),.68,.22,0xFFDE83)
  A.ball(m,V(sx,4.94,z),V(1,1,1),0x3CE8C1)
 end
 local gate=block(m,x,.08,z,8,.15,8,0x44ED89)
 local label=sign(gate,"OPEN PEN",7,235,64)
 label.TextColor3=A.color(0x71FF8A)
 local face=Instance.new("ImageLabel",label.Parent)
 face.BackgroundTransparency=1 face.Position=UDim2.fromScale(.5,-1)
 face.AnchorPoint=Vector2.new(.5,0) face.Size=UDim2.fromOffset(46,46)
 local pad=block(m,x+9,.1,z-5,7,.2,5,0xFFBD22)
 local cap=sign(pad,"",2,170,18)
 local buy=block(m,x,.1,z-8,6,.2,6,0xFFCF32)
 local cost=sign(buy,"",6,215,19)
 for j=0,7 do
  local tick=block(m,x-8,.23,z-8,.65,.06,.28,white)
  tick.CFrame*=rot(0,j*math.pi/4,0)*F(0,0,2.65)
 end
 local ring=A.disc(m,V(x-8,.07,z-8),3.26,.14,0x54E5FF)
 A.disc(m,V(x-8,.16,z-8),2.91,.08,0x329EBB)
 W.plots[i]={m=m,x=x,z=z,label=label,face=face,cap=cap,cost=cost,ring=ring,gate=gate}
end
function W.refresh(p,reset)
 local a=W.plots[p.plot]
 local d=p.d
 a.label.Text=reset and "OPEN PEN" or p.user.DisplayName.." • "..#d.pens.."/"..d.slots.." 🐾\n+"..R.money(R.rate(d)).."/s"
 a.face.Image=reset and "" or "rbxthumb://type=AvatarHeadShot&id="..p.user.UserId.."&w=150&h=150"
 a.cap.Text=reset and "" or d.slots>=R.limit and "MAX" or "🐾 "..d.slots.." → "..(d.slots+2).."\n"..R.money(R.price(d.slots))
 local nextTier=R.training[d.gym+1]
 a.cost.Text=reset and "" or (d.gym>0 and "+"..R.training[d.gym][3].."/hit  " or "")..(nextTier and nextTier[1].." +"..nextTier[3].."\n"..R.money(nextTier[2]) or "MAX")
 if a.animals then a.animals:Destroy() end
 a.animals=A.model(a.m,"Residents")
 if not reset then
  for j,v in ipairs(d.pens) do
   local pet=A.animal(a.animals,v.s,math.min(1.98,1.04*R.sizes[v.k][3]),v)
   pet:PivotTo(F(a.x-9+6*((j-1)%4),.12,a.z+6+9*math.floor((j-1)/4))*rot(0,math.pi,0))
   pet:SetAttribute("CatchId",v.id)
  end
 end
 if a.dummy then a.dummy:Destroy() end
 if reset then return end
 local m=A.model(a.m,"Dummy")
 a.dummy=m
 local c=R.training[math.max(1,d.gym)][4]
 for j=1,4 do A.disc(m,V(0,.15*j,0),.76,.1,0x465474) end
 block(m,0,2,0,.6,3,.6,c)
 block(m,0,2.28,0,5,.46,.58,c)
 for _,i in ipairs({-1,1}) do
  block(m,i*2.24,2.63,0,.23,1,.22,wood).CFrame*=rot(0,0,-i*.55)
  block(m,i*.65,2.78,0,.44,.7,.54,tan)
 end
 for j=0,3 do A.disc(m,V(0,3.83,j*.14),1.54-j*.35,j==0 and .57 or .36,j%2==0 and 0xEF3840 or white,true) end
 for _,i in ipairs({-1,1}) do block(m,i*.19,3.94,.63,.1,.16,.06,wood) end
 block(m,0,3.62,.63,.32,.07,.06,wood)
 if d.gym==0 then for _,part in m:GetChildren() do part.Transparency=.55 end end
 m:PivotTo(F(a.x,.18,a.z-8)*rot(0,math.pi,0))
end
for _,side in ipairs({-1,1}) do
 local x=side*47
 block(plaza,x,1.5,5,15,3,5,wood,true)
 for j=-4,4 do block(plaza,x+j*1.7,6,5,1.72,.9,8,j%2==0 and white or side==-1 and 0x24BFFF or 0xFF3541).CFrame*=rot(.14,0,0) end
 for _,i in ipairs({-1,1}) do block(plaza,x+i*6,4,4,.6,5,.6,wood) end
 local desk=block(plaza,x,2.9,5,16,.35,6,tan)
 sign(desk,side==-1 and "HAT SHOP" or "SELL",3,148,65)
 if side==-1 then
  local h=A.hat(plaza,1,3) h.Name="ShopCap" h:PivotTo(F(x,7,5))
 else A.disc(plaza,V(x,9,5),2.55,.65,0xFFBC13,true,true) end
 for n=1,3 do
  spool(plaza,x+side*(7+n*3),0,6,1.33,({0xFC5180,0x4CD6EE,0x9354D7})[n])
 end
 for j=-4,4 do
  A.ball(plaza,V(x+j*1.7,5.34,8.88),V(1.74,1.21,.56),j%2==0 and white or side==-1 and 0x24BFFF or 0xFF3541)
 end
 for j=-1,1 do
  local cx=x+j*4
  A.disc(plaza,V(cx,3.22,6),1.21,.32,0x643253)
  if side==-1 then
   A.hat(plaza,j+4,.67):PivotTo(F(cx,3.49,6)*rot(.15,j*.34,0))
  else
   for n=1,3+j do A.disc(plaza,V(cx,3.31+n*.21,6),.92,.182,0xFFBF26) end
  end
 end
end
for i,title in ipairs({"Income","Bank","Index","Animal Index","Daily"}) do
 local board=block(plaza,(i-3)*23,4,122,21,8,1,0x213757,true)
 W.boards[i]=sign(board,title,0,215,35)
end
return W
