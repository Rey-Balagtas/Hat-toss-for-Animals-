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
local function marquee(parent,x,y,z,w,h,text,c,reverse)
 local p=block(parent,x,y,z,w,h,.52,0x1E1B2F)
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
 local stroke=Instance.new("UIStroke",title) stroke.Color=A.color(0x1E1B2F) stroke.Thickness=3
end
require(script.Parent.Landmarks)(plaza,field)
local colors={0x2890FF,0xFFD23F,0x8BE64D,0xFF5A40,0xAC6CFF}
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
 block(m,x,.025,z+21,25,.04,41,0x7DE334).TopSurface=Enum.SurfaceType.Studs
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
 local c=d.gym==0 and 0xFF9731 or R.training[d.gym][4]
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
 if d.gym==0 then for _,part in m:GetChildren() do part.Transparency=.18 end end
 m:PivotTo(F(a.x,.18,a.z-8)*rot(0,math.pi,0))
end
-- Bear Buddy's muzzle, ear and cheek colour regions adapted to a local shopkeeper.
local function keeper()
 local m=A.model(plaza,"Hat Keeper")
 local function round(x,y,z,w,h,d,color)
  return A.ball(m,V(x,y,z),V(w,h,d),color)
 end
 local fur=0x93603A
 round(0,1.08,0,2.53,2.39,1.86,0xF34843)
 round(0,2.9,0,3.48,3,2.52,fur)
 for _,s in {-1,1} do
  round(s*1.27,4,0,1.24,1.19,.85,fur)
  round(s*1.29,4,.36,.76,.73,.27,0xE7A39A)
  round(s*.63,3.11,1.12,.33,.46,.28,0x261E28)
  round(s*.63-.048,3.2,1.25,.1,.11,.08,white)
  round(s*1.05,2.66,.99,.43,.23,.19,0xF08A8A)
  round(s*1.31,1.56,.39,.76,1.41,.8,fur)
 end
 round(0,2.49,1.16,1.54,1.05,.66,0xF3DCB4)
 round(0,2.73,1.51,.61,.36,.23,0x3A2418)
 round(0,2.33,1.49,.38,.14,.12,0x4A2A1A)
 for _,s in {-1,1} do
  round(s*.68,.03,0,1.05,1.05,1.3,0x222F68)
  round(s*.68,-.45,.21,1.15,.68,1.55,white)
 end
 A.hat(m,1,1.16):PivotTo(F(0,4.25,0)*rot(.08,math.pi,-.1))
 m:ScaleTo(1.18)
 m:PivotTo(F(-38,1.18,8.6)*rot(0,.37,0))
 A.disc(plaza,V(-38,.12,8.6),2.65,.24,0x2890FF)
end
keeper()
for _,side in ipairs({-1,1}) do
 local x=side*47
 local accent=side==-1 and 0x2890FF or 0xFF5A40
 marquee(plaza,x,10.4,5,16,3,side==-1 and "HAT SHOP" or "SELL",accent)
 local pad=A.disc(plaza,V(x,.08,10),4.35,.13,accent,false,true)
 A.disc(plaza,V(x,.17,10),4.03,.1,side==-1 and 0x67EDFF or 0xFFB35E)
 local light=Instance.new("PointLight",pad) light.Color=pad.Color light.Range=12 light.Brightness=1.8
 block(plaza,x,1.5,5,15,3,5,wood,true)
 for j=-4,4 do block(plaza,x+j*1.7,6,5,1.72,.9,8,j%2==0 and white or side==-1 and 0x24BFFF or 0xFF3541).CFrame*=rot(.14,0,0) end
 for _,i in ipairs({-1,1}) do block(plaza,x+i*6,4,4,.6,5,.6,wood) end
 local desk=block(plaza,x,2.9,5,16,.35,6,tan)

 if side==-1 then
  local h=A.hat(plaza,1,3) h.Name="ShopCap" h:PivotTo(F(x,7,5))
 else A.disc(plaza,V(x,7.4,5),1.55,.65,0xFFBC13,true,true) end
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
