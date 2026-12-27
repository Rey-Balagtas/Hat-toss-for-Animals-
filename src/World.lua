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
local function pine(m,x,y,z)
 block(m,x,y+2,z,1.3,5,1.3,wood)
 for j=1,3 do block(m,x,y+2+j*2,z,9-j*2,3,9-j*2,j==3 and 0x85D94B or 0x2BAD65) end
end
for i=-9,8 do
 for j=0,12 do
  local road=j>=11
  local part=block(plaza,5+i*10,-1,5+j*10,10,2,10,road and ((i+j)%2==0 and tan or 0xFFD891) or ((i+j)%2==0 and 0x54E51A or 0x5CED20),true)
  part.TopSurface=Enum.SurfaceType.Studs
 end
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
local bands={0x52F41A,0x63E8AC,0xFFACC5,0xFFD775,0xFFA368,0xBDFAFF,0x6ABCEF,0xA994FF,0x7049BB}
for j=0,44 do
 local z=-5-j*10
 local zone=R.zones[j<8 and 1 or j<20 and 2 or j<36 and 3 or 4]
 local frost=j>=20 and j<36
 local sky=j>=36
 local turf=bands[1+math.floor(j/5)]
 for x=-5,4 do
  local tile=block(field,5+10*x,-10,z,10,2,10,turf,true)
  if (x+j)%2==0 then tile.Color=tile.Color:Lerp(A.color(0x172742),.092) end
  tile.TopSurface=Enum.SurfaceType.Studs
 end
 for _,i in ipairs({-1,1}) do
  local x=i*57
  local cliff=sky and 0x30246D or frost and 0x2577B7 or 0x914021
  local rock=block(field,x,0,z,14,20,10,cliff,true)
  rock.LeftSurface=Enum.SurfaceType.Studs rock.RightSurface=Enum.SurfaceType.Studs
  block(field,x,9,z,14,3,10,turf)
  for k=0,2 do
   local step=block(field,x+i*k*4,11+k*3,z,15,3,10,turf)
   step.LeftSurface=Enum.SurfaceType.Studs step.RightSurface=Enum.SurfaceType.Studs step.TopSurface=Enum.SurfaceType.Studs
   if (j+k)%4==0 then
    for n=1,3 do block(field,i*(51+4*k+n*.64),13+k*3,z+n*.6,.84,.86,.84,n==2 and 0xFFF453 or 0xFF88BB) end
   end
  end
  for n=-1,1 do
   local h=2+(j*7+n*3)%5
   block(field,i*50,8-h*.5,z+n*3,1.6,h,2.9,turf)
  end
  if j%2==0 and j>=20 then
   for n=1,3 do
    local p=block(field,i*(44+n),-7,z+n,1.6,3+n,1.7,sky and 0xE16CFF or frost and 0xB6F9FF or 0xFFBF36,false,true)
    p.CFrame*=rot(.3*n,0,i*.25)
   end
  end
  if j%2==1 then
   grove(x+8*i,18.5,z,j%6==1 and 0xFFAFD8 or 0x5AD434,j>=10 and j<20)
   if j<20 then grove(i*44,-9,z,j%4==1 and 0xFFB6DB or 0x67DC42,j>=10) end
   for k=0,1 do
    local col=k==0 and 0x74E0FA or 0x223452
    block(field,i*(49.9-k*.16),-7,z,.3,4,8-k,col,false,k==0)
    local arc=A.disc(field,V(i*(49.9-k*.16),-5,z),4-k*.5,.3,col,false,k==0)
    arc.CFrame=F(arc.Position)
   end
  end
 end
 if j%5==0 then
  block(field,0,-8.93,z+5,100,.1,.34,white,false,true)
  for n=-1,1 do block(field,(-1)^j*48+n*7,27+math.abs(n)*-2,z,12,6,9,white) end
 end
end
for _,zone in ipairs(R.zones) do
 local edge=block(field,0,-8.94,-zone[3],99,.1,.32,white,false,true)
 if zone[2]>4 then sign(edge,zone[1].." • "..zone[2].." RANGE",6,260,85) end
end
block(field,0,12,-452,101,45,4,0x251945)
block(plaza,0,9,131,182,20,4,wood,true)
block(plaza,0,20,131,182,4,5,0x4CEF1C)
local wall=block(plaza,0,7,-.4,180,18,.5,white,true)
wall.Transparency=1
for i=1,R.players do
 local x,z=R.plot(i)
 local m=A.model(plots,"Plot"..i)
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
   pet:PivotTo(F(a.x-9+6*((j-1)%4),0,a.z+6+9*math.floor((j-1)/4))*rot(0,math.pi,0))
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
 for n=1,3 do block(plaza,x+side*(8+n*3),1.6,6,3,3,3,n%2==0 and wood or 0xFFBD44) end
end
for i,title in ipairs({"Income","Bank","Index","Animal Index","Daily"}) do
 local board=block(plaza,(i-3)*23,4,122,21,8,1,0x213757,true)
 W.boards[i]=sign(board,title,0,215,35)
end
return W
